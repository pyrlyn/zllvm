//! Resource usage of processes, and the statistics of docs/measurement-protocol.md.
const std = @import("std");

extern "c" fn proc_pid_rusage(pid: c_int, flavor: c_int, buffer: *anyopaque) c_int;
extern "c" fn waitid(idtype: c_uint, id: c_uint, info: *anyopaque, options: c_int) c_int;
extern "c" fn wait4(pid: c_int, status: *c_int, options: c_int, usage: *std.c.rusage) c_int;
extern "c" fn clock_gettime_nsec_np(clock: c_uint) u64;
extern "c" fn getloadavg(loads: [*]f64, count: c_int) c_int;

pub const Sample = struct {
    wall: f64 = 0, // ms
    cpu: f64 = 0, // ms, user and system
    instr: f64 = 0, // millions of retired instructions
    cycles: f64 = 0, // millions
    peak: f64 = 0, // MiB, peak physical footprint

    /// Processes run in sequence: costs add up, the peak is that of the largest.
    pub fn add(self: *Sample, other: Sample) void {
        inline for (.{ "wall", "cpu", "instr", "cycles" }) |f| @field(self, f) += @field(other, f);
        self.peak = @max(self.peak, other.peak);
    }
};

/// Nanoseconds of a clock that stops while the machine sleeps.
pub fn clock() u64 {
    return clock_gettime_nsec_np(8); // CLOCK_UPTIME_RAW
}

pub fn load() f64 {
    var loads: [1]f64 = .{0};
    _ = getloadavg(&loads, 1);
    return loads[0];
}

/// Usage of a process since it started. Leaves `wall` and `cpu` at zero.
pub fn usage(pid: c_int) !Sample {
    var info: [64]u64 = @splat(0); // rusage_info_v4: a 16-byte uuid, then 35 counters
    if (proc_pid_rusage(pid, 4, &info) != 0) return error.UsageUnavailable;
    return .{
        .peak = @as(f64, @floatFromInt(info[2 + 28])) / (1 << 20),
        .instr = @as(f64, @floatFromInt(info[2 + 29])) / 1e6,
        .cycles = @as(f64, @floatFromInt(info[2 + 30])) / 1e6,
    };
}

pub fn ownUsage() !Sample {
    return usage(std.c.getpid());
}

pub const Finished = struct { sample: Sample, status: c_int };

/// Runs `argv` (an absolute path first) in a new process with its output in files, and waits for it.
pub fn spawn(argv: [*:null]const ?[*:0]const u8, stdout: [*:0]const u8, stderr: [*:0]const u8) !Finished {
    var actions: std.c.posix_spawn_file_actions_t = undefined;
    if (std.c.posix_spawn_file_actions_init(&actions) != 0) return error.SpawnFailed;
    defer _ = std.c.posix_spawn_file_actions_destroy(&actions);
    const flags: c_int = @bitCast(std.c.O{ .ACCMODE = .WRONLY, .CREAT = true, .TRUNC = true });
    for ([_][*:0]const u8{ stdout, stderr }, 1..) |file, fd|
        if (std.c.posix_spawn_file_actions_addopen(&actions, @intCast(fd), file, flags, 0o644) != 0) return error.SpawnFailed;
    var pid: std.c.pid_t = undefined;
    const start = clock();
    if (std.c.posix_spawn(&pid, argv[0].?, &actions, null, @ptrCast(argv), @ptrCast(std.c.environ)) != 0) return error.SpawnFailed;
    var info: [16]u64 = undefined; // siginfo_t is smaller
    // P_PID; WEXITED | WNOWAIT leaves the process unreaped, so its usage can still be read.
    while (waitid(1, @intCast(pid), &info, 0x4 | 0x20) != 0) if (std.c._errno().* != @backingInt(std.c.E.INTR)) return error.WaitFailed;
    const wall = clock() - start;
    var sample = usage(pid);
    var status: c_int = undefined;
    var ru: std.c.rusage = undefined;
    if (wait4(pid, &status, 0, &ru) != pid) return error.WaitFailed;
    const s = if (sample) |*s| s else |err| return err;
    s.wall = @as(f64, @floatFromInt(wall)) / 1e6;
    for ([_]std.c.timeval{ ru.utime, ru.stime }) |t|
        s.cpu += @as(f64, @floatFromInt(t.sec)) * 1e3 + @as(f64, @floatFromInt(t.usec)) / 1e3;
    return .{ .sample = s.*, .status = status };
}

/// Linear interpolation between the closest ranks. Sorts `values`.
pub fn percentile(values: []f64, q: f64) f64 {
    std.mem.sort(f64, values, {}, std.sort.asc(f64));
    const position = @as(f64, @floatFromInt(values.len - 1)) * q;
    const low: usize = @trunc(position);
    const high = @min(low + 1, values.len - 1);
    return values[low] + (values[high] - values[low]) * (position - @as(f64, @floatFromInt(low)));
}

pub const Delta = struct {
    median: f64, // percent
    low: f64,
    high: f64,

    pub const Verdict = enum { faster, slower, noise };

    /// Only a whole interval on one side of zero is a difference.
    pub fn verdict(d: Delta) Verdict {
        return if (d.high < 0) .faster else if (d.low > 0) .slower else .noise;
    }
};

/// Median of the relative differences of paired samples, with a bootstrap 95% interval (2000 resamples, fixed seed).
pub fn pairedDelta(allocator: std.mem.Allocator, base: []const f64, candidate: []const f64) !Delta {
    std.debug.assert(base.len == candidate.len and base.len > 0);
    const relative = try allocator.alloc(f64, base.len);
    defer allocator.free(relative);
    for (base, candidate, relative) |b, c, *r| r.* = (c - b) / b * 100;
    const resample = try allocator.alloc(f64, base.len);
    defer allocator.free(resample);
    var medians: [2000]f64 = undefined;
    var prng: std.Random.DefaultPrng = .init(0);
    const random = prng.random();
    for (&medians) |*m| {
        for (resample) |*r| r.* = relative[random.uintLessThan(usize, relative.len)];
        m.* = percentile(resample, 0.5);
    }
    std.mem.sort(f64, &medians, {}, std.sort.asc(f64));
    return .{ .median = percentile(relative, 0.5), .low = medians[49], .high = medians[1949] };
}

test "percentiles interpolate" {
    var v = [_]f64{ 4, 1, 3, 2 };
    try std.testing.expectEqual(@as(f64, 2.5), percentile(&v, 0.5));
    try std.testing.expectApproxEqAbs(@as(f64, 3.85), percentile(&v, 0.95), 1e-9);
    var one = [_]f64{7};
    try std.testing.expectEqual(@as(f64, 7), percentile(&one, 0.95));
}

test "a paired difference needs its whole interval on one side of zero" {
    const base = [_]f64{ 100, 110, 90, 105, 95, 100, 102, 98 };
    var half: [8]f64 = undefined;
    for (base, &half) |b, *h| h.* = b / 2;
    const faster = try pairedDelta(std.testing.allocator, &base, &half);
    try std.testing.expectApproxEqAbs(@as(f64, -50), faster.median, 1e-9);
    try std.testing.expectEqual(Delta.Verdict.faster, faster.verdict());
    const slower = try pairedDelta(std.testing.allocator, &half, &base);
    try std.testing.expectEqual(Delta.Verdict.slower, slower.verdict());
    const mixed = [_]f64{ 101, 109, 91, 104, 96, 99, 103, 97 };
    try std.testing.expectEqual(Delta.Verdict.noise, (try pairedDelta(std.testing.allocator, &base, &mixed)).verdict());
}

test "a child process is measured and its exit status kept" {
    const ok = try spawn(&[_:null]?[*:0]const u8{"/usr/bin/true"}, "/dev/null", "/dev/null");
    try std.testing.expectEqual(@as(c_int, 0), ok.status);
    try std.testing.expect(ok.sample.wall > 0 and ok.sample.instr > 0 and ok.sample.peak > 0);
    const bad = try spawn(&[_:null]?[*:0]const u8{"/usr/bin/false"}, "/dev/null", "/dev/null");
    try std.testing.expectEqual(@as(c_int, 1 << 8), bad.status);
    try std.testing.expectError(error.SpawnFailed, spawn(&[_:null]?[*:0]const u8{"/nonexistent"}, "/dev/null", "/dev/null"));
}
