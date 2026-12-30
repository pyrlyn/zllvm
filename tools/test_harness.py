"""Small regression tests; uses synthetic data and never builds LLVM."""
import argparse
import pathlib
import tempfile
import types
import unittest
from unittest import mock

import corpus
import profile
import smoke
import zbench


class HarnessTests(unittest.TestCase):
    def test_stack_cycle_and_invalid_indexes(self):
        with self.assertRaisesRegex(ValueError, "cyclic"):
            list(profile.stack_labels({"frame": [0, 0], "prefix": [1, 0]}, {0: "f"}, 0))
        for index in (-1, 2, "0"):
            with self.subTest(index=index), self.assertRaisesRegex(ValueError, "invalid"):
                list(profile.stack_labels({"frame": [0], "prefix": [None]}, {0: "f"}, index))

    def test_stack_order_and_limit(self):
        self.assertEqual(list(profile.stack_labels({"frame": [0, 1], "prefix": [None, 0]}, {0: "root", 1: "leaf"}, 1)), ["leaf", "root"])
        with mock.patch.object(profile, "MAX_STACK_DEPTH", 1), self.assertRaisesRegex(ValueError, "depth"):
            list(profile.stack_labels({"frame": [0, 1], "prefix": [None, 0]}, {0: "root", 1: "leaf"}, 1))

    def test_profile_file_limit(self):
        with tempfile.TemporaryDirectory() as d:
            p = pathlib.Path(d) / "profile.json"
            p.write_text('{"a":1}')
            self.assertEqual(profile.read_json(p), {"a": 1})
            with mock.patch.object(profile, "MAX_PROFILE_BYTES", 2), self.assertRaisesRegex(ValueError, "size"):
                profile.read_json(p)

    def test_toolchain_names_are_safe_and_unique(self):
        for spec in ("../escape=/bin", "/tmp/escape=/bin", "..=/bin", "= /bin", "foo", "foo="):
            with self.subTest(spec=spec), self.assertRaises(SystemExit):
                corpus.Toolchain(spec)
        with tempfile.TemporaryDirectory() as d:
            clang = pathlib.Path(d) / "clang"
            clang.touch()
            clang.chmod(0o755)
            self.assertEqual(corpus.toolchains([f"base={d}"])[0].name, "base")
            with self.assertRaisesRegex(SystemExit, "unique"):
                corpus.toolchains([f"base={d}", f"base={d}"])

    def test_results_stay_under_root(self):
        with tempfile.TemporaryDirectory() as d, mock.patch.object(corpus, "ROOT", pathlib.Path(d)):
            stamp = "2026-12-27T00:00:00+00:00"
            self.assertEqual(zbench.result_directory(stamp, "safe"), pathlib.Path(d).resolve() / "bench/results/20261227T000000-safe")
            for label in ("../escape", "/tmp/escape", "..", "", "a/b"):
                with self.subTest(label=label), self.assertRaises(argparse.ArgumentTypeError):
                    zbench.result_directory(stamp, label)
            bench = pathlib.Path(d) / "bench"
            bench.mkdir()
            (bench / "results").symlink_to(pathlib.Path(d), target_is_directory=True)
            with self.assertRaisesRegex(ValueError, "symlink"):
                zbench.result_directory(stamp, "safe")

    def test_bless_refuses_partial_or_failed_build(self):
        passed = types.SimpleNamespace(runs={"O0g": (0, "ok"), "O2": (0, "ok")})
        partial = types.SimpleNamespace(runs={"O0g": (0, "ok")})
        runs = {("base", "O0g"): (0, "ok"), ("base", "O2"): (0, "ok")}
        self.assertTrue(smoke.can_bless([passed], runs, {}, set(), 0))
        self.assertFalse(smoke.can_bless([passed, partial], runs, {}, set(), 0))
        self.assertFalse(smoke.can_bless([passed], runs, {("base", "build"): "failed"}, set(), 0))
        self.assertTrue(smoke.can_bless([passed], runs, {("base", "known"): "failure"}, {("base", "known")}, 0))

    def test_compiler_argv_validation(self):
        self.assertEqual(corpus.compiler_argv(["/tools/llc", "-O0", "-disable-verify", "-filetype=obj", "input.bc", "-o", "/dev/null"])[0], "/tools/llc")
        self.assertEqual(corpus.compiler_argv(["/tools/clang++", "-std=c++17", "-Xclang", "-fno-pch-timestamp", "-I/SDK with spaces", "-c", "p.cpp", "-o", "p.o"])[1], "-std=c++17")
        for args in (["/usr/bin/sh", "script"], ["/tools/clang", "@args"], ["/tools/clang", "-Xclang", "-load"], ["/tools/clang", "-fplugin=evil"], ["/tools/clang", "-B/tmp"], ["/tools/clang", "-o", "-Xclang"]):
            with self.subTest(args=args), self.assertRaises(ValueError):
                corpus.compiler_argv(args)

    def test_program_of_the_wrong_kind_is_not_called_unknown(self):
        with mock.patch.object(corpus, "llvm_src", return_value="/src"), mock.patch.object(corpus, "baseline_build", return_value="/build"):
            self.assertEqual([p["name"] for p in corpus.programs("smoke", ["abi"])], ["abi"])
            with self.assertRaisesRegex(SystemExit, r"not a kernel program: \['abi'\]"):
                corpus.programs("kernel", ["abi", "perm"])
            with self.assertRaisesRegex(SystemExit, r"unknown program in \['nope'\]"):
                corpus.programs("kernel", ["abi", "nope"])

    def test_compile_command_that_ends_in_xclang(self):
        with mock.patch.object(corpus, "llvm_src", return_value="/src"), mock.patch.object(corpus, "baseline_build", return_value="/build"):
            entry = {"command": "clang -DX -Xclang -include-pch -Xclang p.pch -c a.cpp", "file": "a.cpp"}
            self.assertEqual(corpus.llvm_tu_flags(entry)[0], "-DX")
            with self.assertRaisesRegex(ValueError, "ends in -Xclang"):
                corpus.llvm_tu_flags(dict(entry, command="clang -DX -Xclang"))

    def test_report_path_is_confined(self):
        with tempfile.TemporaryDirectory() as d, mock.patch.object(corpus, "ROOT", pathlib.Path(d)):
            root = pathlib.Path(d)
            target = root / "bench/results/run/raw.json"
            target.parent.mkdir(parents=True)
            target.write_text('{"ok":true}')
            self.assertEqual(zbench.read_report(target), {"ok": True})
            outside = root / "raw.json"
            outside.write_text("{}")
            with self.assertRaises(ValueError):
                zbench.read_report(outside)
            symlink = target.parent / "other"
            symlink.symlink_to(outside)
            with self.assertRaises(ValueError):
                zbench.read_report(symlink)

    def test_linker_diagnostic_cannot_select_arbitrary_program_or_output(self):
        tc = types.SimpleNamespace(tool=lambda name: "/usr/bin/true")
        self.assertEqual(zbench.validate_linker_argv(["/usr/bin/true", "-o", "/tmp/out"], tc, "/tmp/out", True)[0], "/usr/bin/true")
        for argv in (["/usr/bin/false", "-o", "/tmp/out"], ["/usr/bin/true", "-o", "/tmp/other"], ["-o", "/tmp/out"]):
            with self.subTest(argv=argv), self.assertRaises(ValueError):
                zbench.validate_linker_argv(argv, tc, "/tmp/out", True)


if __name__ == "__main__":
    unittest.main()
