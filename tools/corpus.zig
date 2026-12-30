//! Shared by tools/differential.zig and tools/bench.zig: command line, corpus manifest, child processes
//! and a parallel loop. The compile commands for C and C++ are those of tools/corpus.py, which has no Zig programs.
const std = @import("std");
const Io = std.Io;
const Allocator = std.mem.Allocator;

pub const Mode = enum {
    debug,
    release,

    /// What the front end does; the IR passes and the code generation are left to the back end under test.
    fn frontend(mode: Mode) []const []const u8 {
        return switch (mode) {
            .debug => &.{ "-O0", "-g" },
            .release => &.{ "-O2", "-Xclang", "-disable-llvm-passes" },
        };
    }

    fn zig(mode: Mode) []const u8 {
        return switch (mode) {
            .debug => "Debug",
            .release => "ReleaseFast",
        };
    }
};

pub const Program = struct {
    name: []const u8,
    kind: []const u8,
    src: []const []const u8,
    flags: []const []const u8 = &.{},
    cross: bool = false,
    exit: u8 = 0,
    bench: ?u32 = null,

    pub fn isCxx(p: Program) bool {
        for (p.src) |s| if (std.mem.endsWith(u8, s, ".cpp")) return true;
        return false;
    }

    pub fn isZig(p: Program) bool {
        return std.mem.endsWith(u8, p.src[0], ".zig");
    }
};

const Manifest = struct {
    std: struct { c: []const u8, cxx: []const u8 },
    flags: []const []const u8,
    programs: []Program, // `init` adds those of `zig`
    zig: []const Program,
};

pub const Context = struct {
    io: Io,
    arena: Allocator, // thread-safe, never freed: these are short-lived tools
    llvm_bin: []const u8,
    llvm_src: []const u8,
    root: []const u8,
    zllvm: []const u8,
    zig: []const u8,
    /// Zig's compiler-rt, which its programs need for 128-bit arithmetic.
    zig_rt: []const u8,
    sdk: []const u8,
    work: []const u8,
    manifest: Manifest,
    environ: *std.process.Environ.Map,

    /// Takes `--llvm-bin`, `--llvm-src`, `--zig` and `--zllvm`, which build.zig passes, out of `args`.
    /// Has to run in the root of the repository.
    pub fn init(process: std.process.Init, args: *std.ArrayList([]const u8), label: []const u8) !Context {
        const io = process.io;
        const arena = process.arena.allocator();
        var ctx: Context = undefined;
        ctx.io = io;
        ctx.arena = arena;
        // Some of LLVM's tests end in a fatal error; symbolizing each backtrace would take minutes.
        ctx.environ = process.environ_map;
        try ctx.environ.put("LLVM_DISABLE_SYMBOLIZATION", "1");
        try ctx.environ.put("LLVM_DISABLE_CRASH_REPORT", "1");
        ctx.llvm_bin = takeOption(args, "--llvm-bin") orelse fatal("missing --llvm-bin", .{});
        const llvm_src = takeOption(args, "--llvm-src") orelse fatal("missing --llvm-src", .{});
        ctx.llvm_src = try Io.Dir.cwd().realPathFileAlloc(io, llvm_src, arena);
        ctx.root = try std.process.currentPathAlloc(io, arena);
        const zllvm = takeOption(args, "--zllvm") orelse fatal("missing --zllvm", .{});
        ctx.zllvm = try Io.Dir.cwd().realPathFileAlloc(io, zllvm, arena);
        ctx.zig = takeOption(args, "--zig") orelse fatal("missing --zig", .{});
        const sdk = try ctx.exec(&.{ "/usr/bin/xcrun", "--sdk", "macosx", "--show-sdk-path" });
        ctx.sdk = std.mem.trim(u8, sdk, " \n");
        const text = try Io.Dir.cwd().readFileAlloc(io, try ctx.path(&.{ ctx.root, "corpus/manifest.json" }), arena, .limited(1 << 20));
        const raw = try std.json.parseFromSliceLeaky(Manifest, arena, text, .{ .ignore_unknown_fields = true });
        ctx.manifest = raw;
        ctx.manifest.programs = try std.mem.concat(arena, Program, &.{ raw.programs, raw.zig });
        for (ctx.manifest.programs) |*p| {
            p.src = try ctx.substitute(p.src);
            p.flags = try ctx.substitute(p.flags);
        }
        ctx.work = try ctx.path(&.{ ctx.root, ".zig-cache", label });
        Io.Dir.cwd().deleteTree(io, ctx.work) catch {};
        try Io.Dir.cwd().createDirPath(io, ctx.work);
        const empty = try ctx.path(&.{ ctx.work, "empty.zig" });
        try ctx.write(empty, "");
        ctx.zig_rt = try ctx.path(&.{ ctx.work, "libzigrt.a" });
        _ = try ctx.exec(try ctx.zigArgv("build-lib", empty, .release, &.{ "-static", "-fcompiler-rt", try ctx.format("-femit-bin={s}", .{ctx.zig_rt}) }));
        return ctx;
    }

    fn substitute(ctx: Context, list: []const []const u8) ![]const []const u8 {
        const out = try ctx.arena.alloc([]const u8, list.len);
        const build = std.fs.path.dirname(ctx.llvm_bin).?;
        for (list, out) |s, *o| {
            const a = try std.mem.replaceOwned(u8, ctx.arena, s, "${LLVM_SRC}", ctx.llvm_src);
            o.* = try std.mem.replaceOwned(u8, ctx.arena, a, "${LLVM_BUILD}", build);
        }
        return out;
    }

    pub fn path(ctx: Context, parts: []const []const u8) ![]const u8 {
        return std.fs.path.join(ctx.arena, parts);
    }

    pub fn format(ctx: Context, comptime fmt: []const u8, args: anytype) ![]const u8 {
        return std.fmt.allocPrint(ctx.arena, fmt, args);
    }

    pub fn tool(ctx: Context, name: []const u8) ![]const u8 {
        return ctx.path(&.{ ctx.llvm_bin, name });
    }

    pub fn read(ctx: Context, file: []const u8) ![]const u8 {
        return Io.Dir.cwd().readFileAlloc(ctx.io, file, ctx.arena, .limited(1 << 30));
    }

    pub fn write(ctx: Context, file: []const u8, data: []const u8) !void {
        try Io.Dir.cwd().writeFile(ctx.io, .{ .sub_path = file, .data = data });
    }

    pub fn delete(ctx: Context, file: []const u8) void {
        Io.Dir.cwd().deleteFile(ctx.io, file) catch {};
    }

    pub const Result = struct {
        ok: bool,
        term: std.process.Child.Term,
        stdout: []const u8,
        stderr: []const u8,
    };

    /// Runs a command in the corpus directory. `ok` is false for a non-zero exit, a signal or a timeout.
    pub fn run(ctx: Context, argv: []const []const u8) !Result {
        const r = std.process.run(ctx.arena, ctx.io, .{
            .argv = argv,
            .cwd = .{ .path = try ctx.path(&.{ ctx.root, "corpus" }) },
            .environ_map = ctx.environ,
            .timeout = .{ .duration = .{ .raw = .fromSeconds(30), .clock = .awake } },
        }) catch |err| switch (err) {
            error.Timeout => return .{ .ok = false, .term = .{ .exited = 124 }, .stdout = "", .stderr = "timeout" },
            else => return err,
        };
        return .{ .ok = r.term == .exited and r.term.exited == 0, .term = r.term, .stdout = r.stdout, .stderr = r.stderr };
    }

    /// Like `run`, for commands that have to succeed.
    pub fn exec(ctx: Context, argv: []const []const u8) ![]const u8 {
        const r = try ctx.run(argv);
        if (!r.ok) fatal("{s} failed: {s}", .{ try std.mem.join(ctx.arena, " ", argv), r.stderr });
        return r.stdout;
    }

    /// The cache is in the work directory, which starts empty: a cached compile would write no IR.
    fn zigArgv(ctx: Context, command: []const u8, src: []const u8, mode: Mode, more: []const []const u8) ![]const []const u8 {
        return std.mem.concat(ctx.arena, []const u8, &.{
            &.{ ctx.zig, command, src, "-O", mode.zig(), "-fllvm", "-target", "aarch64-macos.27.0" },
            &.{ "--cache-dir", try ctx.path(&.{ ctx.work, "zig-cache" }) },
            more,
        });
    }

    /// Compiles one corpus source to unoptimized bitcode or textual IR for a back end. Zig sources give only
    /// bitcode: the text that Zig 0.17.1 prints is not valid IR.
    pub fn emitIr(ctx: Context, p: Program, src: []const u8, mode: Mode, out: []const u8) !void {
        if (p.src.len != 0 and p.isZig()) {
            std.debug.assert(std.mem.endsWith(u8, out, ".bc"));
            _ = try ctx.exec(try ctx.zigArgv("build-exe", src, mode, &.{ "-fno-emit-bin", try ctx.format("--verbose-llvm-bc={s}", .{out}) }));
            return;
        }
        var argv: std.ArrayList([]const u8) = .empty;
        const is_cxx = std.mem.endsWith(u8, src, ".cpp");
        try argv.appendSlice(ctx.arena, &.{ try ctx.tool("clang"), if (is_cxx) ctx.manifest.std.cxx else ctx.manifest.std.c });
        try argv.appendSlice(ctx.arena, ctx.manifest.flags);
        try argv.appendSlice(ctx.arena, p.flags);
        try argv.appendSlice(ctx.arena, mode.frontend());
        try argv.appendSlice(ctx.arena, &.{
            "-isysroot",
            ctx.sdk,
            try ctx.format("-ffile-prefix-map={s}/corpus=corpus", .{ctx.root}),
            try ctx.format("-ffile-prefix-map={s}=llvm-project", .{ctx.llvm_src}),
            "-emit-llvm",
            if (std.mem.endsWith(u8, out, ".ll")) "-S" else "-c",
            src,
            "-o",
            out,
        });
        _ = try ctx.exec(argv.items);
    }

    pub fn linkArgv(ctx: Context, p: Program, objects: []const []const u8, out: []const u8) ![]const []const u8 {
        var argv: std.ArrayList([]const u8) = .empty;
        try argv.append(ctx.arena, try ctx.tool(if (p.isCxx()) "clang++" else "clang"));
        try argv.appendSlice(ctx.arena, objects);
        if (p.isZig()) try argv.append(ctx.arena, ctx.zig_rt);
        try argv.appendSlice(ctx.arena, &.{ "-isysroot", ctx.sdk, "-o", out });
        return argv.items;
    }

    pub fn expected(ctx: Context, p: Program, scale: u32) ![]const u8 {
        return ctx.read(try ctx.format("{s}/corpus/expect/{s}.{d}.txt", .{ ctx.root, p.name, scale }));
    }
};

pub fn takeFlag(args: *std.ArrayList([]const u8), name: []const u8) bool {
    for (args.items, 0..) |a, i| if (std.mem.eql(u8, a, name)) {
        _ = args.orderedRemove(i);
        return true;
    };
    return false;
}

pub fn takeOption(args: *std.ArrayList([]const u8), name: []const u8) ?[]const u8 {
    for (args.items, 0..) |a, i| {
        if (!std.mem.eql(u8, a, name)) continue;
        if (i + 1 == args.items.len) fatal("{s} needs a value", .{name});
        const value = args.items[i + 1];
        args.replaceRangeAssumeCapacity(i, 2, &.{});
        return value;
    }
    return null;
}

/// Calls `function(context, index)` for every index below `count` on up to `jobs` threads.
pub fn parallel(jobs: usize, count: usize, context: anytype, comptime function: fn (@TypeOf(context), usize) anyerror!void) !void {
    const Shared = struct {
        next: std.atomic.Value(usize) = .init(0),
        failure: std.atomic.Value(u16) = .init(0),
        fn work(self: *@This(), n: usize, inner: @TypeOf(context)) void {
            while (self.failure.load(.monotonic) == 0) {
                const i = self.next.fetchAdd(1, .monotonic);
                if (i >= n) return;
                function(inner, i) catch |err| self.failure.store(@intFromError(err), .monotonic);
            }
        }
    };
    var shared: Shared = .{};
    var threads: [32]std.Thread = undefined;
    const n = @max(1, @min(jobs, threads.len, count));
    for (threads[0..n]) |*t| t.* = try std.Thread.spawn(.{}, Shared.work, .{ &shared, count, context });
    for (threads[0..n]) |t| t.join();
    const failure = shared.failure.load(.monotonic);
    if (failure != 0) return @errorFromInt(failure);
}

pub fn fatal(comptime fmt: []const u8, args: anytype) noreturn {
    std.debug.print("error: " ++ fmt ++ "\n", args);
    std.process.exit(1);
}
