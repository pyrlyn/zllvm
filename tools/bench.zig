//! Measures ZLLVM against LLVM, or against an earlier ZLLVM: `zig build bench -Doptimize=ReleaseFast [-- options]`.
//!
//! The protocol is that of docs/measurement-protocol.md: every sample is a new process whose outputs were deleted
//! first; one warm-up round is dropped; a round runs every case once per side, back to back, in rotating order.
//! That is process-cold with a warm page cache. Nothing here is incremental, and nothing is disk-cold.
//!
//! --base ZLLVM     compare with this earlier zllvm binary, and with a control: the same binary, signed again.
//!                  Without it the reference is LLVM itself: `llc -O0` for debug and `clang -cc1 -O3` for release,
//!                  each one process that reads the same bitcode and writes the same bytes, without the verifier
//! --suite LIST     of startup, compile, stages, link, run, tu (default: all but tu, whose files take seconds each)
//! --case TEXT      only cases whose name contains TEXT
//! --rounds N       measured rounds (default 10)
//! --label NAME     end of the directory name under bench/results (default zig)
const std = @import("std");
const backend = @import("zllvm");
const corpus = @import("corpus.zig");
const measure = @import("measure.zig");
const Context = corpus.Context;
const Mode = corpus.Mode;
const Sample = measure.Sample;
const Argv = [:null]const ?[*:0]const u8;
const modes = std.enums.values(Mode);

const Side = struct { name: []const u8, path: []const u8, kind: enum { llvm, zllvm } };

const Run = struct { commands: []const Argv, outputs: []const []const u8 = &.{}, samples: std.ArrayList(Sample) = .empty };

const Case = struct {
    name: []const u8,
    runs: []?Run, // per side
    /// Of the last command.
    expect: ?struct { exit: u8, stdout: []const u8 } = null,
    /// The command reports its stages on standard output.
    stages: ?*[stage_names.len]std.ArrayList(Sample) = null,
};

const Sizes = struct {
    name: []const u8,
    /// Per side: all object files, their __text, the linked executable, its __text.
    values: [][4]u64,
    identical: bool,
    const names = [_][]const u8{ "object files", "object text", "executable", "linked text" };
};

const Bench = struct {
    ctx: Context,
    sides: []const Side,
    ld: []const u8,
    sdk_version: []const u8,
    cases: std.ArrayList(Case) = .empty,
    sizes: std.ArrayList(Sizes) = .empty,

    fn argv(b: *Bench, args: []const []const u8) !Argv {
        const out = try b.ctx.arena.allocSentinel(?[*:0]const u8, args.len, null);
        for (args, out) |a, *o| o.* = try b.ctx.arena.dupeSentinel(u8, a, 0);
        return out;
    }

    fn compile(b: *Bench, side: Side, mode: Mode, in: []const u8, out: []const u8) !Argv {
        return switch (side.kind) {
            .zllvm => b.argv(&.{ side.path, @tagName(mode), in, out }),
            .llvm => switch (mode) {
                .debug => b.argv(&.{ try b.ctx.tool("llc"), "-O0", "-disable-verify", "-filetype=obj", in, "-o", out }),
                .release => b.argv(&.{
                    try b.ctx.tool("clang"), "-cc1",                   "-triple",   "arm64-apple-macosx27.0.0", "-O3", "-vectorize-loops",
                    "-vectorize-slp",        "-disable-llvm-verifier", "-emit-obj", "-x",                       "ir",  in,
                    "-o",                    out,
                }),
            },
        };
    }

    fn link(b: *Bench, p: corpus.Program, objects: []const []const u8, out: []const u8) !Argv {
        var args: std.ArrayList([]const u8) = .empty;
        try args.appendSlice(b.ctx.arena, &.{ b.ld, "-dynamic", "-arch", "arm64", "-platform_version", "macos", "27.0.0", b.sdk_version, "-syslibroot", b.ctx.sdk, "-o", out });
        try args.appendSlice(b.ctx.arena, objects);
        if (p.isCxx()) try args.append(b.ctx.arena, "-lc++");
        try args.append(b.ctx.arena, "-lSystem");
        return b.argv(args.items);
    }

    /// Runs commands once, outside the measurement.
    fn prepare(b: *Bench, commands: []const Argv, outputs: []const []const u8) !void {
        var run: Run = .{ .commands = commands, .outputs = outputs };
        _ = try b.sample("setup", &run, null, null);
    }

    fn sample(b: *Bench, name: []const u8, run: *Run, exit: ?u8, stage_sums: ?*[stage_names.len]Sample) !Sample {
        for (run.outputs) |o| b.ctx.delete(o);
        const files = [2][:0]const u8{ try b.ctx.arena.dupeSentinel(u8, try b.ctx.path(&.{ b.ctx.work, "sample.1" }), 0), try b.ctx.arena.dupeSentinel(u8, try b.ctx.path(&.{ b.ctx.work, "sample.2" }), 0) };
        var total: Sample = .{};
        for (run.commands, 1..) |command, n| {
            const got = try measure.spawn(command.ptr, files[0], files[1]);
            const want: c_int = if (n == run.commands.len) @as(c_int, exit orelse 0) << 8 else 0;
            if (got.status != want)
                corpus.fatal("{s}: {s} ended with status {x}: {s}", .{ name, command[0].?, got.status, try b.ctx.read(files[1]) });
            total.add(got.sample);
            if (stage_sums) |sums| try readStages(try b.ctx.read(files[0]), got.sample, sums);
        }
        return total;
    }

    /// Adds a case with a run per side; a side without the case has null.
    fn add(b: *Bench, case: Case) !void {
        try b.cases.append(b.ctx.arena, case);
    }

    fn startupCases(b: *Bench, self: []const u8) !void {
        const empty = try b.ctx.path(&.{ b.ctx.work, "empty.bc" });
        const source = try b.ctx.path(&.{ b.ctx.work, "empty.c" });
        try b.ctx.write(source, "");
        try b.ctx.emitIr(.{ .name = "empty", .kind = "startup", .src = &.{} }, source, .debug, empty);
        for (modes) |mode| {
            const runs = try b.ctx.arena.alloc(?Run, b.sides.len);
            for (b.sides, runs) |side, *run| {
                const out = try b.ctx.format("{s}/empty.{s}.{t}.o", .{ b.ctx.work, side.name, mode });
                run.* = .{ .commands = try b.one(Argv, try b.compile(side, mode, empty, out)), .outputs = try b.one([]const u8, out) };
            }
            try b.add(.{ .name = try b.ctx.format("startup/empty/{t}", .{mode}), .runs = runs });
            try b.stageCase("empty", mode, self, &.{empty});
        }
    }

    fn one(b: *Bench, comptime T: type, item: T) ![]const T {
        return b.ctx.arena.dupe(T, &.{item});
    }

    fn stageCase(b: *Bench, name: []const u8, mode: Mode, self: []const u8, inputs: []const []const u8) !void {
        const arena = b.ctx.arena;
        const commands = try arena.alloc(Argv, inputs.len);
        const outputs = try arena.alloc([]const u8, inputs.len);
        for (inputs, commands, outputs, 0..) |in, *command, *out, i| {
            out.* = try b.ctx.format("{s}/{s}.{t}.stages.{d}.o", .{ b.ctx.work, name, mode, i });
            command.* = try b.argv(&.{ self, stages_flag, @tagName(mode), in, out.* });
        }
        const runs = try arena.alloc(?Run, b.sides.len);
        @memset(runs, null);
        runs[current(b.sides)] = .{ .commands = commands, .outputs = outputs };
        const samples = try arena.create([stage_names.len]std.ArrayList(Sample));
        samples.* = @splat(.empty);
        try b.add(.{ .name = try b.ctx.format("stages/{s}/{t}", .{ name, mode }), .runs = runs, .stages = samples });
    }

    /// Compile, stages, link and run of one program in one mode; also records the sizes.
    fn programCases(b: *Bench, p: corpus.Program, mode: Mode, inputs: []const []const u8, self: []const u8, group: []const u8) !void {
        const arena = b.ctx.arena;
        const linked = p.kind.len != 0 and !std.mem.eql(u8, group, "tu");
        const compile_runs = try arena.alloc(?Run, b.sides.len);
        const link_runs = try arena.alloc(?Run, b.sides.len);
        const program_runs = try arena.alloc(?Run, b.sides.len);
        const sizes = try arena.alloc([4]u64, b.sides.len);
        var identical = true;
        var first: []const []const u8 = &.{};
        for (b.sides, 0..) |side, s| {
            const stem = try b.ctx.format("{s}/{s}.{t}.{s}", .{ b.ctx.work, p.name, mode, side.name });
            const kept = try arena.alloc([]const u8, inputs.len);
            const measured = try arena.alloc([]const u8, inputs.len);
            const keep = try arena.alloc(Argv, inputs.len);
            const commands = try arena.alloc(Argv, inputs.len);
            for (inputs, 0..) |in, i| {
                kept[i] = try b.ctx.format("{s}.{d}.o", .{ stem, i });
                measured[i] = try b.ctx.format("{s}.{d}.sample.o", .{ stem, i });
                keep[i] = try b.compile(side, mode, in, kept[i]);
                commands[i] = try b.compile(side, mode, in, measured[i]);
            }
            try b.prepare(keep, kept);
            compile_runs[s] = .{ .commands = commands, .outputs = measured };
            sizes[s] = @splat(0);
            for (kept, 0..) |o, i| {
                const data = try b.ctx.read(o);
                sizes[s][0] += data.len;
                sizes[s][1] += try textSize(data);
                if (s != 0) identical = identical and std.mem.eql(u8, data, try b.ctx.read(first[i]));
            }
            if (s == 0) first = kept;
            if (!linked) continue;
            const exe = try b.ctx.format("{s}.exe", .{stem});
            const sample_exe = try b.ctx.format("{s}.sample.exe", .{stem});
            try b.prepare(&.{try b.link(p, kept, exe)}, &.{exe});
            const data = try b.ctx.read(exe);
            sizes[s][2] = data.len;
            sizes[s][3] = try textSize(data);
            link_runs[s] = .{ .commands = try b.one(Argv, try b.link(p, kept, sample_exe)), .outputs = try b.one([]const u8, sample_exe) };
            program_runs[s] = .{ .commands = try b.one(Argv, try b.argv(&.{ exe, try b.ctx.format("{d}", .{p.bench orelse 1}) })) };
        }
        const name = try b.ctx.format("{s}/{t}", .{ p.name, mode });
        try b.sizes.append(arena, .{ .name = name, .values = sizes, .identical = identical });
        try b.add(.{ .name = try b.ctx.format("{s}/{s}", .{ group, name }), .runs = compile_runs });
        try b.stageCase(p.name, mode, self, inputs);
        if (!linked) return;
        try b.add(.{ .name = try b.ctx.format("link/{s}", .{name}), .runs = link_runs });
        // The speed of generated code is a goal of release only.
        if (p.bench) |scale| if (mode == .release)
            try b.add(.{ .name = try b.ctx.format("run/{s}", .{name}), .runs = program_runs, .expect = .{ .exit = p.exit, .stdout = try b.ctx.expected(p, scale) } });
    }
};

/// The side that is this build: the reference or the earlier build comes first.
fn current(sides: []const Side) usize {
    std.debug.assert(sides.len >= 2);
    return 1;
}

/// Size of the __text sections of a Mach-O file.
fn textSize(data: []const u8) !u64 {
    const macho = std.macho;
    if (data.len < @sizeOf(macho.mach_header_64)) return error.NotMachO;
    const header: *align(1) const macho.mach_header_64 = @ptrCast(data.ptr);
    if (header.magic != macho.MH_MAGIC_64) return error.NotMachO;
    var total: u64 = 0;
    var offset: usize = @sizeOf(macho.mach_header_64);
    for (0..header.ncmds) |_| {
        const command: *align(1) const macho.load_command = @ptrCast(data[offset..][0..@sizeOf(macho.load_command)]);
        if (command.cmd == .SEGMENT_64) {
            const segment: *align(1) const macho.segment_command_64 = @ptrCast(data[offset..][0..@sizeOf(macho.segment_command_64)]);
            for (0..segment.nsects) |i| {
                const at = offset + @sizeOf(macho.segment_command_64) + i * @sizeOf(macho.section_64);
                const section: *align(1) const macho.section_64 = @ptrCast(data[at..][0..@sizeOf(macho.section_64)]);
                if (std.mem.eql(u8, std.mem.sliceTo(&section.sectname, 0), "__text")) total += section.size;
            }
        }
        offset += command.cmdsize;
    }
    return total;
}

// Stages: this program, started again with `stages_flag`, does what src/main.zig does and notes its own resource
// usage whenever a stage begins. `process` is what is left of the whole process: launch, dynamic linking, exit.

const stages_flag = "--measure-stages";
const stage_names = [_][]const u8{"read"} ++ std.meta.fieldNames(backend.Stage) ++ [_][]const u8{ "write", "process" };
const Mark = struct { wall: u64, sample: Sample };
var marks: [stage_names.len]Mark = undefined; // the backend's callback takes no context
var mark_count: usize = 0;

fn mark() void {
    marks[mark_count] = .{ .wall = measure.clock(), .sample = measure.ownUsage() catch std.process.abort() };
    mark_count += 1;
}

fn onStage(stage: backend.Stage) void {
    std.debug.assert(std.mem.eql(u8, stage_names[mark_count], @tagName(stage)));
    mark();
}

fn measureStages(init: std.process.Init, args: []const []const u8) !void {
    const allocator = init.arena.allocator();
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

fn readStages(text: []const u8, process: Sample, sums: *[stage_names.len]Sample) !void {
    var rest = process;
    var lines = std.mem.tokenizeScalar(u8, text, '\n');
    for (sums[0 .. stage_names.len - 1]) |*sum| {
        var fields = std.mem.tokenizeScalar(u8, lines.next() orelse return error.BadStages, ' ');
        var s: Sample = .{};
        inline for (.{ "wall", "instr", "cycles", "peak" }) |f| @field(s, f) = try std.fmt.parseFloat(f64, fields.next() orelse return error.BadStages);
        sum.add(s);
        inline for (.{ "wall", "instr", "cycles" }) |f| @field(rest, f) -= @field(s, f);
    }
    sums[stage_names.len - 1].add(rest);
}

/// Large C++ files of the pinned LLVM tree, with the options of LLVM's own build that change the code.
fn largeFiles(ctx: Context) ![]corpus.Program {
    const files = [_][]const u8{ "Support/APInt", "Support/CommandLine", "IR/Verifier", "CodeGen/SelectionDAG/DAGCombiner" };
    const out = try ctx.arena.alloc(corpus.Program, files.len);
    const build = std.fs.path.dirname(ctx.llvm_bin).?;
    for (files, out) |file, *p| {
        const flags = [_][]const u8{
            "-std=c++17",                              "-DNDEBUG",                                            "-D__STDC_CONSTANT_MACROS", "-D__STDC_FORMAT_MACROS",                                                 "-D__STDC_LIMIT_MACROS",
            "-fno-exceptions",                         "-funwind-tables",                                     "-fno-rtti",                "-fPIC",                                                                  "-fvisibility-inlines-hidden",
            try ctx.format("-I{s}/include", .{build}), try ctx.format("-I{s}/llvm/include", .{ctx.llvm_src}), "-w",                       try ctx.format("-I{s}/lib/{s}", .{ build, std.fs.path.dirname(file).? }), try ctx.format("-ffile-prefix-map={s}=llvm-build", .{build}),
        };
        const src = [_][]const u8{try ctx.format("{s}/llvm/lib/{s}.cpp", .{ ctx.llvm_src, file })};
        p.* = .{ .name = std.fs.path.basename(file), .kind = "tu", .src = try ctx.arena.dupe([]const u8, &src), .flags = try ctx.arena.dupe([]const u8, &flags) };
    }
    return out;
}

const Input = struct { program: corpus.Program, src: []const u8, mode: Mode, path: []const u8 };
const Inputs = struct { ctx: Context, items: []const Input };

fn emitInput(inputs: Inputs, index: usize) !void {
    const input = inputs.items[index];
    try inputs.ctx.emitIr(input.program, input.src, input.mode, input.path);
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var args: std.ArrayList([]const u8) = .empty;
    const all = try init.minimal.args.toSlice(arena);
    for (all[1..]) |a| try args.append(arena, a);
    if (args.items.len == 4 and std.mem.eql(u8, args.items[0], stages_flag)) return measureStages(init, args.items[1..]);

    const rounds = try std.fmt.parseInt(usize, corpus.takeOption(&args, "--rounds") orelse "10", 10);
    const suite = corpus.takeOption(&args, "--suite") orelse "startup,compile,stages,link,run";
    const filter = corpus.takeOption(&args, "--case");
    const label = corpus.takeOption(&args, "--label") orelse "zig";
    const base = corpus.takeOption(&args, "--base");
    if (rounds == 0) corpus.fatal("--rounds has to be at least 1", .{});
    for (label) |ch| if (!std.ascii.isAlphanumeric(ch) and ch != '-' and ch != '_') corpus.fatal("--label takes letters, digits, '-' and '_'", .{});
    const known_suites = [_][]const u8{ "startup", "compile", "stages", "link", "run", "tu" };
    var wanted = std.mem.splitScalar(u8, suite, ',');
    while (wanted.next()) |w| {
        for (known_suites) |k| {
            if (std.mem.eql(u8, w, k)) break;
        } else corpus.fatal("unknown suite {s}", .{w});
    }
    const ctx: Context = try .init(init, &args, "bench");
    if (args.items.len != 0) corpus.fatal("unknown option {s}", .{args.items[0]});
    const self = try std.process.executablePathAlloc(init.io, arena);

    var sides: std.ArrayList(Side) = .empty;
    if (base) |path| {
        const earlier = try std.Io.Dir.cwd().realPathFileAlloc(init.io, path, arena);
        const control = try ctx.path(&.{ ctx.work, "control" });
        _ = try ctx.exec(&.{ "/bin/cp", earlier, control });
        _ = try ctx.exec(&.{ "/usr/bin/codesign", "--force", "--sign", "-", "--identifier", "zllvm.control", control });
        try sides.append(arena, .{ .name = "base", .path = earlier, .kind = .zllvm });
        try sides.append(arena, .{ .name = "zllvm", .path = ctx.zllvm, .kind = .zllvm });
        try sides.append(arena, .{ .name = "control", .path = control, .kind = .zllvm });
    } else {
        try sides.append(arena, .{ .name = "llvm", .path = try ctx.tool("llc"), .kind = .llvm });
        try sides.append(arena, .{ .name = "zllvm", .path = ctx.zllvm, .kind = .zllvm });
    }
    var b: Bench = .{
        .ctx = ctx,
        .sides = sides.items,
        .ld = std.mem.trim(u8, try ctx.exec(&.{ "/usr/bin/xcrun", "--sdk", "macosx", "--find", "ld" }), " \n"),
        .sdk_version = std.mem.trim(u8, try ctx.exec(&.{ "/usr/bin/xcrun", "--sdk", "macosx", "--show-sdk-version" }), " \n"),
    };
    const start_load = measure.load();
    const started = std.mem.trim(u8, try ctx.exec(&.{ "/bin/date", "-u", "+%Y%m%dT%H%M%S" }), " \n");

    // Inputs come from the pinned clang once, so that every side reads the same bytes.
    if (has(suite, "startup")) try b.startupCases(self);
    const groups = [_]struct { name: []const u8, programs: []const corpus.Program }{
        .{ .name = "compile", .programs = if (has(suite, "compile") or has(suite, "stages") or has(suite, "link") or has(suite, "run")) ctx.manifest.programs else &.{} },
        .{ .name = "tu", .programs = if (has(suite, "tu")) try largeFiles(ctx) else &.{} },
    };
    for (groups) |group| {
        var inputs: std.ArrayList(Input) = .empty;
        for (group.programs) |p| for (modes) |mode| for (p.src, 0..) |src, i|
            try inputs.append(arena, .{ .program = p, .src = src, .mode = mode, .path = try ctx.format("{s}/{s}.{t}.{d}.bc", .{ ctx.work, p.name, mode, i }) });
        if (inputs.items.len == 0) continue;
        try corpus.parallel(6, inputs.items.len, Inputs{ .ctx = ctx, .items = inputs.items }, emitInput);
        for (group.programs) |p| for (modes) |mode| {
            var paths: std.ArrayList([]const u8) = .empty;
            for (inputs.items) |in| if (in.mode == mode and std.mem.eql(u8, in.program.name, p.name)) try paths.append(arena, in.path);
            try b.programCases(p, mode, paths.items, self, group.name);
        };
    }

    var cases: std.ArrayList(Case) = .empty;
    for (b.cases.items) |case| {
        const group = std.mem.sliceTo(case.name, '/');
        if (!has(suite, group)) continue;
        if (filter) |f| if (std.mem.find(u8, case.name, f) == null) continue;
        try cases.append(arena, case);
    }
    if (cases.items.len == 0) corpus.fatal("no case matches", .{});

    var loads: std.ArrayList(f64) = .empty;
    for (0..rounds + 1) |round| {
        try loads.append(arena, measure.load());
        for (cases.items, 0..) |*case, index| {
            for (0..case.runs.len) |k| {
                const run = &(case.runs[(k + round + index) % case.runs.len] orelse continue);
                var sums: [stage_names.len]Sample = @splat(.{});
                const got = try b.sample(case.name, run, if (case.expect) |e| e.exit else null, if (case.stages != null) &sums else null);
                if (case.expect) |e| if (!std.mem.eql(u8, e.stdout, try ctx.read(try ctx.path(&.{ ctx.work, "sample.1" }))))
                    corpus.fatal("{s}: wrong output", .{case.name});
                if (round == 0) continue; // warm-up
                try run.samples.append(arena, got);
                if (case.stages) |lists| for (lists, sums) |*list, sum| try list.append(arena, sum);
            }
        }
        std.debug.print("round {d}/{d}, load {d:.1}\n", .{ round, rounds, measure.load() });
    }
    const outcome: Outcome = .{ .b = &b, .cases = cases.items, .rounds = rounds, .suite = suite, .filter = filter, .started = started, .start_load = start_load, .end_load = measure.load(), .loads = loads.items };
    const dir = try ctx.format("{s}/bench/results/{s}-{s}", .{ ctx.root, started, label });
    try std.Io.Dir.cwd().createDirPath(init.io, dir);
    try ctx.write(try ctx.path(&.{ dir, "raw.json" }), try outcome.json());
    const report = try outcome.markdown();
    try ctx.write(try ctx.path(&.{ dir, "report.md" }), report);
    std.debug.print("{s}\n{s}/report.md\n", .{ outcome.summary, dir });
}

fn has(suite: []const u8, name: []const u8) bool {
    var it = std.mem.splitScalar(u8, suite, ',');
    while (it.next()) |s| if (std.mem.eql(u8, s, name)) return true;
    return false;
}

fn columns(arena: std.mem.Allocator, count: usize) ![]const u8 {
    const out = try arena.alloc([]const u8, count);
    @memset(out, "--:|");
    return std.mem.concat(arena, u8, out);
}

const Outcome = struct {
    b: *Bench,
    cases: []const Case,
    rounds: usize,
    suite: []const u8,
    filter: ?[]const u8,
    started: []const u8,
    start_load: f64,
    end_load: f64,
    loads: []const f64,
    summary: []const u8 = "",

    fn line(o: Outcome, argv: []const []const u8) ![]const u8 {
        return std.mem.trim(u8, std.mem.sliceTo(std.mem.trimStart(u8, try o.b.ctx.exec(argv), "\n"), '\n'), " ");
    }

    /// The layout of tools/zbench.py, so that its `report` can check the statistics; with `sizes` and `identical` added.
    fn json(o: Outcome) ![]const u8 {
        const ctx = o.b.ctx;
        var out: std.Io.Writer.Allocating = .init(ctx.arena);
        var j: std.json.Stringify = .{ .writer = &out.writer, .options = .{ .whitespace = .indent_1 } };
        const pin = try ctx.read(try ctx.path(&.{ ctx.root, "toolchain/llvm.pin" }));
        const t = o.started;
        try j.beginObject();
        try j.objectField("meta");
        try j.beginObject();
        try j.objectField("harness");
        try j.write("tools/bench.zig");
        try j.objectField("started");
        try j.write(try ctx.format("{s}-{s}-{s}T{s}:{s}:{s}+00:00", .{ t[0..4], t[4..6], t[6..8], t[9..11], t[11..13], t[13..15] }));
        try j.objectField("host");
        const linker = try ctx.run(&.{ o.b.ld, "-v" });
        const xcode = try ctx.exec(&.{ "/usr/bin/xcodebuild", "-version" });
        try j.write(.{
            .model = try o.line(&.{ "/usr/sbin/sysctl", "-n", "hw.model" }),
            .cpu = try o.line(&.{ "/usr/sbin/sysctl", "-n", "machdep.cpu.brand_string" }),
            .cores = try std.Thread.getCpuCount(),
            .memory_gib = try std.fmt.parseInt(u64, try o.line(&.{ "/usr/sbin/sysctl", "-n", "hw.memsize" }), 10) >> 30,
            .os = try ctx.format("{s} {s}", .{ try o.line(&.{ "/usr/bin/sw_vers", "-productVersion" }), try o.line(&.{ "/usr/bin/sw_vers", "-buildVersion" }) }),
            .xcode = try std.mem.replaceOwned(u8, ctx.arena, std.mem.trim(u8, xcode, "\n"), "\n", ", "),
            .sdk = ctx.sdk,
            .linker = std.mem.sliceTo(linker.stderr, '\n'),
        });
        try j.objectField("repo");
        try j.write(.{
            .commit = try o.line(&.{ "/usr/bin/git", "-C", ctx.root, "rev-parse", "HEAD" }),
            .dirty = (try ctx.exec(&.{ "/usr/bin/git", "-C", ctx.root, "status", "--porcelain", "--untracked-files=no" })).len != 0,
        });
        try j.objectField("llvm_pin");
        try j.beginObject();
        var lines = std.mem.tokenizeScalar(u8, pin, '\n');
        while (lines.next()) |l| if (l[0] != '#') {
            const at = std.mem.findScalar(u8, l, '=') orelse continue;
            try j.objectField(l[0..at]);
            try j.write(l[at + 1 ..]);
        };
        try j.endObject();
        try j.objectField("toolchains");
        try j.beginObject();
        for (o.b.sides) |side| {
            try j.objectField(side.name);
            const tools: []const []const u8 = if (side.kind == .llvm) &.{ try ctx.tool("clang"), try ctx.tool("llc") } else &.{side.path};
            try j.beginObject();
            try j.objectField("bin");
            const home = ctx.environ.get("HOME") orelse "";
            try j.write(try std.mem.replaceOwned(u8, ctx.arena, side.path, home, "~"));
            try j.objectField("version");
            try j.write(if (side.kind == .llvm) try o.line(&.{ tools[0], "--version" }) else "zllvm over LLVM 23.1.8");
            try j.objectField("sha256");
            try j.beginObject();
            for (tools) |tool| {
                var digest: [32]u8 = undefined;
                std.crypto.hash.sha2.Sha256.hash(try ctx.read(tool), &digest, .{});
                try j.objectField(std.fs.path.basename(tool));
                try j.write(try ctx.format("{x}", .{&digest}));
            }
            try j.endObject();
            try j.endObject();
        }
        try j.endObject();
        try j.objectField("protocol");
        try j.write(.{ .rounds = o.rounds, .warmup_rounds = 1, .suites = o.suite, .condition = "process-cold, page-cache-warm", .case = o.filter });
        try j.objectField("load_start");
        try j.write([1]f64{o.start_load});
        try j.objectField("load_end");
        try j.write([1]f64{o.end_load});
        try j.objectField("load_per_round");
        try j.write(o.loads);
        try j.endObject();

        inline for (.{ "text_bytes", "sizes" }) |field| {
            try j.objectField(field);
            try j.beginObject();
            for (o.b.sizes.items) |s| {
                try j.objectField(s.name);
                try j.beginObject();
                for (o.b.sides, s.values) |side, v| {
                    try j.objectField(side.name);
                    if (comptime std.mem.eql(u8, field, "sizes"))
                        try j.write(.{ .object = v[0], .object_text = v[1], .executable = v[2], .linked_text = v[3] })
                    else
                        try j.write(v[1]);
                }
                try j.endObject();
            }
            try j.endObject();
        }
        try j.objectField("identical");
        try j.beginObject();
        for (o.b.sizes.items) |s| {
            try j.objectField(s.name);
            try j.write(s.identical);
        }
        try j.endObject();

        try j.objectField("samples");
        try j.beginObject();
        for (o.cases) |case| {
            try j.objectField(case.name);
            try j.beginObject();
            for (o.b.sides, case.runs) |side, run| if (run) |r| {
                try j.objectField(side.name);
                try writeSamples(&j, r.samples.items);
            };
            try j.endObject();
            if (case.stages) |lists| for (stage_names, lists) |stage, list| {
                try j.objectField(try ctx.format("stage-{s}{s}", .{ stage, case.name["stages".len..] }));
                try j.beginObject();
                try j.objectField(o.b.sides[current(o.b.sides)].name);
                try writeSamples(&j, list.items);
                try j.endObject();
            };
        }
        try j.endObject();
        try j.endObject();
        try out.writer.writeByte('\n');
        return out.written();
    }

    fn writeSamples(j: *std.json.Stringify, samples: []const Sample) !void {
        try j.beginObject();
        inline for (comptime std.meta.fieldNames(Sample)) |f| {
            try j.objectField(f);
            try j.beginArray();
            for (samples) |s| try j.write(@round(@field(s, f) * 1e4) / 1e4);
            try j.endArray();
        }
        try j.endObject();
    }

    fn column(o: Outcome, samples: []const Sample, comptime field: []const u8) ![]f64 {
        const out = try o.b.ctx.arena.alloc(f64, samples.len);
        for (samples, out) |s, *v| v.* = @field(s, field);
        return out;
    }

    const compared = [_][2][]const u8{ .{ "wall", "wall" }, .{ "instr", "instructions" }, .{ "peak", "peak memory" } };

    fn markdown(o: *const Outcome) ![]const u8 {
        const ctx = o.b.ctx;
        const sides = o.b.sides;
        var out: std.Io.Writer.Allocating = .init(ctx.arena);
        const w = &out.writer;
        const cores = try std.Thread.getCpuCount();
        var peak_load = @max(o.start_load, o.end_load);
        for (o.loads) |l| peak_load = @max(peak_load, l);
        try w.print("# Benchmark run {s}\n\n", .{o.started});
        try w.print("`tools/bench.zig`, {d} measured rounds after a warm-up round, process-cold with a warm page cache. Suites: {s}{s}{s}.\n", .{ o.rounds, o.suite, if (o.filter != null) "; cases containing " else "", o.filter orelse "" });
        try w.print("Commit `{s}`; hashes, host and samples are in `raw.json`. Load {d:.1} at the start, {d:.1} at most, on {d} cores.\n", .{ try o.line(&.{ "/usr/bin/git", "-C", ctx.root, "rev-parse", "HEAD" }), peak_load, peak_load, cores });
        if (peak_load > @as(f64, @floatFromInt(cores)) / 4) try w.writeAll("\n> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.\n");
        try w.writeAll("\nWall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired\ndifferences with a bootstrap 95% interval; it counts only if the interval does not contain zero.\n");

        // Ratio of medians per group, as a geometric mean over its cases.
        try w.print("\n## Ratios to `{s}`\n\nGeometric mean over the cases of (median of the side / median of `{s}`), and the cases by verdict.\n\n| group | side | metric | ratio | faster | noise | slower |\n|---|---|---|--:|--:|--:|--:|\n", .{ sides[0].name, sides[0].name });
        for ([_][]const u8{ "startup", "compile", "tu", "link", "run" }) |group| for (modes) |mode| for (sides[1..], 1..) |side, s| {
            inline for (compared) |metric| {
                var logs: f64 = 0;
                var n: usize = 0;
                var verdicts: [3]usize = @splat(0);
                for (o.cases) |case| {
                    if (!std.mem.startsWith(u8, case.name, group) or !std.mem.endsWith(u8, case.name, @tagName(mode))) continue;
                    const a = try o.column(case.runs[0].?.samples.items, metric[0]);
                    const c = try o.column(case.runs[s].?.samples.items, metric[0]);
                    verdicts[@backingInt((try measure.pairedDelta(ctx.arena, a, c)).verdict())] += 1;
                    logs += @log(measure.percentile(c, 0.5) / measure.percentile(a, 0.5));
                    n += 1;
                }
                if (n != 0) try w.print("| {s} {t} | {s} | {s} | {d:.3} | {d} | {d} | {d} |\n", .{ group, mode, side.name, metric[1], @exp(logs / @as(f64, @floatFromInt(n))), verdicts[0], verdicts[2], verdicts[1] });
            }
        };

        for ([_][]const u8{ "startup", "compile", "tu", "link", "run" }) |g| {
            var header = false;
            for (o.cases) |case| {
                if (!std.mem.eql(u8, g, std.mem.sliceTo(case.name, '/'))) continue;
                if (!header) {
                    header = true;
                    try w.print("\n## {s}\n\n| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |\n|---|---|--:|--:|--:|--:|---|---|---|\n", .{g});
                }
                for (sides, case.runs, 0..) |side, run, s| {
                    const samples = run.?.samples.items;
                    const wall = try o.column(samples, "wall");
                    try w.print("| {s} | {s} | {d:.2} | {d:.2} | {d:.2} | {d:.1} |", .{ case.name[g.len + 1 ..], side.name, measure.percentile(wall, 0.5), measure.percentile(wall, 0.95), measure.percentile(try o.column(samples, "instr"), 0.5), measure.percentile(try o.column(samples, "peak"), 0.5) });
                    inline for (compared) |metric| {
                        if (s == 0) try w.writeAll(" |") else {
                            const d = try measure.pairedDelta(ctx.arena, try o.column(case.runs[0].?.samples.items, metric[0]), try o.column(samples, metric[0]));
                            try w.print(" {d:.2}% [{d:.2}, {d:.2}] {t} |", .{ d.median, d.low, d.high, d.verdict() });
                        }
                    }
                    try w.writeByte('\n');
                }
            }
        }

        inline for (.{ .{ "instr", "Millions of instructions retired" }, .{ "wall", "Milliseconds" } }) |metric| {
            var header = false;
            for (o.cases) |case| if (case.stages) |lists| {
                if (!header) {
                    header = true;
                    try w.print("\n## Stages of this build, {s}\n\n{s}, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.\n\n| case |", .{ metric[0], metric[1] });
                    for (stage_names) |n| try w.print(" {s} |", .{n});
                    try w.print("\n|---|{s}\n", .{try columns(ctx.arena, stage_names.len)});
                }
                try w.print("| {s} |", .{case.name["stages/".len..]});
                for (lists) |list| try w.print(" {d:.2} |", .{measure.percentile(try o.column(list.items, metric[0]), 0.5)});
                try w.writeByte('\n');
            };
        }

        if (o.b.sizes.items.len != 0) {
            var same: usize = 0;
            for (o.b.sizes.items) |s| same += @intFromBool(s.identical);
            try w.print("\n## Sizes in bytes\n\nAll sides wrote identical objects for {d} of {d} programs and modes. Text is `__text`.\n\n| program | side |", .{ same, o.b.sizes.items.len });
            for (Sizes.names) |n| try w.print(" {s} |", .{n});
            try w.print("\n|---|---|{s}\n", .{try columns(ctx.arena, Sizes.names.len)});
            for (o.b.sizes.items) |s| for (sides, s.values, 0..) |side, v, i| {
                if (s.identical and i != 0) continue; // the same numbers
                try w.print("| {s} | {s} | {d} | {d} | {d} | {d} |\n", .{ s.name, if (s.identical) "all" else side.name, v[0], v[1], v[2], v[3] });
            };
        }
        return out.written();
    }
};

test "text size counts only __text sections" {
    try std.testing.expectError(error.NotMachO, textSize("not a Mach-O file, but long enough to hold a header"));
    const object = try backend.emitObject(std.testing.allocator, "define i32 @f() { ret i32 1 }", .{ .mode = .release });
    defer std.testing.allocator.free(object);
    try std.testing.expectEqual(@as(u64, 8), try textSize(object)); // mov and ret
}
