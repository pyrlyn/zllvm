"""Exercise candidate reset on a tiny synthetic repository, never the LLVM cache."""
import os
import pathlib
import shutil
import subprocess
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]


class CandidateTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = pathlib.Path(self.tmp.name)
        self.cache = self.root / "cache"
        self.baseline = self.cache / "llvm-project"
        self.source = self.cache / "candidate/llvm-project"
        self.baseline.mkdir(parents=True)
        self.git(self.baseline, "init", "-q")
        self.git(self.baseline, "config", "user.name", "Synthetic")
        self.git(self.baseline, "config", "user.email", "synthetic@example.invalid")
        (self.baseline / "file.txt").write_text("original\n")
        self.git(self.baseline, "add", "file.txt")
        self.git(self.baseline, "commit", "-qm", "pin")
        sha = self.git(self.baseline, "rev-parse", "HEAD").stdout.strip()
        self.tools = self.root / "toolchain"
        self.tools.mkdir()
        shutil.copy2(ROOT / "toolchain/candidate.sh", self.tools)
        shutil.copy2(ROOT / "toolchain/env.sh", self.tools)
        (self.tools / "llvm.pin").write_text(f"LLVM_TAG=test\nLLVM_SHA={sha}\n")
        for name in ("fetch-llvm.sh", "build-llvm.sh"):
            p = self.tools / name
            p.write_text("#!/bin/sh\nexit 0\n")
            p.chmod(0o755)
        self.patches = self.root / "patches/test"
        self.patches.mkdir(parents=True)

    def git(self, path, *args):
        return subprocess.run(["git", "-C", str(path), *args], check=True, capture_output=True, text=True)

    def candidate(self, *args, discard="0"):
        env = dict(os.environ, ZLLVM_CACHE=str(self.cache), ZLLVM_DISCARD=discard)
        env.pop("ZLLVM_LLVM_SRC", None)
        env.pop("ZLLVM_LLVM_BUILD", None)
        return subprocess.run([str(self.tools / "candidate.sh"), *args], env=env, capture_output=True, text=True)

    def desired(self, text):
        (self.baseline / "file.txt").write_text(text + "\n")
        patch = self.git(self.baseline, "diff", "--", "file.txt").stdout
        self.git(self.baseline, "checkout", "--", "file.txt")
        (self.patches / "change.patch").write_text(patch)
        (self.patches / "series").write_text("change.patch\n")

    def assert_success(self, result):
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_staged_and_untracked_work_is_never_discarded(self):
        self.assert_success(self.candidate())
        p = self.source / "file.txt"
        p.write_text("user edit\n")
        self.git(self.source, "add", "file.txt")
        before = self.git(self.source, "write-tree").stdout
        self.desired("series")
        self.assertNotEqual(self.candidate().returncode, 0)
        self.assertEqual(p.read_text(), "user edit\n")
        self.assertEqual(self.git(self.source, "write-tree").stdout, before)
        (self.source / "new.txt").write_text("untracked\n")
        diff = self.candidate("diff")
        self.assert_success(diff)
        self.assertIn("+user edit", diff.stdout)
        self.assertIn("+untracked", diff.stdout)
        self.assertEqual(self.git(self.source, "write-tree").stdout, before)
        self.assertNotEqual(self.candidate(discard="0").returncode, 0)
        self.assertTrue((self.source / "new.txt").exists())

    def test_known_series_can_be_updated_and_reopened(self):
        self.desired("series one")
        self.assert_success(self.candidate())
        self.assertEqual((self.source / "file.txt").read_text(), "series one\n")
        before = (self.source / "file.txt").stat().st_mtime_ns
        self.assert_success(self.candidate())
        self.assertEqual((self.source / "file.txt").stat().st_mtime_ns, before)
        self.desired("series two")
        self.assert_success(self.candidate())
        self.assertEqual((self.source / "file.txt").read_text(), "series two\n")

    def test_legacy_cache_adopts_matching_series_but_not_unknown_index(self):
        self.desired("series one")
        self.assert_success(self.candidate())
        (self.source / ".git/zllvm-series-tree").unlink()
        self.assert_success(self.candidate())
        (self.source / ".git/zllvm-series-tree").unlink()
        self.desired("series two")
        self.assertNotEqual(self.candidate().returncode, 0)
        self.assertEqual((self.source / "file.txt").read_text(), "series one\n")


if __name__ == "__main__":
    unittest.main()
