//! Zig's own parser on source text that the program writes: a branchy, pointer-heavy workload.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const gpa = init.arena.allocator();
    const args = try init.minimal.args.toSlice(gpa);
    const scale = try std.fmt.parseInt(usize, args[1], 10);
    var source: std.Io.Writer.Allocating = .init(gpa);
    for (0..400) |i| try source.writer.print(
        \\pub fn f{d}(a: u32, b: []const u8) !u32 {{
        \\    var total: u32 = a *% {d} + 0x{x};
        \\    for (b, 0..) |c, i| switch (c) {{
        \\        'a'...'z' => total +%= @intCast(i),
        \\        else => if (total > 100) return error.Bad,
        \\    }};
        \\    return total;
        \\}}
        \\
    , .{ i, i * 7, i * 31 });
    const text = try source.toOwnedSliceSentinel(0);
    var tokens: usize = 0;
    var nodes: usize = 0;
    for (0..scale) |_| {
        var tree = try std.zig.Ast.parse(gpa, text, .{});
        defer tree.deinit(gpa);
        if (tree.errors.len != 0) return error.ParseFailed;
        tokens += tree.tokens.len;
        nodes += tree.nodes.len;
    }
    var buffer: [256]u8 = undefined;
    var file = std.Io.File.stdout().writer(init.io, &buffer);
    try file.interface.print("{d} {d} {d}\n", .{ text.len, tokens, nodes });
    try file.interface.flush();
}
