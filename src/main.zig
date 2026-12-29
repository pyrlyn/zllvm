const std = @import("std");
const backend = @import("zllvm");

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const args = try init.minimal.args.toSlice(allocator);
    if (args.len != 4) {
        std.debug.print("usage: zllvm <debug|release> <input.ll> <output.o>\n", .{});
        return error.InvalidArguments;
    }
    const mode = std.meta.stringToEnum(backend.Mode, args[1]) orelse return error.InvalidMode;
    const dir = std.Io.Dir.cwd();
    const ir = try dir.readFileAlloc(init.io, args[2], allocator, .limited(256 * 1024 * 1024));
    const object = try backend.emitObject(allocator, ir, mode);
    try dir.writeFile(init.io, .{ .sub_path = args[3], .data = object, .flags = .{ .exclusive = true } });
}
