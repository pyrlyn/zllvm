"""Object-diff jobs must not silently skip a requested translation unit."""
import pathlib
import unittest
from unittest import mock

import corpus
import objdiff


class ObjectDiffTests(unittest.TestCase):
    def test_unmatched_glob_fails_even_with_one_match(self):
        src = pathlib.Path("/synthetic/llvm-project")
        database = [{"file": str(src / "llvm/lib/Test.cpp"), "directory": str(src)}]
        with mock.patch.object(corpus, "programs", return_value=[]), mock.patch.object(corpus, "llvm_src", return_value=src), mock.patch.object(corpus, "llvm_database", return_value=database), mock.patch.object(corpus, "llvm_tu_flags", return_value=[]):
            with self.assertRaisesRegex(SystemExit, "no LLVM translation unit matched"):
                objdiff.jobs([], ["llvm/lib/Test.cpp", "llvm/lib/Missing.cpp"], {}, pathlib.Path("/unused"))


if __name__ == "__main__":
    unittest.main()
