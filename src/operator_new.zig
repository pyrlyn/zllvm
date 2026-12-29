//! C++'s replaceable `operator new` and `operator delete`, on top of plain `malloc` and `free`.
//!
//! Those of the system's libc++ go through the typed allocator of macOS, which keeps blocks of different types on
//! different pages. That raised the peak memory of release builds of large modules by 2 to 3%. The aligned operators
//! are not replaced: libc++'s end in `free` too, so the two sets can be mixed.
const std = @import("std");

const nothrow_t = opaque {};

fn allocate(size: usize) ?*anyopaque {
    return std.c.malloc(@max(size, 1)); // C++ wants a distinct pointer for size 0
}

/// LLVM is built without exceptions, so `std::bad_alloc` would end the process as well.
fn new(size: usize) callconv(.c) *anyopaque {
    return allocate(size) orelse @panic("out of memory");
}

fn newNothrow(size: usize, _: *const nothrow_t) callconv(.c) ?*anyopaque {
    return allocate(size);
}

fn delete(pointer: ?*anyopaque) callconv(.c) void {
    std.c.free(pointer);
}

fn deleteSized(pointer: ?*anyopaque, _: usize) callconv(.c) void {
    std.c.free(pointer);
}

fn deleteNothrow(pointer: ?*anyopaque, _: *const nothrow_t) callconv(.c) void {
    std.c.free(pointer);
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
