//! Language features and the parts of the standard library that lean on the back end: error unions, tagged unions,
//! optionals, packed structs, wide and odd-sized integers, vectors, 128-bit floats, thread-local variables, atomics.
const std = @import("std");

const Vector = @Vector(4, f32);
threadlocal var per_thread: u32 = 7;

const CheckError = error{ Odd, Big };
fn check(x: u32) CheckError!u32 {
    if (x & 1 == 1) return error.Odd;
    if (x > 100) return error.Big;
    return x / 2;
}

const Value = union(enum) { byte: u8, text: []const u8, number: f64 };
fn describe(v: Value) usize {
    return switch (v) {
        .byte => |b| b,
        .text => |t| t.len,
        .number => |n| @intFromFloat(n),
    };
}

const Flags = packed struct(u16) { low: u3, on: bool, middle: i5, high: u7 };

fn cleanup(log: *std.ArrayList(u8), gpa: std.mem.Allocator, fail: bool) !void {
    defer log.append(gpa, 'd') catch {};
    errdefer log.append(gpa, 'e') catch {};
    if (fail) return error.Failed;
    try log.append(gpa, 'b');
}

fn count(total: *std.atomic.Value(u32)) void {
    per_thread += 1; // 8 in every thread
    for (0..1000) |_| _ = total.fetchAdd(per_thread, .monotonic);
}

noinline fn wide(a: u128, b: u128) u128 {
    return a * b + a / b + a % b;
}

noinline fn first(items: []const i24, wanted: i24) ?usize {
    for (items, 0..) |item, i| if (item == wanted) return i;
    return null;
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    var buffer: [1024]u8 = undefined;
    var file = std.Io.File.stdout().writer(init.io, &buffer);
    const out = &file.interface;

    try out.print("errors {any} {any} {any}\n", .{ check(3), check(102), check(8) });
    try out.print("union {d} {d} {d}\n", .{ describe(.{ .byte = 200 }), describe(.{ .text = "hello" }), describe(.{ .number = 9.7 }) });
    const flags: Flags = .{ .low = 5, .on = true, .middle = -7, .high = 99 };
    try out.print("packed {x} {any}\n", .{ @as(u16, @bitCast(flags)), @as(Flags, @bitCast(@as(u16, 0x1234))) });

    var log: std.ArrayList(u8) = .empty;
    defer log.deinit(gpa);
    try cleanup(&log, gpa, false);
    cleanup(&log, gpa, true) catch {};
    try out.print("defer {s}\n", .{log.items});

    const v: Vector = .{ 1, 2, 3, 4 };
    const w = v * @as(Vector, @splat(2.5));
    try out.print("vector {any} {d} {any}\n", .{ w, @reduce(.Add, w), w > @as(Vector, @splat(6)) });
    try out.print("wide {d} {d}\n", .{ wide(std.math.maxInt(u64), 12345), @as(i7, @truncate(@as(i32, 0x55))) });
    try out.print("overflow {any} {d} {d}\n", .{ @addWithOverflow(@as(u8, 200), 100), @as(u8, 200) +| 100, @as(i8, 127) -% -1 });
    try out.print("optional {any} {any}\n", .{ first(&.{ 5, -8388608, 7 }, -8388608), first(&.{ 5, 6 }, 7) });
    var q: f128 = 1;
    for (1..20) |i| q /= @floatFromInt(i);
    try out.print("float {d} {e} {d}\n", .{ @as(f64, 0.1) + 0.2, @as(f64, @floatCast(q)), @as(f16, 1.0 / 3.0) });

    var total: std.atomic.Value(u32) = .init(0);
    var threads: [4]std.Thread = undefined;
    for (&threads) |*t| t.* = try std.Thread.spawn(.{}, count, .{&total});
    for (threads) |t| t.join();
    try out.print("threads {d} {d}\n", .{ total.load(.seq_cst), per_thread });
    try out.flush();
}
