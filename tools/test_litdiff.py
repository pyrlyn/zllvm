"""Never treat a missing, newly skipped or partial lit run as a pass."""
import pathlib
import tempfile
import unittest

import litdiff


class LitDiffTests(unittest.TestCase):
    def test_pass_to_skip_is_a_regression(self):
        for code in ("FAIL", "XFAIL", "UNSUPPORTED", "absent"):
            self.assertTrue(litdiff.is_worse("PASS", code))
        self.assertFalse(litdiff.is_worse("FAIL", "FAIL"))
        self.assertFalse(litdiff.is_worse("FAIL", "PASS"))
        self.assertTrue(litdiff.is_worse("FAIL", "absent"))
        self.assertTrue(litdiff.is_worse("FAIL", "TIMEOUT"))

    def test_new_tests_must_pass(self):
        self.assertTrue(litdiff.is_worse("absent", "FAIL"))
        self.assertTrue(litdiff.is_worse("absent", "UNSUPPORTED"))
        self.assertFalse(litdiff.is_worse("absent", "PASS"))

    def test_empty_and_duplicate_results_rejected(self):
        for data in ({}, {"tests": []}, {"tests": [{"name": "A", "code": "PASS"}, {"name": "A", "code": "FAIL"}]}):
            with self.subTest(data=data), self.assertRaises(SystemExit):
                litdiff.parse_results(data)
        self.assertEqual(litdiff.parse_results({"tests": [{"name": "LLVM :: a", "code": "PASS"}]}), {"LLVM :: a": "PASS"})

    def test_paths_confined_to_source_root(self):
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d)
            (root / "llvm").mkdir()
            self.assertEqual(litdiff.test_paths(root, ["llvm"]), [root.resolve() / "llvm"])
            for p in ("..", "/tmp", "missing"):
                with self.subTest(path=p), self.assertRaises(SystemExit):
                    litdiff.test_paths(root, [p])


if __name__ == "__main__":
    unittest.main()
