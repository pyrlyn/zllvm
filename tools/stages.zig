//! `stages <debug|release> <input> <output>`: does what src/main.zig does, notes its own resource usage whenever a stage
//! begins, and prints a line for each. tools/bench.zig runs it. `process` is what is left of the whole process: launch,
//! dynamic linking and exit, so build.zig links this program the way it links zllvm.
const std = @import("std");
const backend = @import("zllvm");
const measure = @import("measure.zig");

pub const names = [_][]const u8{"read"} ++ std.meta.fieldNames(backend.Stage) ++ [_][]const u8{ "write", "process" };
const Mark = struct { wall: u64, sample: measure.Sample };
var marks: [names.len]Mark = undefined; // the backend's callback takes no context
var mark_count: usize = 0;

fn mark() void {
    marks[mark_count] = .{ .wall = measure.clock(), .sample = measure.ownUsage() catch std.process.abort() };
    mark_count += 1;
}

fn onStage(stage: backend.Stage) void {
    std.debug.assert(std.mem.eql(u8, names[mark_count], @tagName(stage)));
    mark();
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const args = (try init.minimal.args.toSlice(allocator))[1..];
    if (args.len != 3) return error.Usage;
    const dir = std.Io.Dir.cwd();
    mark();
    const ir = try dir.readFileAlloc(init.io, args[1], allocator, .limited(256 * 1024 * 1024));
    const object = try backend.emitObject(allocator, ir, .{ .mode = std.meta.stringToEnum(backend.Mode, args[0]).?, .on_stage = onStage });
    mark();
    const file = try dir.createFile(init.io, args[2], .{ .exclusive = true });
    try file.writeStreamingAll(init.io, object);
    file.close(init.io);
    mark();
    var buffer: [1024]u8 = undefined;
    var out = std.Io.File.stdout().writer(init.io, &buffer);
    for (marks[0 .. mark_count - 1], marks[1..mark_count]) |a, b|
        try out.interface.print("{d} {d} {d} {d}\n", .{ @as(f64, @floatFromInt(b.wall - a.wall)) / 1e6, b.sample.instr - a.sample.instr, b.sample.cycles - a.sample.cycles, b.sample.peak });
    try out.interface.flush();
}
