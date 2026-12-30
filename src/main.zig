const std = @import("std");
const backend = @import("zllvm");

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const io = init.io;
    const args = try init.minimal.args.toSlice(allocator);
    if (args.len != 4) fatal("usage: zllvm <debug|release> <input.ll|input.bc> <output.o>", .{});
    const mode = std.meta.stringToEnum(backend.Mode, args[1]) orelse
        fatal("zllvm: error: unknown mode '{s}'; use debug or release", .{args[1]});
    const input = args[2];
    const output = args[3];
    const dir = std.Io.Dir.cwd();
    const ir = backend.mapInput(io, allocator, input) catch |err|
        fatal("zllvm: error: cannot read '{s}': {t}", .{ input, err });

    var diagnostics: backend.Diagnostics = .init(allocator);
    const result = backend.emitObjectForExit(allocator, ir, .{ .mode = mode, .diagnostics = &diagnostics });
    for (diagnostics.list.items) |d| std.debug.print("zllvm: {t}: {s}\n", .{ d.severity, d.message });
    const object = result catch |err| fatal("zllvm: error: cannot compile '{s}': {t}", .{ input, err });

    // Never overwrites, and leaves no partial object behind.
    const file = dir.createFile(io, output, .{ .exclusive = true }) catch |err|
        fatal("zllvm: error: cannot create '{s}': {t}", .{ output, err });
    file.writeStreamingAll(io, object) catch |err| {
        file.close(io);
        dir.deleteFile(io, output) catch {};
        fatal("zllvm: error: cannot write '{s}': {t}", .{ output, err });
    };
    file.close(io);
    // The object is written, and nothing is buffered: skip the exit handlers of LLVM and of the C library as well.
    // Only a build that records a profile needs them: one writes the profile.
    if (!@import("options").record) std.c._exit(0);
}

fn fatal(comptime format: []const u8, args: anytype) noreturn {
    std.debug.print(format ++ "\n", args);
    std.process.exit(1);
}
