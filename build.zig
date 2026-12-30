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
    const libdir = std.mem.trim(u8, b.run(&.{ config, "--libdir" }), " \r\n\t");
    const libs = libraries(b, config);
    // The executables may link another build of the same LLVM (toolchain/build-pgo.sh). The reference tools and
    // the unit tests stay with the one above.
    const fast_config = b.option([]const u8, "llvm-exe-config", "llvm-config of the build that the executables link (default: llvm-config)") orelse config;
    if (!std.mem.eql(u8, std.mem.trim(u8, b.run(&.{ fast_config, "--version" }), " \r\n\t"), version)) @panic("llvm-exe-config is another version");
    const exe_libs = libraries(b, fast_config);
    const record = b.option(bool, "profile-generate", "The libraries of llvm-exe-config record a profile") orelse false;

    const translated = b.addTranslateC(.{
        .root_source_file = b.path("src/llvm_api.h"),
        .target = target,
        .optimize = optimize,
    });
    translated.addIncludePath(.{ .cwd_relative = include });
    // CMake build trees keep generated Target/Config headers beside lib/.
    translated.addIncludePath(.{ .cwd_relative = b.pathJoin(&.{ libdir, "..", "include" }) });
    const backend: std.Build.Module.CreateOptions = .{
        .root_source_file = b.path("src/backend.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .imports = &.{.{ .name = "llvm_c", .module = translated.createModule() }},
    };
    // For packages that use the library, and for the tests: linked by Zig, so with LLVM's archives.
    const mod = b.addModule("zllvm", backend);
    mod.link_libcpp = true;
    for (libs) |lib| mod.addObjectFile(lib);
    // For our executables: `link` adds the archives.
    const api = b.createModule(backend);

    const exe = link(b, "zllvm", "src/main.zig", api, exe_libs, record);
    b.getInstallStep().dependOn(&b.addInstallBinFile(exe, "zllvm").step);
    const bindir = std.mem.trim(u8, b.run(&.{ config, "--bindir" }), " \r\n\t");
    // In a build tree the include directory is <source>/llvm/include. Only the reference tools use the source.
    const srcdir = b.pathJoin(&.{ include, "../.." });
    const stages = link(b, "zllvm-stages", "tools/stages.zig", api, exe_libs, record);
    for ([_][3][]const u8{
        .{ "differential", "tools/differential.zig", "Compare objects and programs with the pinned opt and llc" },
        .{ "bench", "tools/bench.zig", "Measure ZLLVM against LLVM or an earlier build" },
    }) |entry| {
        const tool = b.addExecutable(.{ .name = entry[0], .root_module = b.createModule(.{
            .root_source_file = b.path(entry[1]),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
            .imports = &.{.{ .name = "zllvm", .module = api }},
        }) });
        const run_tool = b.addRunArtifact(tool);
        run_tool.addArgs(&.{ "--llvm-bin", bindir, "--llvm-src", srcdir, "--zig", b.graph.zig_exe, "--zllvm" });
        run_tool.addFileArg(exe);
        if (std.mem.eql(u8, entry[0], "bench")) {
            run_tool.addArg("--stages");
            run_tool.addFileArg(stages);
        }
        run_tool.addPassthruArgs();
        run_tool.setCwd(b.path("."));
        run_tool.has_side_effects = true;
        b.step(entry[0], entry[2]).dependOn(&run_tool.step);
    }
    const test_step = b.step("test", "Run the Zig tests");
    test_step.dependOn(&b.addRunArtifact(b.addTest(.{ .root_module = mod })).step);
    for ([_][]const u8{ "src/operator_new.zig", "tools/measure.zig", "tools/bench.zig" }) |file| {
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

/// The archives of the LLVM components that ZLLVM uses.
fn libraries(b: *std.Build, config: []const u8) []const std.Build.LazyPath {
    var libs: std.ArrayList(std.Build.LazyPath) = .empty;
    var it = std.mem.tokenizeAny(u8, b.run(&.{ config, "--link-static", "--libfiles", "core", "irreader", "aarch64", "passes" }), " \r\n\t");
    while (it.next()) |lib| libs.append(b.allocator, .{ .cwd_relative = lib }) catch @panic("OOM");
    return libs.items;
}

/// Links an executable that contains LLVM with Apple's linker instead of Zig's.
///
/// LLVM's archives are full of weak C++ symbols. While they are exported, the loader has to look every one of them
/// up at each launch, because another image could define it too. Zig 0.17.1 can neither hide them nor write chained
/// fixups, and that cost more than compiling a small module. Nothing links against these executables, so they export
/// nothing. Apple's linker also takes the system's libc++, which is the one LLVM was compiled for.
///
/// Zig's compiler-rt is left out on purpose: it also defines `memcpy`, `exp` and more, which would take the place of
/// the system's in LLVM. A program that needs it (`std.json` does, for 128-bit floats) fails to link here.
fn link(b: *std.Build, name: []const u8, root: []const u8, api: *std.Build.Module, libs: []const std.Build.LazyPath, record: bool) std.Build.LazyPath {
    const target = api.resolved_target.?;
    const options = b.addOptions();
    options.addOption(bool, "record", record);
    const object = b.addObject(.{ .name = name, .root_module = b.createModule(.{
        .root_source_file = b.path(root),
        .target = target,
        .optimize = api.optimize,
        .link_libc = true,
        .imports = &.{ .{ .name = "zllvm", .module = api }, .{ .name = "options", .module = options.createModule() } },
    }) });
    const operators = b.addObject(.{ .name = "operator_new", .root_module = b.createModule(.{
        .root_source_file = b.path("src/operator_new.zig"),
        .target = target,
        .optimize = api.optimize,
        .link_libc = true,
    }) });
    const run = b.addSystemCommand(&.{ "/usr/bin/xcrun", "--sdk", "macosx", "clang++", "-Wl,-dead_strip,-no_exported_symbols" });
    run.addArg(b.fmt("-mmacosx-version-min={f}", .{target.result.os.version_range.semver.min}));
    if (record) run.addArg("-fprofile-generate");
    // Libraries built for link-time optimization are compiled here, which takes a minute, so what did not change is kept.
    run.addArg("-Wl,-cache_path_lto,.zig-cache/lto");
    // The debug map names object files by absolute path, which would make the executable depend on its location.
    // The names of local functions are a fifth of the file. Without them, crash traces and profilers show addresses;
    // a debug build keeps them.
    if (api.optimize.? != .debug) run.addArg("-Wl,-S,-x");
    run.addFileArg(object.getEmittedBin());
    run.addFileArg(operators.getEmittedBin());
    for (libs) |lib| run.addFileArg(lib);
    run.addArg("-o");
    return run.addOutputFileArg(name);
}
