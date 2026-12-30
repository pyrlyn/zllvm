//! Input of toolchain/record-profile.sh only: other parts of the standard library than corpus/zig uses.
//! Nothing here is measured.
const std = @import("std");

const Record = struct { id: u32, name: []const u8, tags: []const []const u8, score: ?f64 = null };

pub fn main(init: std.process.Init) !void {
    const gpa = init.arena.allocator();
    var text: std.Io.Writer.Allocating = .init(gpa);
    const records = [_]Record{
        .{ .id = 1, .name = "one", .tags = &.{ "a", "b" } },
        .{ .id = 2, .name = "two", .tags = &.{}, .score = 2.5 },
    };
    try std.json.Stringify.value(records, .{ .whitespace = .indent_2 }, &text.writer);
    const parsed = try std.json.parseFromSliceLeaky([]Record, gpa, text.written(), .{});

    var big = try std.math.big.int.Managed.initSet(gpa, 1);
    for (1..60) |i| {
        var factor = try std.math.big.int.Managed.initSet(gpa, i);
        try big.mul(&big, &factor);
    }
    var tree: std.StringArrayHashMapUnmanaged(usize) = .empty;
    var words = std.mem.tokenizeAny(u8, text.written(), " \n\",:[]{}");
    while (words.next()) |w| (try tree.getOrPutValue(gpa, w, 0)).value_ptr.* += 1;

    var buffer: [512]u8 = undefined;
    var file = std.Io.File.stdout().writer(init.io, &buffer);
    try file.interface.print("{d} {f} {d} {x}\n", .{ parsed.len, big, tree.count(), std.hash.Crc32.hash(text.written()) });
    for (tree.keys(), tree.values()) |k, v| try file.interface.print("{s}={d}\n", .{ k, v });
    try file.interface.flush();
}
