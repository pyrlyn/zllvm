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
    const libs = b.run(&.{ config, "--link-static", "--libfiles", "core", "irreader", "aarch64", "passes" });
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
    const bindir = std.mem.trim(u8, b.run(&.{ config, "--bindir" }), " \r\n\t");
    // In a build tree the include directory is <source>/llvm/include. Only the reference tools use the source.
    const srcdir = b.pathJoin(&.{ include, "../.." });
    for ([_][3][]const u8{
        .{ "differential", "tools/differential.zig", "Compare objects and programs with the pinned opt and llc" },
        .{ "bench", "tools/bench.zig", "Measure ZLLVM against LLVM or an earlier build" },
    }) |entry| {
        const tool = b.addExecutable(.{
            .name = b.fmt("zllvm-{s}", .{entry[0]}),
            .root_module = b.createModule(.{
                .root_source_file = b.path(entry[1]),
                .target = target,
                .optimize = optimize,
                .link_libc = true,
                .imports = &.{.{ .name = "zllvm", .module = mod }},
            }),
        });
        const run_tool = b.addRunArtifact(tool);
        run_tool.addArgs(&.{ "--llvm-bin", bindir, "--llvm-src", srcdir, "--zllvm" });
        run_tool.addArtifactArg(exe);
        run_tool.addPassthruArgs();
        run_tool.setCwd(b.path("."));
        run_tool.has_side_effects = true;
        b.step(entry[0], entry[2]).dependOn(&run_tool.step);
    }
    const tests = b.addTest(.{ .root_module = mod });
    const test_step = b.step("test", "Run the Zig tests");
    test_step.dependOn(&b.addRunArtifact(tests).step);
    for ([_][]const u8{ "tools/measure.zig", "tools/bench.zig" }) |file| {
        const tool_tests = b.addTest(.{ .root_module = b.createModule(.{
            .root_source_file = b.path(file),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
            .imports = &.{.{ .name = "zllvm", .module = mod }},
        }) });
        test_step.dependOn(&b.addRunArtifact(tool_tests).step);
    }
}
