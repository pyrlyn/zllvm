const std = @import("std");
const c = @import("llvm_c");
const addressing = @import("addressing.zig");

pub const Mode = enum {
    debug,
    release,
    /// Debug code from LLVM's older and faster instruction selector. Not the code of `llc -O0`, which `debug` gives.
    fast_debug,
};
pub const CompileError = error{
    InvalidIr,
    InvalidModule,
    UnsupportedTarget,
    IncompatibleDataLayout,
    TargetInitializationFailed,
    TargetMachineFailed,
    OptimizationFailed,
    ObjectEmissionFailed,
};
pub const Error = CompileError || std.mem.Allocator.Error;

pub const Severity = enum { warning, @"error" };
pub const Diagnostic = struct { severity: Severity, message: []const u8 };

/// Messages of one compile, in the order LLVM reported them. The caller owns it.
pub const Diagnostics = struct {
    allocator: std.mem.Allocator,
    list: std.ArrayList(Diagnostic) = .empty,

    pub fn init(allocator: std.mem.Allocator) Diagnostics {
        return .{ .allocator = allocator };
    }

    pub fn deinit(self: *Diagnostics) void {
        for (self.list.items) |d| self.allocator.free(d.message);
        self.list.deinit(self.allocator);
        self.* = undefined;
    }

    fn add(self: *Diagnostics, severity: Severity, message: []const u8) std.mem.Allocator.Error!void {
        const copy = try self.allocator.dupe(u8, std.mem.trimEnd(u8, message, "\n"));
        errdefer self.allocator.free(copy);
        try self.list.append(self.allocator, .{ .severity = severity, .message = copy });
    }
};

/// The steps of a compile, in order. Code generation and object writing are one step: LLVM runs them in one
/// pass pipeline. `cleanup` copies the object and frees everything LLVM allocated, or neither (`emitObjectForExit`).
pub const Stage = enum { parse, verify, target, optimize, emit, cleanup };

pub const Options = struct {
    mode: Mode,
    /// Receives LLVM's messages.
    diagnostics: ?*Diagnostics = null,
    /// Called when a step begins, for measurements.
    on_stage: ?*const fn (Stage) void = null,

    fn enter(options: Options, stage: Stage) void {
        if (options.on_stage) |f| f(stage);
    }
};

/// The data layout of arm64 macOS. Textual IR that declares no layout is parsed with it, because the parser
/// derives the alignment of loads, stores and allocas from the layout. It is checked against the target machine.
pub const native_layout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32";

// 0: not initialized, 1: initializing, 2: initialized, 3: failed.
// Only object generation registers the native target; malformed IR does not.
var native_state = std.atomic.Value(u8).init(0);
fn initializeNative() CompileError!void {
    if (native_state.cmpxchgStrong(0, 1, .acq_rel, .acquire) == null) {
        // The parser is what assembles inline assembly; without it LLVM aborts the process.
        const ok = c.LLVMInitializeNativeTarget() == 0 and
            c.LLVMInitializeNativeAsmPrinter() == 0 and
            c.LLVMInitializeNativeAsmParser() == 0;
        native_state.store(if (ok) 2 else 3, .release);
    }
    while (native_state.load(.acquire) == 1) std.atomic.spinLoopHint();
    if (native_state.load(.acquire) != 2) return error.TargetInitializationFailed;
}

/// arm64 macOS only. The triple keeps its spelling and version: they set the object's minimum OS version.
fn isSupportedTriple(triple: []const u8) bool {
    var parts = std.mem.splitScalar(u8, triple, '-');
    const arch = parts.next() orelse return false;
    if (!std.mem.eql(u8, arch, "arm64") and !std.mem.eql(u8, arch, "aarch64")) return false;
    if (!std.mem.eql(u8, parts.next() orelse return false, "apple")) return false;
    const os = parts.next() orelse return false;
    // An environment, such as a simulator. Zig spells out that there is none.
    if (parts.next()) |environment| if (!std.mem.eql(u8, environment, "unknown")) return false;
    if (parts.next() != null) return false;
    for ([_][]const u8{ "macosx", "macos", "darwin" }) |name| {
        if (std.mem.startsWith(u8, os, name))
            return std.mem.indexOfNone(u8, os[name.len..], "0123456789.") == null;
    }
    return false;
}

fn isBitcode(ir: []const u8) bool {
    return std.mem.startsWith(u8, ir, "BC\xc0\xde") or std.mem.startsWith(u8, ir, "\xde\xc0\x17\x0b");
}

/// Collects what LLVM reports. LLVM carries on after an error diagnostic and still produces an object, so
/// `failed` has to be checked after every step that can report one.
const Reporter = struct {
    diagnostics: ?*Diagnostics,
    /// LLVM reported a warning or an error.
    reported: bool = false,
    failed: bool = false,
    out_of_memory: bool = false,

    fn add(self: *Reporter, severity: Severity, message: []const u8) void {
        self.reported = true;
        if (severity == .@"error") self.failed = true;
        const d = self.diagnostics orelse return;
        d.add(severity, message) catch {
            self.out_of_memory = true;
        };
    }

    /// Takes ownership of an LLVM message.
    fn take(self: *Reporter, message: [*c]u8) void {
        if (message == null) return;
        defer c.LLVMDisposeMessage(message);
        self.add(.@"error", std.mem.span(message));
    }

    /// The error to return: running out of memory hides the message, so it wins.
    fn fail(self: *const Reporter, err: CompileError) Error {
        return if (self.out_of_memory) error.OutOfMemory else err;
    }

    fn check(self: *const Reporter, err: CompileError) Error!void {
        if (self.failed or self.out_of_memory) return self.fail(err);
    }

    fn handle(info: c.LLVMDiagnosticInfoRef, context: ?*anyopaque) callconv(.c) void {
        const self: *Reporter = @ptrCast(@alignCast(context.?));
        const severity: Severity = switch (c.LLVMGetDiagInfoSeverity(info)) {
            c.LLVMDSError => .@"error",
            c.LLVMDSWarning => .warning,
            else => return, // remarks and notes
        };
        const text = c.LLVMGetDiagInfoDescription(info);
        defer c.LLVMDisposeMessage(text);
        self.add(severity, std.mem.span(text));
    }
};

/// Whether the parser has run LLVM's verifier on this module and found nothing wrong.
///
/// It does so for every module whose debug info has the current version (`UpgradeDebugInfo` in LLVM's
/// AutoUpgrade.cpp), which is nearly every debug build, and ends the process if the module is invalid. If only the
/// debug info is invalid, it reports a warning and removes it.
///
/// This reads the version as the parser does, from the first flag with that name. `LLVMGetModuleFlag` and its
/// relatives cast the operands without a check, so they are not safe before the module is verified. Whatever is
/// unusual counts as not verified.
fn parserVerified(module: c.LLVMModuleRef, reporter: *const Reporter) bool {
    if (reporter.reported) return false;
    // Reading the flags allocates in the context, so a module without debug info is ruled out first.
    if (c.LLVMGetNamedMetadataNumOperands(module, "llvm.dbg.cu") == 0) return false;
    var buffer: [64]c.LLVMValueRef = undefined; // clang writes about five
    const count = c.LLVMGetNamedMetadataNumOperands(module, "llvm.module.flags");
    if (count > buffer.len) return false;
    c.LLVMGetNamedMetadataOperands(module, "llvm.module.flags", &buffer);
    for (buffer[0..count]) |flag| {
        var operands: [3]c.LLVMValueRef = undefined; // behavior, name, value
        if (c.LLVMGetMDNodeNumOperands(flag) != operands.len) return false;
        c.LLVMGetMDNodeOperands(flag, &operands);
        if (c.LLVMIsAMDString(operands[1]) == null) return false;
        var len: c_uint = 0;
        const name = c.LLVMGetMDString(operands[1], &len);
        if (!std.mem.eql(u8, name[0..len], "Debug Info Version")) continue;
        const version = c.LLVMIsAConstantInt(operands[2]) orelse return false;
        return c.LLVMConstIntGetZExtValue(version) == c.LLVMDebugMetadataVersion();
    }
    return false;
}

fn runPasses(module: c.LLVMModuleRef, machine: c.LLVMTargetMachineRef, passes: [*:0]const u8, reporter: *Reporter) Error!void {
    const options = c.LLVMCreatePassBuilderOptions();
    defer c.LLVMDisposePassBuilderOptions(options);
    if (c.LLVMRunPasses(module, passes, machine, options)) |err| {
        const text = c.LLVMGetErrorMessage(err); // consumes the error
        defer c.LLVMDisposeErrorMessage(text);
        reporter.add(.@"error", std.mem.span(text));
    }
    try reporter.check(error.OptimizationFailed);
}

/// Makes static constructors run in the order the module declares.
///
/// A target machine from the C API has `TargetOptions.UseInitArray` off, and nothing in the C API can set it.
/// The object emitter then sorts `llvm.global_ctors` by priority and writes it backwards, which is right for
/// `.ctors` sections and wrong for Mach-O. So the list is written here sorted, backwards and with one priority,
/// and the emitter turns it round. Mach-O has a single constructor section, so the priority is only an order.
///
/// Destructors become constructors that call `__cxa_atexit`. The code generator would do that after this
/// function and append them to the list, so it is done first.
fn orderConstructors(allocator: std.mem.Allocator, module: c.LLVMModuleRef, machine: c.LLVMTargetMachineRef, reporter: *Reporter) Error!void {
    if (c.LLVMGetNamedGlobal(module, "llvm.global_dtors") != null)
        try runPasses(module, machine, "lower-global-dtors", reporter);
    const global = c.LLVMGetNamedGlobal(module, "llvm.global_ctors") orelse return;
    const init = c.LLVMGetInitializer(global) orelse return;
    if (c.LLVMIsAConstantArray(init) == null) return; // empty
    const count: usize = @intCast(c.LLVMGetNumOperands(init));
    if (count < 2) return;

    const Entry = struct {
        priority: u64,
        value: c.LLVMValueRef,
        fn before(_: void, a: @This(), b: @This()) bool {
            return a.priority < b.priority;
        }
    };
    const entries = try allocator.alloc(Entry, count);
    defer allocator.free(entries);
    var used: usize = 0;
    for (0..count) |i| {
        const value = c.LLVMGetOperand(init, @intCast(i));
        if (c.LLVMIsNull(c.LLVMGetAggregateElement(value, 1)) != 0) break; // a null function ends the list
        const priority = c.LLVMGetAggregateElement(value, 0);
        if (c.LLVMIsAConstantInt(priority) == null) return error.InvalidModule;
        entries[used] = .{ .priority = @min(c.LLVMConstIntGetZExtValue(priority), 65535), .value = value };
        used += 1;
    }
    std.sort.insertion(Entry, entries[0..used], {}, Entry.before); // stable

    const element = c.LLVMGetElementType(c.LLVMGlobalGetValueType(global));
    const values = try allocator.alloc(c.LLVMValueRef, count);
    defer allocator.free(values);
    for (values[used..], used..) |*value, i| value.* = c.LLVMGetOperand(init, @intCast(i)); // the terminator
    for (entries[0..used], 0..) |entry, i| {
        const priority = c.LLVMGetAggregateElement(entry.value, 0);
        var fields = [_]c.LLVMValueRef{
            c.LLVMConstInt(c.LLVMTypeOf(priority), 65535, 0),
            c.LLVMGetAggregateElement(entry.value, 1),
            c.LLVMGetAggregateElement(entry.value, 2),
        };
        values[used - 1 - i] = c.LLVMConstNamedStruct(element, &fields, fields.len);
    }
    c.LLVMSetInitializer(global, c.LLVMConstArray2(element, values.ptr, count));
}

/// Reads the input of a compile. A large regular file is mapped, so that its pages are not copied and do not count as memory of
/// the process, which is also what LLVM's tools do. The mapping lasts as long as the process.
pub fn mapInput(io: std.Io, allocator: std.mem.Allocator, path: []const u8) ![]const u8 {
    const limit = 256 * 1024 * 1024;
    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);
    const stat = try file.stat(io);
    // A pipe has no size, and for a small file a mapping costs more than the copy. LLVM draws the line here too.
    if (stat.kind != .file or stat.size < 4 * std.heap.pageSize()) {
        var reader = file.reader(io, &.{});
        return reader.interface.allocRemaining(allocator, .limited(limit)) catch |err| switch (err) {
            error.ReadFailed => reader.err orelse error.ReadFailed,
            else => err,
        };
    }
    if (stat.size >= limit) return error.StreamTooLong;
    const map = try std.Io.File.MemoryMap.create(io, file, .{ .len = @intCast(stat.size), .protection = .{ .read = true } });
    return map.memory;
}

/// Compiles textual IR or bitcode for arm64 macOS to a Mach-O object. Owns the returned bytes.
/// No process spawning, fallback, or frontend.
///
/// Safe to call from several threads: every call has its own LLVM context. A condition that LLVM treats as
/// fatal, such as an instruction it cannot select, still ends the process.
pub fn emitObject(allocator: std.mem.Allocator, ir: []const u8, options: Options) Error![]u8 {
    return @constCast(try emit(allocator, ir, options, false)); // a copy that `allocator` made
}

/// `emitObject` for a process that ends as soon as it has written the object: LLVM's memory is never freed, and the
/// result is LLVM's own buffer. Tearing a module down takes 1 to 2% of a compile, and the system does it at once.
pub fn emitObjectForExit(allocator: std.mem.Allocator, ir: []const u8, options: Options) Error![]const u8 {
    return emit(allocator, ir, options, true);
}

fn emit(allocator: std.mem.Allocator, ir: []const u8, options: Options, exiting: bool) Error![]const u8 {
    const mode = options.mode;
    var reporter: Reporter = .{ .diagnostics = options.diagnostics };
    options.enter(.parse);
    const ctx = c.LLVMContextCreate();
    defer if (!exiting) c.LLVMContextDispose(ctx);
    c.LLVMContextSetDiagnosticHandler(ctx, Reporter.handle, &reporter);

    // On one line with the source, so that line numbers in messages stay right. A layout that the module
    // declares itself comes later and wins. Bitcode stores its alignments, so it needs no default, and it needs no
    // terminator either.
    const text: ?[:0]u8 = if (isBitcode(ir)) null else text: {
        const prefix = "target datalayout = \"" ++ native_layout ++ "\" ";
        const text = try allocator.allocSentinel(u8, prefix.len + ir.len, 0);
        @memcpy(text[0..prefix.len], prefix);
        @memcpy(text[prefix.len..], ir);
        break :text text;
    };
    defer if (text) |t| allocator.free(t);
    const source = text orelse ir;
    const input = c.LLVMCreateMemoryBufferWithMemoryRange(source.ptr, source.len, "zllvm-input", @intFromBool(text != null));
    defer c.LLVMDisposeMemoryBuffer(input);

    var module: c.LLVMModuleRef = null;
    var msg: [*c]u8 = null;
    // LLVMParseIRInContext2 does not consume the buffer (unlike the old API).
    if (c.LLVMParseIRInContext2(ctx, input, &module, &msg) != 0) {
        reporter.take(msg);
        return reporter.fail(error.InvalidIr);
    }
    defer if (!exiting) c.LLVMDisposeModule(module);
    try reporter.check(error.InvalidIr);
    options.enter(.verify);
    if (!parserVerified(module, &reporter)) {
        msg = null;
        if (c.LLVMVerifyModule(module, c.LLVMReturnStatusAction, &msg) != 0) {
            reporter.take(msg);
            return reporter.fail(error.InvalidModule);
        }
        c.LLVMDisposeMessage(msg); // set, and empty, for a valid module as well
    }

    options.enter(.target);
    const default_triple = c.LLVMGetDefaultTargetTriple();
    defer c.LLVMDisposeMessage(default_triple);
    const declared = c.LLVMGetTarget(module);
    const triple = if (declared[0] == 0) default_triple else declared;
    if (!isSupportedTriple(std.mem.span(triple))) {
        reporter.add(.@"error", "unsupported target triple; only arm64 macOS is supported");
        return reporter.fail(error.UnsupportedTarget);
    }
    try initializeNative();
    var target: c.LLVMTargetRef = null;
    msg = null;
    if (c.LLVMGetTargetFromTriple(triple, &target, &msg) != 0) {
        reporter.take(msg);
        return reporter.fail(error.UnsupportedTarget);
    }
    const level: c.LLVMCodeGenOptLevel = switch (mode) {
        .debug, .fast_debug => c.LLVMCodeGenLevelNone,
        .release => c.LLVMCodeGenLevelAggressive,
    };
    const machine = c.LLVMCreateTargetMachine(target, triple, "generic", "", level, c.LLVMRelocDefault, c.LLVMCodeModelDefault) orelse
        return error.TargetMachineFailed;
    defer if (!exiting) c.LLVMDisposeTargetMachine(machine);

    const layout = c.LLVMCreateTargetDataLayout(machine);
    defer c.LLVMDisposeTargetData(layout);
    const layout_str = c.LLVMCopyStringRepOfTargetData(layout);
    defer c.LLVMDisposeMessage(layout_str);
    const module_layout = std.mem.span(c.LLVMGetDataLayoutStr(module));
    if (module_layout.len != 0 and !std.mem.eql(u8, module_layout, std.mem.span(layout_str))) {
        reporter.add(.@"error", "the module's data layout is not that of arm64 macOS");
        return reporter.fail(error.IncompatibleDataLayout);
    }
    if (declared[0] == 0) c.LLVMSetTarget(module, triple);
    c.LLVMSetModuleDataLayout(module, layout);

    options.enter(.optimize);
    if (mode == .release) try runPasses(module, machine, "default<O3>", &reporter);
    try orderConstructors(allocator, module, machine, &reporter);
    if (mode == .fast_debug) {
        addressing.expand(module, layout);
        // Without GlobalISel, the choice at this level is FastISel.
        c.LLVMSetTargetMachineGlobalISel(machine, 0);
    }

    options.enter(.emit);
    var output: c.LLVMMemoryBufferRef = null;
    msg = null;
    const emit_failed = c.LLVMTargetMachineEmitToMemoryBuffer(machine, module, c.LLVMObjectFile, &msg, &output) != 0;
    // LLVM returns a buffer in the failure case too.
    defer if (output != null and !exiting) c.LLVMDisposeMemoryBuffer(output);
    if (emit_failed) {
        reporter.take(msg);
        return reporter.fail(error.ObjectEmissionFailed);
    }
    try reporter.check(error.ObjectEmissionFailed);
    options.enter(.cleanup);
    const object = c.LLVMGetBufferStart(output)[0..c.LLVMGetBufferSize(output)];
    return if (exiting) object else allocator.dupe(u8, object);
}

const sample = "define i32 @main() { ret i32 42 }";

test "linked LLVM version matches the pinned toolchain" {
    var major: c_uint = 0;
    var minor: c_uint = 0;
    var patch: c_uint = 0;
    c.LLVMGetVersion(&major, &minor, &patch);
    try std.testing.expectEqual(@as(c_uint, 23), major);
    try std.testing.expectEqual(@as(c_uint, 1), minor);
    try std.testing.expectEqual(@as(c_uint, 8), patch);
}

test "invalid IR fails before target setup" {
    const before = native_state.load(.acquire);
    try std.testing.expectError(error.InvalidIr, emitObject(std.testing.allocator, "not IR", .{ .mode = .debug }));
    try std.testing.expectEqual(before, native_state.load(.acquire));
}

test "debug and release produce Mach-O arm64 objects" {
    for (std.enums.values(Mode)) |mode| {
        const obj = try emitObject(std.testing.allocator, sample, .{ .mode = mode });
        defer std.testing.allocator.free(obj);
        try std.testing.expect(obj.len >= 32);
        try std.testing.expectEqualSlices(u8, &.{ 0xcf, 0xfa, 0xed, 0xfe, 0x0c, 0, 0, 1 }, obj[0..8]);
    }
}

test "a mapped input without a terminator, and an object that is never freed" {
    const allocator = std.testing.allocator;
    const io = std.testing.io;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    // Whole pages, so that nothing readable has to follow the text, and enough of them to be mapped.
    const page = try allocator.alloc(u8, 4 * std.heap.pageSize());
    defer allocator.free(page);
    @memset(page, '\n');
    @memcpy(page[0..sample.len], sample);

    const ctx = c.LLVMContextCreate();
    defer c.LLVMContextDispose(ctx);
    const buffer = c.LLVMCreateMemoryBufferWithMemoryRangeCopy(sample.ptr, sample.len, "sample");
    defer c.LLVMDisposeMemoryBuffer(buffer);
    var module: c.LLVMModuleRef = null;
    try std.testing.expectEqual(0, c.LLVMParseIRInContext2(ctx, buffer, &module, null));
    defer c.LLVMDisposeModule(module);
    const writer = struct { // only this test writes bitcode
        extern fn LLVMWriteBitcodeToMemoryBuffer(c.LLVMModuleRef) c.LLVMMemoryBufferRef;
    };
    const bitcode = writer.LLVMWriteBitcodeToMemoryBuffer(module);
    defer c.LLVMDisposeMemoryBuffer(bitcode);

    // The arena is for the inputs that are read.
    var arena: std.heap.ArenaAllocator = .init(allocator);
    defer arena.deinit();
    for ([_][]const u8{ page, sample, c.LLVMGetBufferStart(bitcode)[0..c.LLVMGetBufferSize(bitcode)] }) |content| {
        try tmp.dir.writeFile(io, .{ .sub_path = "input", .data = content });
        const path = try std.fmt.allocPrint(allocator, ".zig-cache/tmp/{s}/input", .{tmp.sub_path});
        defer allocator.free(path);
        const mapped = try mapInput(io, arena.allocator(), path);
        try std.testing.expectEqualSlices(u8, content, mapped);
        for (std.enums.values(Mode)) |mode| {
            const expected = try emitObject(allocator, content, .{ .mode = mode });
            defer allocator.free(expected);
            try std.testing.expectEqualSlices(u8, expected, try emitObjectForExit(allocator, mapped, .{ .mode = mode }));
        }
    }
    try tmp.dir.writeFile(io, .{ .sub_path = "input", .data = "" });
    const path = try std.fmt.allocPrint(allocator, ".zig-cache/tmp/{s}/input", .{tmp.sub_path});
    defer allocator.free(path);
    try std.testing.expectEqual(0, (try mapInput(io, arena.allocator(), path)).len);
}

test "non-native target is not silently replaced" {
    try std.testing.expectError(error.UnsupportedTarget, emitObject(std.testing.allocator, "target triple = \"x86_64-unknown-linux-gnu\"\n" ++ sample, .{ .mode = .debug }));
}

test "nonmatching layout is rejected" {
    try std.testing.expectError(error.IncompatibleDataLayout, emitObject(std.testing.allocator, "target datalayout = \"e-p:32:32\"\n" ++ sample, .{ .mode = .release }));
}

test "same input and mode produce identical object bytes" {
    const a = try emitObject(std.testing.allocator, sample, .{ .mode = .release });
    defer std.testing.allocator.free(a);
    const b = try emitObject(std.testing.allocator, sample, .{ .mode = .release });
    defer std.testing.allocator.free(b);
    try std.testing.expectEqualSlices(u8, a, b);
}

/// Links the object of `ir` and checks the exit code of the program.
fn expectExit(ir: []const u8, mode: Mode, expected: u8) !void {
    const allocator = std.testing.allocator;
    const io = std.testing.io;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const obj = try emitObject(allocator, ir, .{ .mode = mode });
    defer allocator.free(obj);
    try tmp.dir.writeFile(io, .{ .sub_path = "fixture.o", .data = obj });
    const link = try std.process.run(allocator, io, .{
        .argv = &.{ "/usr/bin/xcrun", "clang", "fixture.o", "-o", "fixture" },
        .cwd = .{ .dir = tmp.dir },
    });
    defer allocator.free(link.stdout);
    defer allocator.free(link.stderr);
    if (link.term != .exited or link.term.exited != 0) {
        std.debug.print("link failed: {s}\n", .{link.stderr});
        return error.LinkFailed;
    }
    const run = try std.process.run(allocator, io, .{ .argv = &.{"./fixture"}, .cwd = .{ .dir = tmp.dir } });
    defer allocator.free(run.stdout);
    defer allocator.free(run.stderr);
    try std.testing.expectEqual(std.process.Child.Term{ .exited = expected }, run.term);
}

test "both objects link and run on the native platform" {
    for (std.enums.values(Mode)) |mode| try expectExit(sample, mode, 42);
}

test "an error diagnostic of the code generator fails the compile" {
    const ir =
        \\define void @f(i32 %x) {
        \\  call void asm sideeffect "nop", "{nosuchreg}"(i32 %x)
        \\  ret void
        \\}
    ;
    for (std.enums.values(Mode)) |mode| {
        var diagnostics: Diagnostics = .init(std.testing.allocator);
        defer diagnostics.deinit();
        try std.testing.expectError(error.ObjectEmissionFailed, emitObject(std.testing.allocator, ir, .{ .mode = mode, .diagnostics = &diagnostics }));
        try std.testing.expectEqual(1, diagnostics.list.items.len);
        try std.testing.expectEqual(Severity.@"error", diagnostics.list.items[0].severity);
        try std.testing.expect(std.mem.indexOf(u8, diagnostics.list.items[0].message, "nosuchreg") != null);
    }
}

test "inline assembly is assembled, and its errors are reported" {
    const good = "module asm \"_g: ret\"\ndefine void @f() {\n call void asm sideeffect \"nop\", \"\"()\n ret void\n}";
    const obj = try emitObject(std.testing.allocator, good, .{ .mode = .debug });
    std.testing.allocator.free(obj);
    const bad = "define void @f() {\n call void asm sideeffect \"bogus x0\", \"\"()\n ret void\n}";
    var diagnostics: Diagnostics = .init(std.testing.allocator);
    defer diagnostics.deinit();
    try std.testing.expectError(error.ObjectEmissionFailed, emitObject(std.testing.allocator, bad, .{ .mode = .debug, .diagnostics = &diagnostics }));
    try std.testing.expect(diagnostics.list.items.len > 0);
}

test "messages name the line of the input" {
    var diagnostics: Diagnostics = .init(std.testing.allocator);
    defer diagnostics.deinit();
    try std.testing.expectError(error.InvalidIr, emitObject(std.testing.allocator, "\ndefine i32 @f() {\n ret i32 %x\n}", .{ .mode = .debug, .diagnostics = &diagnostics }));
    try std.testing.expect(std.mem.indexOf(u8, diagnostics.list.items[0].message, ":3:") != null);
    try std.testing.expect(std.mem.indexOf(u8, diagnostics.list.items[0].message, "%x") != null);
}

test "a parsed module that breaks the IR rules is rejected" {
    const ir = "define i32 @f(i1 %c) {\n br i1 %c, label %a, label %b\na:\n %x = add i32 1, 2\n br label %b\nb:\n ret i32 %x\n}";
    var diagnostics: Diagnostics = .init(std.testing.allocator);
    defer diagnostics.deinit();
    try std.testing.expectError(error.InvalidModule, emitObject(std.testing.allocator, ir, .{ .mode = .debug, .diagnostics = &diagnostics }));
    try std.testing.expect(std.mem.indexOf(u8, diagnostics.list.items[0].message, "dominate") != null);
}

const invalid_function = "define i32 @f(i1 %c) {\n br i1 %c, label %a, label %b\na:\n %x = add i32 1, 2\n br label %b\nb:\n ret i32 %x\n}\n";

/// Returns a copy of the old descriptor. Closing it instead would make LLVM abort at exit, over the failed write.
fn silenceStderr() c_int {
    const copy = std.c.dup(2);
    const null_device = std.c.open("/dev/null", .{ .ACCMODE = .WRONLY });
    _ = std.c.dup2(null_device, 2);
    _ = std.c.close(null_device);
    return copy;
}

test "an invalid module with debug info never becomes an object" {
    // `parserVerified` relies on the parser for these, and LLVM ends the process there. If a new LLVM stops
    // verifying in the parser, the child returns and this fails.
    const ir = invalid_function ++ "!llvm.module.flags = !{!0}\n!0 = !{i32 2, !\"Debug Info Version\", i32 3}";
    const child = std.c.fork();
    try std.testing.expect(child >= 0);
    if (child == 0) {
        _ = silenceStderr(); // LLVM's message
        const obj = emitObject(std.heap.c_allocator, ir, .{ .mode = .debug }) catch std.c._exit(100);
        std.heap.c_allocator.free(obj);
        std.c._exit(0);
    }
    var status: c_int = 0;
    try std.testing.expectEqual(child, std.c.waitpid(child, &status, 0));
    try std.testing.expect(status != 0);
}

test "a module that the parser did not verify is verified" {
    for ([_][]const u8{
        // No debug info; an old version; flags that are malformed, with the current version after them.
        "",
        "!llvm.module.flags = !{!0}\n!0 = !{i32 2, !\"Debug Info Version\", i32 2}",
        "!llvm.module.flags = !{!0, !1}\n!0 = !{i32 2, !\"Debug Info Version\", !\"x\"}\n!1 = !{i32 2, !\"Debug Info Version\", i32 3}",
        "!llvm.module.flags = !{!0, !1}\n!0 = !{i32 2, !\"Debug Info Version\", null}\n!1 = !{i32 2, !\"Debug Info Version\", i32 3}",
    }) |flags| {
        const ir = try std.mem.concat(std.testing.allocator, u8, &.{ invalid_function, flags });
        defer std.testing.allocator.free(ir);
        try std.testing.expectError(error.InvalidModule, emitObject(std.testing.allocator, ir, .{ .mode = .debug }));
    }
}

test "invalid debug info is removed with a warning" {
    // The compile unit is not listed in !llvm.dbg.cu.
    const ir =
        \\define void @f() !dbg !2 {
        \\  ret void
        \\}
        \\!llvm.module.flags = !{!0}
        \\!0 = !{i32 2, !"Debug Info Version", i32 3}
        \\!1 = !DIFile(filename: "f.c", directory: "/")
        \\!2 = distinct !DISubprogram(name: "f", file: !1, type: !4, unit: !3, spFlags: DISPFlagDefinition)
        \\!3 = distinct !DICompileUnit(language: DW_LANG_C99, file: !1)
        \\!4 = !DISubroutineType(types: !{null})
    ;
    var diagnostics: Diagnostics = .init(std.testing.allocator);
    defer diagnostics.deinit();
    const stderr = silenceStderr(); // the parser prints the details there
    const result = emitObject(std.testing.allocator, ir, .{ .mode = .debug, .diagnostics = &diagnostics });
    _ = std.c.dup2(stderr, 2);
    _ = std.c.close(stderr);
    const obj = try result;
    defer std.testing.allocator.free(obj);
    try std.testing.expectEqual(1, diagnostics.list.items.len);
    try std.testing.expectEqual(Severity.warning, diagnostics.list.items[0].severity);
    try std.testing.expect(std.mem.indexOf(u8, obj, "__debug_info") == null);
}

test "supported triples" {
    for ([_][]const u8{ "arm64-apple-macosx27.0.0", "arm64-apple-darwin27.0.0", "aarch64-apple-macos", "arm64-apple-macosx", "aarch64-apple-macosx27.0.1-unknown" }) |t|
        try std.testing.expect(isSupportedTriple(t));
    for ([_][]const u8{ "", "arm64", "arm64e-apple-macosx", "arm64-apple-ios18.0", "arm64-apple-macosx14.0-macabi", "aarch64-linux-gnu", "x86_64-apple-macosx14.0", "arm64-apple-darwinish", "arm64-apple-macosx-", "arm64-apple-macosx-simulator", "arm64-apple-macosx-unknown-macho" }) |t|
        try std.testing.expect(!isSupportedTriple(t));
}

test "the declared triple sets the minimum OS version" {
    const obj = try emitObject(std.testing.allocator, "target triple = \"arm64-apple-macosx13.2.0\"\n" ++ sample, .{ .mode = .debug });
    defer std.testing.allocator.free(obj);
    // LC_BUILD_VERSION, cmdsize 24, PLATFORM_MACOS, minos 13.2.0
    const command = std.mem.asBytes(&[_]u32{ 0x32, 24, 1, (13 << 16) | (2 << 8) });
    try std.testing.expect(std.mem.indexOf(u8, obj, command) != null);
}

test "omitting the layout does not change the code" {
    // Without a layout the parser would give these accesses 4-byte alignment.
    const body = "define double @f(ptr %p) {\n %a = alloca i128\n store i128 1, ptr %a\n %v = load double, ptr %p\n ret double %v\n}";
    for (std.enums.values(Mode)) |mode| {
        const with = try emitObject(std.testing.allocator, "target datalayout = \"" ++ native_layout ++ "\"\n" ++ body, .{ .mode = mode });
        defer std.testing.allocator.free(with);
        const without = try emitObject(std.testing.allocator, body, .{ .mode = mode });
        defer std.testing.allocator.free(without);
        try std.testing.expectEqualSlices(u8, with, without);
    }
}

test "concurrent compiles give the bytes of a single one" {
    const expected = try emitObject(std.testing.allocator, sample, .{ .mode = .release });
    defer std.testing.allocator.free(expected);
    const Worker = struct {
        fn run(want: []const u8, ok: *std.atomic.Value(u32)) void {
            for (0..4) |_| {
                const got = emitObject(std.heap.c_allocator, sample, .{ .mode = .release }) catch return;
                defer std.heap.c_allocator.free(got);
                if (!std.mem.eql(u8, want, got)) return;
            }
            _ = ok.fetchAdd(1, .monotonic);
        }
    };
    var ok: std.atomic.Value(u32) = .init(0);
    var threads: [4]std.Thread = undefined;
    for (&threads) |*t| t.* = try std.Thread.spawn(.{}, Worker.run, .{ expected, &ok });
    for (threads) |t| t.join();
    try std.testing.expectEqual(4, ok.load(.monotonic));
}

test "fast_debug computes the addresses that debug does" {
    // Every shape of a variable index: element sizes of 1, 4, 12, 28, 88 and 768 bytes, two and three indices in one
    // address, fields before and after an index, a narrow negative index, and a base that is itself an element.
    const program =
        \\%S = type { i8, [5 x i32], { i16, i32 } }
        \\@table = internal global [9 x [96 x i64]] zeroinitializer
        \\define internal i64 @offset(ptr %base, ptr %p) noinline {
        \\  %b = ptrtoint ptr %base to i64
        \\  %a = ptrtoint ptr %p to i64
        \\  %d = sub i64 %a, %b
        \\  ret i64 %d
        \\}
        \\define internal i64 @check(i64 %i, i8 %n, i32 %w) noinline {
        \\  %local = alloca [9 x %S], align 8
        \\  %p1 = getelementptr i8, ptr %local, i64 %i
        \\  %p2 = getelementptr [3 x i32], ptr %local, i64 %i, i64 2
        \\  %p3 = getelementptr inbounds [9 x %S], ptr %local, i64 0, i64 %i, i32 1, i32 %w
        \\  %p4 = getelementptr %S, ptr %p3, i8 %n, i32 2, i32 1
        \\  %p5 = getelementptr [9 x [96 x i64]], ptr @table, i64 0, i64 %i, i32 %w
        \\  %p6 = getelementptr [11 x i64], ptr %p5, i8 %n, i64 %i
        \\  %p7 = getelementptr [2 x [3 x [7 x i32]]], ptr @table, i64 %i, i32 %w, i64 %i, i8 %n
        \\  %o1 = call i64 @offset(ptr %local, ptr %p1)
        \\  %o2 = call i64 @offset(ptr %local, ptr %p2)
        \\  %o3 = call i64 @offset(ptr %local, ptr %p3)
        \\  %o4 = call i64 @offset(ptr %local, ptr %p4)
        \\  %o5 = call i64 @offset(ptr @table, ptr %p5)
        \\  %o6 = call i64 @offset(ptr @table, ptr %p6)
        \\  %o7 = call i64 @offset(ptr @table, ptr %p7)
        \\  %e1 = icmp eq i64 %o1, 5
        \\  %e2 = icmp eq i64 %o2, 68
        \\  %e3 = icmp eq i64 %o3, 176
        \\  %e4 = icmp eq i64 %o4, 140
        \\  %e5 = icmp eq i64 %o5, 3864
        \\  %e6 = icmp eq i64 %o6, 3728
        \\  %e7 = icmp eq i64 %o7, 1224
        \\  %a2 = and i1 %e1, %e2
        \\  %a3 = and i1 %a2, %e3
        \\  %a4 = and i1 %a3, %e4
        \\  %a5 = and i1 %a4, %e5
        \\  %a6 = and i1 %a5, %e6
        \\  %a7 = and i1 %a6, %e7
        \\  store i64 41, ptr %p5
        \\  %v = load i64, ptr %p5
        \\  %r = zext i1 %a7 to i64
        \\  %s = add i64 %v, %r
        \\  ret i64 %s
        \\}
        \\define i32 @main() {
        \\  %r = call i64 @check(i64 5, i8 -2, i32 3)
        \\  %t = trunc i64 %r to i32
        \\  ret i32 %t
        \\}
    ;
    for ([_]Mode{ .debug, .fast_debug }) |mode| try expectExit(program, mode, 42);
}

test "fast_debug keeps both parts of an address in a stack variable" {
    // `llc -O0 -fast-isel` drops %x here and returns 10.
    const program =
        \\define internal i32 @at(i64 %x) noinline {
        \\  %local = alloca [4 x i32]
        \\  store [4 x i32] [i32 10, i32 11, i32 12, i32 13], ptr %local
        \\  %base = ptrtoint ptr %local to i64
        \\  %sum = add i64 %x, %base
        \\  %p = inttoptr i64 %sum to ptr
        \\  %v = load i32, ptr %p
        \\  ret i32 %v
        \\}
        \\define i32 @main() {
        \\  %r = call i32 @at(i64 8)
        \\  ret i32 %r
        \\}
    ;
    for ([_]Mode{ .debug, .fast_debug }) |mode| try expectExit(program, mode, 12);
}

test "fast_debug folds an index into the access" {
    const ir =
        \\define i32 @f(ptr %p, i64 %i) {
        \\  %a = getelementptr i32, ptr %p, i64 %i
        \\  %v = load i32, ptr %a
        \\  ret i32 %v
        \\}
    ;
    const obj = try emitObject(std.testing.allocator, ir, .{ .mode = .fast_debug });
    defer std.testing.allocator.free(obj);
    const code = std.mem.asBytes(&[_]u32{ 0xb8617800, 0xd65f03c0 }); // ldr w0, [x0, x1, lsl #2]; ret
    try std.testing.expect(std.mem.indexOf(u8, obj, code) != null);
}

/// Each step of the program appends its digit to @s; the exit code shows the order.
fn constructorProgram(comptime lists: []const u8) []const u8 {
    comptime var functions: []const u8 = "";
    inline for (1..4) |digit| functions = functions ++ std.fmt.comptimePrint(
        \\
        \\define internal void @f{0d}() {{
        \\  %v = load i32, ptr @s
        \\  %m = mul i32 %v, 5
        \\  %n = add i32 %m, {0d}
        \\  store i32 %n, ptr @s
        \\  ret void
        \\}}
    , .{digit});
    return "@s = global i32 0\n" ++ lists ++ functions;
}

test "constructors run in priority order, then in the order of the module" {
    const program = comptime constructorProgram(
        \\@llvm.global_ctors = appending global [4 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @f2, ptr null }, { i32, ptr, ptr } { i32 65535, ptr @f3, ptr null }, { i32, ptr, ptr } { i32 101, ptr @f1, ptr null }, { i32, ptr, ptr } { i32 65535, ptr null, ptr null }]
    ) ++ "\ndefine i32 @main() {\n %v = load volatile i32, ptr @s\n ret i32 %v\n}";
    for (std.enums.values(Mode)) |mode| try expectExit(program, mode, 1 * 25 + 2 * 5 + 3);
}

test "destructors run after main, in reverse priority order" {
    // f3 has the default priority, so it runs first; @last has priority 1 and ends the process with the result.
    const program = comptime constructorProgram(
        \\@llvm.global_dtors = appending global [3 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 1, ptr @last, ptr null }, { i32, ptr, ptr } { i32 65535, ptr @f3, ptr null }, { i32, ptr, ptr } { i32 200, ptr @f1, ptr null }]
        \\@llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @f2, ptr null }]
        \\declare void @_exit(i32)
        \\define internal void @last() {
        \\  %v = load i32, ptr @s
        \\  call void @_exit(i32 %v)
        \\  ret void
        \\}
    ) ++ "\ndefine i32 @main() {\n ret i32 0\n}";
    for (std.enums.values(Mode)) |mode| try expectExit(program, mode, 2 * 25 + 3 * 5 + 1);
}
