//! Sorting, hash maps and hashing with the standard library.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const gpa = init.arena.allocator();
    const args = try init.minimal.args.toSlice(gpa);
    const scale = try std.fmt.parseInt(usize, args[1], 10);
    var random = std.Random.DefaultPrng.init(42);
    const values = try gpa.alloc(u64, 20_000);
    var words: std.AutoHashMapUnmanaged(u64, u32) = .empty;
    var digest: [32]u8 = @splat(0);
    for (0..scale) |_| {
        for (values) |*v| v.* = random.random().uintLessThan(u64, 30_000);
        std.mem.sort(u64, values, {}, std.sort.asc(u64));
        for (values) |v| {
            const entry = try words.getOrPutValue(gpa, v *% 0x9e3779b97f4a7c15, 0);
            entry.value_ptr.* += 1;
        }
        var hash: std.crypto.hash.sha2.Sha256 = .init(.{});
        hash.update(&digest);
        hash.update(std.mem.sliceAsBytes(values));
        hash.final(&digest);
    }
    var most: u32 = 0;
    var it = words.valueIterator();
    while (it.next()) |n| most = @max(most, n.*);
    var buffer: [256]u8 = undefined;
    var file = std.Io.File.stdout().writer(init.io, &buffer);
    try file.interface.print("{d} {d} {x}\n", .{ words.count(), most, digest });
    try file.interface.flush();
}
