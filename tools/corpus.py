"""Shared helpers for tools/smoke.py and tools/zbench.py: the LLVM pin, the
corpus manifest, and the exact compile/link commands used for corpus programs."""
import functools
import hashlib
import json
import os
import pathlib
import re
import shlex
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
CORPUS = ROOT / "corpus"
CONFIGS = {"O0g": ["-O0", "-g"], "O2": ["-O2"]}


@functools.cache
def pin():
    lines = (ROOT / "toolchain/llvm.pin").read_text().splitlines()
    return dict(line.split("=", 1) for line in lines if "=" in line and not line.startswith("#"))


def cache_dir():
    return pathlib.Path(os.environ.get("ZLLVM_CACHE", pathlib.Path.home() / ".cache/zllvm"))


def llvm_src():
    return cache_dir() / "llvm-project"


def baseline_build():
    return pathlib.Path(os.environ.get("ZLLVM_LLVM_BUILD", cache_dir() / "build" / (pin()["LLVM_TAG"] + "-release")))


@functools.cache
def sdk():
    return subprocess.run(["xcrun", "--sdk", "macosx", "--show-sdk-path"], check=True, capture_output=True, text=True).stdout.strip()


def sha256(path):
    with pathlib.Path(path).open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


COMPILER_TOOLS = re.compile(r"(?:clang(?:\+\+)?|llc|opt|ld64\.lld|ld|lld)(?:-[0-9]+)?")
# Explicitly supported driver and backend options used by the local benchmark
# corpus, LLVM's build database and profiling recipes. No response files,
# plugin loading, arbitrary -Xclang options, driver configs or linker overrides.
SIMPLE_OPTIONS = {
    "--version", "-version", "-cc1", "-c", "-S", "-g", "-g0", "-emit-llvm", "-fsyntax-only",
    "-disable-verify", "-verify-machineinstrs", "-time-passes", "-stats",
    "-fPIC", "-fvisibility-inlines-hidden", "-pedantic", "-fdiagnostics-color",
    "-fno-exceptions", "-funwind-tables", "-fno-rtti", "-ffp-contract=off",
    "-fuse-ld=lld", "-gline-tables-only",
}
VALUE_OPTIONS = {"-o", "-isysroot", "-arch", "-target", "-I", "-isystem", "-D", "-U"}
XCLANG_OPTIONS = {"-fno-pch-timestamp", "-emit-llvm-only", "-disable-llvm-passes"}


def compiler_argv(argv):
    if not argv:
        raise ValueError("missing compiler command")
    args = [str(a) for a in argv]
    if not COMPILER_TOOLS.fullmatch(pathlib.Path(args[0]).name):
        raise ValueError("unsupported compiler tool")
    i = 1
    while i < len(args):
        token = args[i]
        if not token or any(ord(c) < 32 for c in token) or token.startswith("@"):
            raise ValueError("invalid compiler argument")
        if token == "-Xclang":
            i += 1
            if i == len(args) or args[i] not in XCLANG_OPTIONS:
                raise ValueError("unsupported -Xclang option")
        elif token in VALUE_OPTIONS:
            i += 1
            if i == len(args) or not args[i] or args[i].startswith(("-", "@")) or any(ord(c) < 32 for c in args[i]):
                raise ValueError(f"invalid value for {token}")
        elif token in SIMPLE_OPTIONS or re.fullmatch(r"-O(?:[0-3szg]|fast)", token):
            pass
        elif re.fullmatch(r"-(?:std|filetype|mtriple|run-pass|target|march|mcpu|ffp-contract)=[A-Za-z0-9+.,_-]+", token):
            pass
        elif token.startswith(("-I", "-D", "-U", "-ffile-prefix-map=")) and len(token) > 2:
            pass
        elif re.fullmatch(r"-W(?:no-)?[A-Za-z0-9+=_-]+", token):
            pass
        elif token.startswith("-"):
            raise ValueError(f"unsupported compiler argument: {token}")
        i += 1
    return args


class Toolchain:
    """A directory with clang; llc, ld64.lld and llvm-dwarfdump are optional siblings."""

    def __init__(self, spec):
        self.name, separator, where = spec.partition("=")
        if not separator or not where or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{0,63}", self.name):
            raise SystemExit("error: toolchain must be NAME=CLANG_OR_BINDIR (safe name, nonempty path)")
        path = pathlib.Path(where).expanduser().resolve()
        self.bin = path if path.is_dir() else path.parent
        self.clang = str(self.bin / "clang")
        if not os.access(self.clang, os.X_OK):
            raise SystemExit(f"error: toolchain {self.name}: {self.clang} is not executable")

    def tool(self, name):
        path = self.bin / name
        return str(path) if os.access(path, os.X_OK) else None

    def version(self):
        return subprocess.run([self.clang, "--version"], check=True, capture_output=True, text=True).stdout.splitlines()[0]

    def prefix_map(self):
        """Keeps the location of the toolchain's own headers out of debug info, so that two builds of the same
        compiler in different directories give identical objects. Must come after other prefix maps: the last match wins."""
        return [f"-ffile-prefix-map={self.bin.parent}/lib/clang=clang-resource"]


def toolchains(specs):
    result = [Toolchain(spec) for spec in specs]
    if len({tc.name for tc in result}) != len(result):
        raise SystemExit("error: toolchain names must be unique")
    return result


def programs(kind=None, only=None):
    manifest = json.loads((CORPUS / "manifest.json").read_text())
    subst = lambda s: s.replace("${LLVM_SRC}", str(llvm_src())).replace("${LLVM_BUILD}", str(baseline_build()))
    out = []
    if unknown := set(only or ()) - {prog["name"] for prog in manifest["programs"]}:
        raise SystemExit(f"error: unknown program in {sorted(unknown)}")
    for prog in manifest["programs"]:
        if (kind and prog["kind"] != kind) or (only and prog["name"] not in only):
            continue
        prog = dict(prog, src=[subst(s) for s in prog["src"]], flags=manifest["flags"] + [subst(f) for f in prog.get("flags", [])],
                    std=manifest["std"], cxx=any(s.endswith(".cpp") for s in prog["src"]))
        out.append(prog)
    if other := set(only or ()) - {prog["name"] for prog in out}:
        raise SystemExit(f"error: not a {kind} program: {sorted(other)}")
    return out


def compile_cmd(tc, prog, src, config_flags, out, emit_llvm=False):
    """Run with cwd=CORPUS. Prefix maps keep objects independent of checkout and cache locations."""
    std = prog["std"]["cxx" if src.endswith(".cpp") else "c"]
    maps = [f"-ffile-prefix-map={CORPUS}=corpus", f"-ffile-prefix-map={llvm_src()}=llvm-project", f"-ffile-prefix-map={baseline_build()}=llvm-build"]
    return [tc.clang, std, *prog["flags"], *config_flags, "-isysroot", sdk(), *maps, *tc.prefix_map(), "-c", src, "-o", str(out)] + (["-emit-llvm"] if emit_llvm else [])


def llvm_database():
    """Compile commands of the pinned LLVM build, for compiling files from that tree with other compilers."""
    return json.loads((baseline_build() / "compile_commands.json").read_text())


def llvm_tu_flags(entry):
    """Flags of one compile_commands entry without output, dependency-file, input, optimization, debug and
    precompiled-header arguments (LLVM's build uses a host-compiler PCH), plus prefix maps. Append the toolchain's
    prefix_map() and run with cwd=entry["directory"]."""
    argv, flags, skip = shlex.split(entry["command"])[1:], [], 0
    for i, arg in enumerate(argv):
        if skip:
            skip -= 1
        elif arg in ("-o", "-MT", "-MF"):
            skip = 1
        elif arg == "-Xclang" and i + 1 == len(argv):
            raise ValueError("compile command ends in -Xclang")
        elif arg == "-Xclang" and argv[i + 1] in ("-include-pch", "-include"):
            skip = 3   # "-Xclang -include[-pch] -Xclang <file>"
        elif arg not in ("-c", "-MD", "-Winvalid-pch", entry["file"]) and not arg.startswith(("-O", "-g")):
            flags.append(arg)
    return flags + [f"-ffile-prefix-map={llvm_src()}=llvm-project", f"-ffile-prefix-map={baseline_build()}=llvm-build"]


def link_cmd(tc, prog, objs, out, lld=False):
    driver = tc.clang + ("++" if prog["cxx"] else "")
    return [driver, *map(str, objs), "-isysroot", sdk(), "-o", str(out)] + (["-fuse-ld=lld"] if lld else [])


def xfails():
    return json.loads((CORPUS / "manifest.json").read_text()).get("xfail", {})


def expect_path(prog, scale):
    return CORPUS / "expect" / f"{prog['name']}.{scale}.txt"
