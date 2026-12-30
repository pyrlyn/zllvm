//! C++'s replaceable `operator new` and `operator delete`, with a small-block allocator.
//!
//! LLVM makes most of its allocations here, nearly all of them small, and a `malloc` and `free` of macOS cost about 350
//! instructions together. Blocks of up to `max_small` bytes come from runs of equal blocks and go back to a free list.
//! Everything else uses `malloc` below and `free`, not the operators of the system's libc++: those go through the typed
//! allocator, which needs more memory.
//!
//! Blocks cross between these operators and libc++, in both directions, because the executable exports nothing and libc++
//! therefore uses its own operators, which end in `malloc` and `free`. `std::string` does it all the time. So `delete`
//! passes on what is not from here, and `free` recognizes what is, through a malloc zone. Exporting the operators
//! instead would cost 23 M instructions and 8 MB at every launch.
//!
//! Free lists belong to threads: a block goes to the thread that frees it, and the lists of a thread that ends are lost.
const std = @import("std");

const max_small = 128; // with 256, a release build of a large module needed 25% more memory
const granule = 16; // the alignment that `operator new` has to give
const class_count = max_small / granule;
const run_size = 4096;
const region_size = 16 << 30; // address space only; a page takes memory once it is used

extern fn malloc_default_zone() *anyopaque;
extern fn malloc_zone_malloc(zone: *anyopaque, size: usize) ?*anyopaque;

/// Takes the place of `malloc` in the executable, for LLVM's direct calls as well.
///
/// The system's allocator keeps the blocks of different callers apart, and it tells callers by the return address. LLVM
/// optimized at link time has far more places that call `malloc`, because its callers are inlined, and needed 7% more
/// memory for the same blocks. Here they have one caller. A tail call would pass on the address of the real one.
export fn malloc(size: usize) ?*anyopaque {
    return @call(.never_tail, malloc_zone_malloc, .{ malloc_default_zone(), size });
}

const nothrow_t = opaque {};
const Block = struct { next: ?*Block };
const Fresh = struct { next: usize = 0, end: usize = 0 };

threadlocal var free_lists: [class_count]?*Block = @splat(null);
/// The rest of the current run of each class, which has not been used yet.
threadlocal var fresh: [class_count]Fresh = @splat(.{});

/// Before the region exists, no address is within `region_size` of this.
var region: std.atomic.Value(usize) = .init(1 << 63);
var region_used: std.atomic.Value(usize) = .init(0);
var region_state: std.atomic.Value(enum(u8) { none, starting, ready, failed }) = .init(.none);
var run_class: [region_size / run_size]u8 = @splat(0);

fn blockSize(class: usize) usize {
    return (class + 1) * granule;
}

fn allocate(size: usize) ?*anyopaque {
    const wanted = @max(size, 1); // C++ wants a distinct pointer for size 0
    if (wanted > max_small) return @call(.never_tail, malloc, .{wanted});
    const class = (wanted - 1) / granule;
    const list = &free_lists[class];
    const block = list.* orelse return allocateFresh(class);
    list.* = block.next;
    return block;
}

noinline fn allocateFresh(class: usize) ?*anyopaque {
    const run = &fresh[class];
    if (run.end - run.next < blockSize(class)) {
        const start = newRun(class) orelse return @call(.never_tail, malloc, .{blockSize(class)});
        run.* = .{ .next = start, .end = start + run_size };
    }
    defer run.next += blockSize(class);
    return @ptrFromInt(run.next);
}

fn newRun(class: usize) ?usize {
    switch (region_state.load(.acquire)) {
        .ready => {},
        .starting, .failed => return null,
        .none => {
            if (region_state.cmpxchgStrong(.none, .starting, .acquire, .monotonic) != null) return null;
            const memory = std.c.mmap(null, region_size, .{ .READ = true, .WRITE = true }, .{ .TYPE = .PRIVATE, .ANONYMOUS = true, .NORESERVE = true }, -1, 0);
            if (memory == std.c.MAP_FAILED) {
                region_state.store(.failed, .release);
                return null;
            }
            region.store(@intFromPtr(memory), .monotonic);
            malloc_zone_register(&zone);
            region_state.store(.ready, .release);
        },
    }
    const offset = region_used.fetchAdd(run_size, .monotonic);
    if (offset >= region_size) return null;
    run_class[offset / run_size] = @intCast(class);
    return region.load(.monotonic) + offset;
}

fn delete(pointer: ?*anyopaque) callconv(.c) void {
    const offset = @intFromPtr(pointer) -% region.load(.monotonic);
    if (offset >= region_size) return std.c.free(pointer);
    const list = &free_lists[run_class[offset / run_size]];
    const block: *Block = @ptrCast(@alignCast(pointer));
    block.next = list.*;
    list.* = block;
}

/// LLVM is built without exceptions, so `std::bad_alloc` would end the process as well.
fn new(size: usize) callconv(.c) *anyopaque {
    return allocate(size) orelse @panic("out of memory");
}

fn newNothrow(size: usize, _: *const nothrow_t) callconv(.c) ?*anyopaque {
    return allocate(size);
}

fn deleteSized(pointer: ?*anyopaque, _: usize) callconv(.c) void {
    delete(pointer);
}

fn deleteNothrow(pointer: ?*anyopaque, _: *const nothrow_t) callconv(.c) void {
    delete(pointer);
}

comptime {
    @export(&new, .{ .name = "_Znwm" });
    @export(&new, .{ .name = "_Znam" });
    @export(&newNothrow, .{ .name = "_ZnwmRKSt9nothrow_t" });
    @export(&newNothrow, .{ .name = "_ZnamRKSt9nothrow_t" });
    @export(&delete, .{ .name = "_ZdlPv" });
    @export(&delete, .{ .name = "_ZdaPv" });
    @export(&deleteSized, .{ .name = "_ZdlPvm" });
    @export(&deleteSized, .{ .name = "_ZdaPvm" });
    @export(&deleteNothrow, .{ .name = "_ZdlPvRKSt9nothrow_t" });
    @export(&deleteNothrow, .{ .name = "_ZdaPvRKSt9nothrow_t" });
}

/// `malloc_zone_t` and `malloc_introspection_t` of <malloc/malloc.h>, version 0. The system calls `size` to find the owner
/// of a block, then `free`, and the functions of `Introspection` for all zones, for example around a fork.
const Zone = extern struct {
    reserved: [2]?*anyopaque = .{ null, null },
    size: *const fn (*Zone, ?*const anyopaque) callconv(.c) usize = zoneSize,
    malloc: *const fn (*Zone, usize) callconv(.c) ?*anyopaque = zoneMalloc,
    calloc: *const fn (*Zone, usize, usize) callconv(.c) ?*anyopaque = zoneCalloc,
    valloc: *const fn (*Zone, usize) callconv(.c) ?*anyopaque = zoneMalloc,
    free: *const fn (*Zone, ?*anyopaque) callconv(.c) void = zoneFree,
    realloc: *const fn (*Zone, ?*anyopaque, usize) callconv(.c) ?*anyopaque = zoneRealloc,
    destroy: *const fn (*Zone) callconv(.c) void = zoneIgnore,
    zone_name: [*:0]const u8 = "zllvm operator new",
    batch_malloc: ?*const anyopaque = null,
    batch_free: ?*const anyopaque = null,
    introspect: *const Introspection = &.{},
    version: c_uint = 0,
    later_versions: [12]?*anyopaque = @splat(null),
};
const Introspection = extern struct {
    enumerator: *const fn (c_uint, ?*anyopaque, c_uint, usize, ?*const anyopaque, ?*const anyopaque) callconv(.c) c_int = introspectNothing,
    good_size: *const fn (*Zone, usize) callconv(.c) usize = zoneGoodSize,
    check: *const fn (*Zone) callconv(.c) c_int = zoneCheck,
    print: *const fn (*Zone, c_int) callconv(.c) void = zonePrint,
    log: *const fn (*Zone, ?*anyopaque) callconv(.c) void = zoneLog,
    force_lock: *const fn (*Zone) callconv(.c) void = zoneIgnore,
    force_unlock: *const fn (*Zone) callconv(.c) void = zoneIgnore,
    statistics: *const fn (*Zone, *[4]usize) callconv(.c) void = zoneStatistics,
    zone_locked: *const fn (*Zone) callconv(.c) c_int = zoneLocked,
    later_versions: [8]?*anyopaque = @splat(null),
};
var zone: Zone = .{};
extern "c" fn malloc_zone_register(*Zone) void;

fn zoneSize(_: *Zone, pointer: ?*const anyopaque) callconv(.c) usize {
    const offset = @intFromPtr(pointer) -% region.load(.monotonic);
    if (offset >= @min(region_used.load(.monotonic), region_size)) return 0;
    const size = blockSize(run_class[offset / run_size]);
    return if (offset % run_size % size == 0) size else 0;
}
fn zoneMalloc(_: *Zone, size: usize) callconv(.c) ?*anyopaque {
    return std.c.malloc(size);
}
fn zoneCalloc(_: *Zone, count: usize, size: usize) callconv(.c) ?*anyopaque {
    return std.c.calloc(count, size);
}
fn zoneFree(_: *Zone, pointer: ?*anyopaque) callconv(.c) void {
    delete(pointer);
}
fn zoneRealloc(self: *Zone, pointer: ?*anyopaque, size: usize) callconv(.c) ?*anyopaque {
    const old: [*]const u8 = @ptrCast(pointer orelse return std.c.malloc(size));
    const copy: [*]u8 = @ptrCast(std.c.malloc(size) orelse return null);
    const len = @min(size, zoneSize(self, pointer));
    @memcpy(copy[0..len], old[0..len]);
    delete(pointer);
    return copy;
}
fn zoneGoodSize(_: *Zone, size: usize) callconv(.c) usize {
    return size;
}
fn zoneCheck(_: *Zone) callconv(.c) c_int {
    return 1;
}
fn zoneLocked(_: *Zone) callconv(.c) c_int {
    return 0;
}
fn zoneStatistics(_: *Zone, statistics: *[4]usize) callconv(.c) void {
    statistics.* = @splat(0);
}
fn introspectNothing(_: c_uint, _: ?*anyopaque, _: c_uint, _: usize, _: ?*const anyopaque, _: ?*const anyopaque) callconv(.c) c_int {
    return 0;
}
fn zonePrint(_: *Zone, _: c_int) callconv(.c) void {}
fn zoneLog(_: *Zone, _: ?*anyopaque) callconv(.c) void {}
fn zoneIgnore(_: *Zone) callconv(.c) void {}
test "a size of zero gives distinct blocks, and an impossible size gives null" {
    const a = new(0);
    const b = new(0);
    defer delete(a);
    defer deleteSized(b, 0);
    try std.testing.expect(a != b);
    const tag: *const nothrow_t = @ptrCast(a);
    try std.testing.expectEqual(null, newNothrow(std.math.maxInt(usize), tag));
    const c = newNothrow(8, tag);
    try std.testing.expect(c != null);
    deleteNothrow(c, tag);
}

fn fill(pointer: *anyopaque, size: usize) void {
    @memset(@as([*]u8, @ptrCast(pointer))[0..size], 0xaa);
}

extern "c" fn malloc_size(?*const anyopaque) usize;

test "live blocks of all sizes are aligned and do not overlap" {
    var blocks: [3][max_small + 40][*]u8 = undefined;
    for (&blocks, 0..) |*row, i| for (row, 0..) |*block, size| {
        block.* = @ptrCast(new(size));
        try std.testing.expect(std.mem.isAligned(@intFromPtr(block.*), granule));
        @memset(block.*[0..size], @truncate(size + i));
    };
    for (&blocks, 0..) |*row, i| for (row, 0..) |block, size| {
        for (block[0..size]) |byte| try std.testing.expectEqual(@as(u8, @truncate(size + i)), byte);
        if (i == 1) deleteSized(block, size) else delete(block);
    };
}

test "a freed block is used again for its size only" {
    const a = new(40);
    delete(a);
    const other = new(100);
    defer delete(other);
    const b = new(33); // same class as 40
    defer delete(b);
    try std.testing.expect(a != other);
    try std.testing.expectEqual(a, b);
}

test "blocks cross between these operators and malloc" {
    // What libc++ does with a block of ours.
    const ours = new(48);
    try std.testing.expectEqual(48, malloc_size(ours));
    std.c.free(ours);
    const again = new(48);
    try std.testing.expectEqual(ours, again);
    fill(again, 48);
    const grown: [*]u8 = @ptrCast(std.c.realloc(again, 5000).?);
    for (grown[0..48]) |byte| try std.testing.expectEqual(0xaa, byte);
    std.c.free(grown);
    // What we do with a block of libc++'s, and with a large one.
    delete(std.c.malloc(48));
    delete(new(max_small + 1));
    delete(null);
}

test "blocks may be freed on another thread" {
    const Work = struct {
        fn run(in: []*anyopaque, out: []*anyopaque) void {
            for (in, out, 0..) |old, *made, i| {
                delete(old);
                made.* = new(i % 300);
                fill(made.*, i % 300);
            }
        }
    };
    var made: [5][4000]*anyopaque = undefined;
    for (&made[0], 0..) |*block, i| block.* = new(i % 300);
    // Each thread frees a quarter of the blocks of this one while the others allocate.
    var threads: [4]std.Thread = undefined;
    for (&threads, 0..) |*thread, i| thread.* = try .spawn(.{}, Work.run, .{ made[0][i * 1000 ..][0..1000], made[i + 1][0..1000] });
    for (threads) |thread| thread.join();
    var seen: std.AutoHashMapUnmanaged(*anyopaque, void) = .empty;
    defer seen.deinit(std.testing.allocator);
    for (made[1..]) |row| for (row[0..1000]) |block| try seen.putNoClobber(std.testing.allocator, block, {});
    for (made[1..]) |row| for (row[0..1000]) |block| delete(block);
}

test "a forked child can allocate" {
    delete(new(16)); // the zone is registered
    const pid = std.c.fork();
    if (pid == 0) {
        const block = new(16);
        std.c.free(block);
        std.c._exit(7);
    }
    var status: c_int = 0;
    try std.testing.expectEqual(pid, std.c.waitpid(pid, &status, 0));
    try std.testing.expectEqual(7 << 8, status);
}
