//! Compares ZLLVM with the pinned opt and llc on the same IR: `zig build differential [-- options]`.
//!
//! The corpus is compiled in both modes; the objects have to be byte-identical to the reference, their debug
//! information has to verify, and the linked programs have to print what corpus/expect says. Programs marked
//! `cross` are also linked with one object of each compiler, which checks the calling convention.
//!
//! --ir DIR       also compare every .ll file in DIR, retargeted to macOS (for LLVM's own tests); repeatable
//! --fast-debug   use ZLLVM's `fast_debug` mode for debug. Its objects differ from the reference by design, so only
//!                whether they compile is compared; the programs still have to link, run and verify
//! --jobs N       parallel compiles (default 6)
//! --out FILE     write one tab-separated line per comparison
const std = @import("std");
const corpus = @import("corpus.zig");
const Context = corpus.Context;
const Mode = corpus.Mode;

const Outcome = enum {
    identical,
    both_fail,
    different,
    not_compared,
    only_zllvm_fails,
    only_reference_fails,

    /// ZLLVM may accept what the reference rejects only if that is looked at, so it counts too.
    fn isMismatch(o: Outcome) bool {
        return o != .identical and o != .both_fail and o != .not_compared;
    }
};

/// Differences that come from how the reference is run, each checked by hand against LLVM 23.1.8.
/// Anything else is a failure, and so is an entry here that is compared and no longer differs, unless it differs only `sometimes`.
const Known = struct { name: []const u8, mode: Mode, outcome: Outcome, reason: []const u8, sometimes: bool = false };
const known = [_]Known{
    .{ .name = "arm64ec-alias.ll", .mode = .release, .outcome = .only_reference_fails, .reason = "opt writes bitcode that llc cannot read; through textual IR both agree" },
    .{ .name = "arm64ec-hybrid-patchable.ll", .mode = .release, .outcome = .only_reference_fails, .reason = "opt writes bitcode that llc cannot read; through textual IR both agree" },
    .{ .name = "callbr-asm-outputs-indirect-isel.ll", .mode = .debug, .outcome = .only_reference_fails, .reason = "llc verifies the IR again before selection; equal with -disable-verify" },
    .{ .name = "callbr-asm-outputs-indirect-isel.ll", .mode = .release, .outcome = .only_reference_fails, .reason = "llc verifies the IR again before selection" },
    .{ .name = "swifttail-funclet.ll", .mode = .release, .outcome = .different, .reason = "writing the module between opt and llc drops types; clang, in one process, emits the same entries as ZLLVM" },
};

/// With --fast-debug: what LLVM's fast selector cannot do, or does where GlobalISel cannot. `llc -O0 -fast-isel` gives
/// the same results.
const known_fast = [_]Known{
    .{ .name = "aarch64-mops-mte.ll", .mode = .debug, .outcome = .only_zllvm_fails, .reason = "memory tagging" },
    .{ .name = "callbr-asm-outputs-indirect-isel.ll", .mode = .debug, .outcome = .only_reference_fails, .reason = "llc verifies the IR again before selection" },
    .{ .name = "inlineasm-X-constraint.ll", .mode = .debug, .outcome = .only_reference_fails, .reason = "GlobalISel assembles an operand it cannot encode" },
    .{ .name = "llvm.sincospi.ll", .mode = .debug, .outcome = .only_reference_fails, .reason = "GlobalISel does not finish" },
    .{ .name = "masked-sdiv-fixed-length.ll", .mode = .debug, .outcome = .only_reference_fails, .reason = "GlobalISel does not finish" },
    .{ .name = "masked-srem-fixed-length.ll", .mode = .debug, .outcome = .only_reference_fails, .reason = "GlobalISel does not finish" },
    .{ .name = "masked-udiv-fixed-length.ll", .mode = .debug, .outcome = .only_reference_fails, .reason = "GlobalISel does not finish" },
    .{ .name = "masked-urem-fixed-length.ll", .mode = .debug, .outcome = .only_reference_fails, .reason = "GlobalISel does not finish" },
    .{ .name = "vector-extract-last-active.ll", .mode = .debug, .outcome = .only_reference_fails, .reason = "GlobalISel does not finish" },
    .{ .name = "preserve_nonecc_swift.ll", .mode = .debug, .outcome = .only_zllvm_fails, .reason = "Swift attributes with preserve_none" },
    .{ .name = "ptrauth-call-rv-marker.ll", .mode = .debug, .outcome = .only_zllvm_fails, .reason = "authenticated calls (arm64e)" },
    .{ .name = "ptrauth-call.ll", .mode = .debug, .outcome = .only_zllvm_fails, .reason = "authenticated calls (arm64e)" },
    .{ .name = "ptrauth-invoke.ll", .mode = .debug, .outcome = .only_zllvm_fails, .reason = "authenticated calls (arm64e)" },
    .{ .name = "ptrauth-tls-darwin.ll", .mode = .debug, .outcome = .only_zllvm_fails, .reason = "authenticated calls (arm64e)" },
    .{ .name = "sve-fixed-length-functions.ll", .mode = .debug, .outcome = .only_zllvm_fails, .reason = "SVE; reads freed memory and sometimes crashes", .sometimes = true },
    .{ .name = "unsupported-cc-call.ll", .mode = .debug, .outcome = .only_reference_fails, .reason = "GlobalISel refuses the calling convention" },
};

fn findKnown(name: []const u8, mode: Mode, fast_debug: bool) ?Known {
    const list: []const Known = if (fast_debug and mode == .debug) &known_fast else &known;
    for (list) |k| if (k.mode == mode and std.mem.eql(u8, k.name, name)) return k;
    return null;
}

const Input = struct {
    name: []const u8,
    path: []const u8,
    outcome: [2]Outcome = undefined,
    note: [2][]const u8 = .{ "", "" },
    modes: []const Mode,
};

const State = struct { ctx: Context, inputs: []Input, fast_debug: bool = false };

const target_header = "target datalayout = \"e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32\"\n" ++
    "target triple = \"arm64-apple-macosx27.0.0\"\n";

fn object(ctx: Context, input: Input, mode: Mode, who: []const u8) ![]const u8 {
    return ctx.format("{s}.{t}.{s}.o", .{ input.path, mode, who });
}

fn firstLine(text: []const u8) []const u8 {
    const line = std.mem.sliceTo(std.mem.trimStart(u8, text, "\n "), '\n');
    return line[0..@min(line.len, 160)];
}

fn compare(state: State, index: usize) !void {
    const ctx = state.ctx;
    const input = &state.inputs[index];
    for (input.modes) |mode| {
        const m = @backingInt(mode);
        const reference = try object(ctx, input.*, mode, "llvm");
        const ours = try object(ctx, input.*, mode, "zllvm");
        const want = switch (mode) {
            .debug => try ctx.run(&.{ try ctx.tool("llc"), "-O0", "-filetype=obj", input.path, "-o", reference }),
            .release => r: {
                const optimized = try ctx.format("{s}.opt.bc", .{input.path});
                defer ctx.delete(optimized);
                const opt = try ctx.run(&.{ try ctx.tool("opt"), "-passes=default<O3>", input.path, "-o", optimized });
                if (!opt.ok) break :r opt;
                break :r try ctx.run(&.{ try ctx.tool("llc"), "-O3", "-filetype=obj", optimized, "-o", reference });
            },
        };
        const fast = state.fast_debug and mode == .debug;
        const got = try ctx.run(&.{ ctx.zllvm, if (fast) "fast_debug" else @tagName(mode), input.path, ours });
        input.outcome[m] = if (want.ok and got.ok)
            (if (fast) .not_compared else if (std.mem.eql(u8, try ctx.read(reference), try ctx.read(ours))) .identical else .different)
        else if (want.ok) .only_zllvm_fails else if (got.ok) .only_reference_fails else .both_fail;
        if (!got.ok) input.note[m] = firstLine(got.stderr) else if (!want.ok) input.note[m] = firstLine(want.stderr);
    }
}

const Retarget = struct { ctx: Context, dir: []const u8, work: []const u8, names: []const []const u8, inputs: []Input };

fn retarget(r: Retarget, index: usize) !void {
    const ctx = r.ctx;
    const name = r.names[index];
    const text = try ctx.read(try ctx.path(&.{ r.dir, name }));
    var out: std.ArrayList(u8) = .empty;
    try out.appendSlice(ctx.arena, target_header);
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |line| {
        if (std.mem.startsWith(u8, line, "target ")) continue;
        try out.appendSlice(ctx.arena, line);
        try out.append(ctx.arena, '\n');
    }
    const path = try ctx.path(&.{ r.work, name });
    try ctx.write(path, out.items);
    r.inputs[index] = .{ .name = name, .path = path, .modes = &.{ .debug, .release } };
}

fn emitCorpus(state: State, index: usize) !void {
    const input = state.inputs[index];
    var i: usize = 0;
    for (state.ctx.manifest.programs) |p| for (p.src) |src| for (std.enums.values(Mode)) |mode| {
        if (i == index) return state.ctx.emitIr(p, src, mode, input.path);
        i += 1;
    };
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var args: std.ArrayList([]const u8) = .empty;
    for ((try init.minimal.args.toSlice(arena))[1..]) |a| try args.append(arena, a);
    const jobs = try std.fmt.parseInt(usize, corpus.takeOption(&args, "--jobs") orelse "6", 10);
    const out_path = corpus.takeOption(&args, "--out");
    var dirs: std.ArrayList([]const u8) = .empty;
    while (corpus.takeOption(&args, "--ir")) |d| try dirs.append(arena, d);
    const fast_debug = corpus.takeFlag(&args, "--fast-debug");
    const ctx: Context = try .init(init, &args, "differential");
    if (args.items.len != 0) corpus.fatal("unknown option {s}", .{args.items[0]});

    // Corpus: one input per source file and mode, because the front end's flags differ.
    var inputs: std.ArrayList(Input) = .empty;
    for (ctx.manifest.programs) |p| for (p.src) |src| for (std.enums.values(Mode)) |mode| {
        const stem = std.fs.path.basename(src);
        try inputs.append(arena, .{
            .name = try ctx.format("{s}/{s}", .{ p.name, stem }),
            .path = try ctx.format("{s}/{s}.{s}.{t}.{s}", .{ ctx.work, p.name, stem, mode, if (p.isZig()) "bc" else "ll" }),
            .modes = if (mode == .debug) &.{.debug} else &.{.release},
        });
    };
    try corpus.parallel(jobs, inputs.items.len, State{ .ctx = ctx, .inputs = inputs.items }, emitCorpus);
    const corpus_count = inputs.items.len;

    for (dirs.items, 0..) |d, n| {
        const work = try ctx.format("{s}/ir{d}", .{ ctx.work, n }); // names repeat between directories
        try std.Io.Dir.cwd().createDirPath(init.io, work);
        var names: std.ArrayList([]const u8) = .empty;
        var dir = try std.Io.Dir.cwd().openDir(init.io, d, .{ .iterate = true });
        defer dir.close(init.io);
        var it = dir.iterate();
        while (try it.next(init.io)) |entry|
            if (entry.kind == .file and std.mem.endsWith(u8, entry.name, ".ll")) try names.append(arena, try arena.dupe(u8, entry.name));
        std.mem.sort([]const u8, names.items, {}, struct {
            fn less(_: void, a: []const u8, b: []const u8) bool {
                return std.mem.lessThan(u8, a, b);
            }
        }.less);
        const slots = try inputs.addManyAsSlice(arena, names.items.len);
        try corpus.parallel(jobs, names.items.len, Retarget{ .ctx = ctx, .dir = d, .work = work, .names = names.items, .inputs = slots }, retarget);
    }
    const state: State = .{ .ctx = ctx, .inputs = inputs.items, .fast_debug = fast_debug };
    try corpus.parallel(jobs, inputs.items.len, state, compare);

    var tsv: std.ArrayList(u8) = .empty;
    var failures: usize = 0;
    var explained: usize = 0;
    for ([_][]Input{ inputs.items[0..corpus_count], inputs.items[corpus_count..] }, [_][]const u8{ "corpus", "ir" }) |group, label| {
        if (group.len == 0) continue;
        var counts = std.mem.zeroes([2][std.enums.values(Outcome).len]usize);
        for (group) |input| for (input.modes) |mode| {
            const m = @backingInt(mode);
            const outcome = input.outcome[m];
            counts[m][@backingInt(outcome)] += 1;
            const expected = if (label[0] == 'i') findKnown(input.name, mode, fast_debug) else null;
            if (expected != null and expected.?.outcome == outcome) {
                explained += 1;
                std.debug.print("known {t}\t{s}\t{t}\t{s}\n", .{ outcome, input.name, mode, expected.?.reason });
            } else if (outcome.isMismatch() or (expected != null and !expected.?.sometimes)) {
                failures += 1;
                std.debug.print("{t}\t{s}\t{t}\t{s}\n", .{ outcome, input.name, mode, input.note[m] });
            }
            try tsv.appendSlice(arena, try ctx.format("{s}\t{s}\t{t}\t{t}\t{s}\n", .{ label, input.name, mode, outcome, input.note[m] }));
        };
        for (std.enums.values(Mode)) |mode| {
            std.debug.print("{s} {t}:", .{ label, mode });
            for (std.enums.values(Outcome)) |o| std.debug.print(" {t}={d}", .{ o, counts[@backingInt(mode)][@backingInt(o)] });
            std.debug.print("\n", .{});
        }
    }
    failures += try runPrograms(ctx, jobs, inputs.items[0..corpus_count], &tsv);
    if (out_path) |p| try ctx.write(p, tsv.items);
    std.debug.print("{d} failure(s), {d} known difference(s)\n", .{ failures, explained });
    if (failures != 0) std.process.exit(1);
}

/// One program to link and run, or one debug object whose debug information has to verify.
const Check = struct {
    program: corpus.Program,
    mode: Mode,
    variant: usize,
    objects: []const []const u8,
    kind: enum { run, debug_info },
    pass: bool = false,
    note: []const u8 = "",
};

const Checks = struct { ctx: Context, items: []Check };

fn check(checks: Checks, index: usize) !void {
    const ctx = checks.ctx;
    const item = &checks.items[index];
    const p = item.program;
    switch (item.kind) {
        .debug_info => {
            const r = try ctx.run(&.{ try ctx.tool("llvm-dwarfdump"), "--verify", "--quiet", item.objects[0] });
            item.pass = r.ok;
            item.note = firstLine(r.stdout);
        },
        .run => {
            const exe = try ctx.format("{s}/{s}.{t}.{d}", .{ ctx.work, p.name, item.mode, item.variant });
            const linked = try ctx.run(try ctx.linkArgv(p, item.objects, exe));
            const r = if (linked.ok) try ctx.run(&.{ exe, "1" }) else linked;
            item.pass = linked.ok and std.meta.eql(r.term, .{ .exited = p.exit }) and std.mem.eql(u8, r.stdout, try ctx.expected(p, 1));
            item.note = firstLine(r.stderr);
        },
    }
}

/// Links and runs every corpus program, and verifies the debug information of its debug objects.
fn runPrograms(ctx: Context, jobs: usize, inputs: []const Input, tsv: *std.ArrayList(u8)) !usize {
    var checks: std.ArrayList(Check) = .empty;
    var next: usize = 0;
    for (ctx.manifest.programs) |p| {
        const mine = inputs[next..][0 .. p.src.len * 2];
        next += mine.len;
        for (std.enums.values(Mode)) |mode| {
            // Variant 0 is all ZLLVM; for cross programs, variant N takes object N from the reference.
            for (0..if (p.cross) p.src.len + 1 else 1) |variant| {
                const objects = try ctx.arena.alloc([]const u8, p.src.len);
                for (objects, 0..) |*o, s|
                    o.* = try object(ctx, mine[s * 2 + @backingInt(mode)], mode, if (variant == s + 1) "llvm" else "zllvm");
                try checks.append(ctx.arena, .{ .program = p, .mode = mode, .variant = variant, .objects = objects, .kind = .run });
                if (variant == 0 and mode == .debug) for (0..objects.len) |s|
                    try checks.append(ctx.arena, .{ .program = p, .mode = mode, .variant = s, .objects = objects[s..][0..1], .kind = .debug_info });
            }
        }
    }
    try corpus.parallel(jobs, checks.items.len, Checks{ .ctx = ctx, .items = checks.items }, check);

    var failures: usize = 0;
    for (checks.items) |item| {
        const line = try ctx.format("{t}\t{s}\t{t}\t{s}\tvariant {d} {s}\n", .{ item.kind, item.program.name, item.mode, if (item.pass) "pass" else "fail", item.variant, if (item.pass) "" else item.note });
        try tsv.appendSlice(ctx.arena, line);
        if (item.pass) continue;
        failures += 1;
        std.debug.print("{s}", .{line});
    }
    std.debug.print("programs run and debug info verified: {d} of {d} passed\n", .{ checks.items.len - failures, checks.items.len });
    return failures;
}
