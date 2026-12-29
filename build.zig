const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    if (target.result.cpu.arch != .aarch64 or target.result.os.tag != .macos)
        @panic("Initial ZLLVM slice supports Apple Silicon macOS only");
    const optimize = b.standardOptimizeOption(.{});
    const config = b.option([]const u8, "llvm-config", "Path to the pinned LLVM 23.1.8 llvm-config") orelse "llvm-config";
    const version = std.mem.trim(u8, b.run(&.{ config, "--version" }), " \r\n\t");
    if (!std.mem.eql(u8, version, "23.1.8")) @panic("Expected pinned LLVM 23.1.8");
    const include = std.mem.trim(u8, b.run(&.{ config, "--includedir" }), " \r\n\t");
    const libs = b.run(&.{ config, "--link-static", "--libfiles", "core", "irreader", "nativecodegen", "passes" });
    const libdir = std.mem.trim(u8, b.run(&.{ config, "--libdir" }), " \r\n\t");
    const translated = b.addTranslateC(.{
        .root_source_file = b.path("src/llvm_api.h"),
        .target = target,
        .optimize = optimize,
    });
    translated.addIncludePath(.{ .cwd_relative = include });
    translated.addIncludePath(.{ .cwd_relative = b.pathJoin(&.{ libdir, "..", "include" }) });
    const mod = b.addModule("zllvm", .{
        .root_source_file = b.path("src/backend.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .link_libcpp = true,
    });
    mod.addImport("llvm_c", translated.createModule());
    // CMake build trees keep generated Target/Config headers beside lib/.
    mod.addIncludePath(.{ .cwd_relative = b.pathJoin(&.{ libdir, "..", "include" }) });
    var it = std.mem.tokenizeAny(u8, libs, " \r\n\t");
    while (it.next()) |lib| mod.addObjectFile(.{ .cwd_relative = lib });
    mod.linkSystemLibrary("m", .{});
    const exe = b.addExecutable(.{
        .name = "zllvm",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "zllvm", .module = mod }},
        }),
    });
    b.installArtifact(exe);
    const tests = b.addTest(.{ .root_module = mod });
    const run = b.addRunArtifact(tests);
    b.step("test", "Run Zig backend tests").dependOn(&run.step);
}
