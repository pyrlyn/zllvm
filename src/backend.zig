const std = @import("std");
const c = @import("llvm_c");

pub const Mode = enum { debug, release };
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

// 0: not initialized, 1: initializing, 2: initialized, 3: failed.
// Only object generation registers the native target; malformed IR does not.
var native_state = std.atomic.Value(u8).init(0);
fn initializeNative() CompileError!void {
    if (native_state.cmpxchgStrong(0, 1, .acq_rel, .acquire) == null) {
        const ok = c.LLVMInitializeNativeTarget() == 0 and c.LLVMInitializeNativeAsmPrinter() == 0;
        native_state.store(if (ok) 2 else 3, .release);
    }
    while (native_state.load(.acquire) == 1) std.atomic.spinLoopHint();
    if (native_state.load(.acquire) != 2) return error.TargetInitializationFailed;
}

/// Owns the returned bytes. No process spawning, fallback, or frontend.
pub fn emitObject(allocator: std.mem.Allocator, ir: []const u8, mode: Mode) (CompileError || std.mem.Allocator.Error)![]u8 {
    const ctx = c.LLVMContextCreate();
    defer c.LLVMContextDispose(ctx);
    const input = c.LLVMCreateMemoryBufferWithMemoryRangeCopy(ir.ptr, ir.len, "zllvm-input");
    defer c.LLVMDisposeMemoryBuffer(input);
    var module: c.LLVMModuleRef = null;
    var msg: [*c]u8 = null;
    // LLVMParseIRInContext2 does not consume the buffer (unlike the old API).
    if (c.LLVMParseIRInContext2(ctx, input, &module, &msg) != 0) {
        if (msg != null) c.LLVMDisposeMessage(msg);
        return error.InvalidIr;
    }
    defer c.LLVMDisposeModule(module);
    msg = null;
    const invalid = c.LLVMVerifyModule(module, c.LLVMReturnStatusAction, &msg) != 0;
    if (msg != null) c.LLVMDisposeMessage(msg);
    if (invalid) return error.InvalidModule;

    const triple = c.LLVMGetDefaultTargetTriple();
    defer c.LLVMDisposeMessage(triple);
    const declared = std.mem.span(c.LLVMGetTarget(module));
    if (declared.len != 0 and !std.mem.eql(u8, declared, std.mem.span(triple)))
        return error.UnsupportedTarget;
    try initializeNative();
    var target: c.LLVMTargetRef = null;
    msg = null;
    if (c.LLVMGetTargetFromTriple(triple, &target, &msg) != 0) {
        if (msg != null) c.LLVMDisposeMessage(msg);
        return error.UnsupportedTarget;
    }
    const level: c.LLVMCodeGenOptLevel = switch (mode) {
        .debug => c.LLVMCodeGenLevelNone,
        .release => c.LLVMCodeGenLevelAggressive,
    };
    const machine = c.LLVMCreateTargetMachine(target, triple, "generic", "", level, c.LLVMRelocDefault, c.LLVMCodeModelDefault) orelse
        return error.TargetMachineFailed;
    defer c.LLVMDisposeTargetMachine(machine);

    const layout = c.LLVMCreateTargetDataLayout(machine);
    defer c.LLVMDisposeTargetData(layout);
    const layout_str = c.LLVMCopyStringRepOfTargetData(layout);
    defer c.LLVMDisposeMessage(layout_str);
    const declared_layout = std.mem.span(c.LLVMGetDataLayoutStr(module));
    if (declared_layout.len != 0 and !std.mem.eql(u8, declared_layout, std.mem.span(layout_str)))
        return error.IncompatibleDataLayout;
    c.LLVMSetTarget(module, triple);
    c.LLVMSetModuleDataLayout(module, layout);

    if (mode == .release) {
        const options = c.LLVMCreatePassBuilderOptions();
        defer c.LLVMDisposePassBuilderOptions(options);
        if (c.LLVMRunPasses(module, "default<O3>", machine, options)) |err| {
            c.LLVMConsumeError(err);
            return error.OptimizationFailed;
        }
    }
    var output: c.LLVMMemoryBufferRef = null;
    msg = null;
    if (c.LLVMTargetMachineEmitToMemoryBuffer(machine, module, c.LLVMObjectFile, &msg, &output) != 0) {
        if (msg != null) c.LLVMDisposeMessage(msg);
        return error.ObjectEmissionFailed;
    }
    defer c.LLVMDisposeMemoryBuffer(output);
    return allocator.dupe(u8, c.LLVMGetBufferStart(output)[0..c.LLVMGetBufferSize(output)]);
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
    try std.testing.expectError(error.InvalidIr, emitObject(std.testing.allocator, "not IR", .debug));
    try std.testing.expectEqual(before, native_state.load(.acquire));
}

test "debug and release produce Mach-O arm64 objects" {
    for ([_]Mode{ .debug, .release }) |mode| {
        const obj = try emitObject(std.testing.allocator, sample, mode);
        defer std.testing.allocator.free(obj);
        try std.testing.expect(obj.len >= 32);
        try std.testing.expectEqualSlices(u8, &.{ 0xcf, 0xfa, 0xed, 0xfe, 0x0c, 0, 0, 1 }, obj[0..8]);
    }
}

test "non-native target is not silently replaced" {
    try std.testing.expectError(error.UnsupportedTarget, emitObject(std.testing.allocator, "target triple = \"x86_64-unknown-linux-gnu\"\n" ++ sample, .debug));
}

test "nonmatching layout is rejected" {
    try std.testing.expectError(error.IncompatibleDataLayout, emitObject(std.testing.allocator, "target datalayout = \"e-p:32:32\"\n" ++ sample, .release));
}

test "same input and mode produce identical object bytes" {
    const a = try emitObject(std.testing.allocator, sample, .release);
    defer std.testing.allocator.free(a);
    const b = try emitObject(std.testing.allocator, sample, .release);
    defer std.testing.allocator.free(b);
    try std.testing.expectEqualSlices(u8, a, b);
}

test "both objects link and run on the native platform" {
    const allocator = std.testing.allocator;
    const io = std.testing.io;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    for ([_]Mode{ .debug, .release }) |mode| {
        const obj = try emitObject(allocator, sample, mode);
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
        const run = try std.process.run(allocator, io, .{
            .argv = &.{"./fixture"},
            .cwd = .{ .dir = tmp.dir },
        });
        defer allocator.free(run.stdout);
        defer allocator.free(run.stderr);
        try std.testing.expect(run.term == .exited and run.term.exited == 42);
    }
}
