#!/usr/bin/env python3
"""Run LLVM's own tests with two builds and compare the results test by test.

  tools/litdiff.py --tc base=BINDIR --tc cand=BINDIR llvm/test/CodeGen/AArch64 [PATH ...] [-j N]

Each PATH is relative to the root of the LLVM tree. Every build runs the tests of the tree it was built from, so a
candidate also runs the tests that its patches add. The first build is the reference. The exit status is 1 when a
test that the reference passes (or does not run) fails in another build, or when a test that only another build
has does not pass. Tests that fail in the reference too are counted, not judged: a build without all of LLVM's
tools fails the tests that need them.
"""
import argparse
import collections
import json
import pathlib
import re
import subprocess
import sys
import tempfile

GOOD = {"PASS", "XFAIL", "UNSUPPORTED"}


def results(bindir, paths, jobs, out):
    """{test name: result code} from the llvm-lit of the build in bindir."""
    lit = bindir / "llvm-lit"
    cache = bindir.parent / "CMakeCache.txt"
    if not lit.exists() or not cache.exists():
        raise SystemExit(f"error: {bindir} is not the bin directory of an LLVM build with tests")
    match = re.search(r"^CMAKE_HOME_DIRECTORY:INTERNAL=(.*)$", cache.read_text(), re.M)
    if not match:
        raise SystemExit(f"error: {cache} lacks CMAKE_HOME_DIRECTORY")
    src = pathlib.Path(match.group(1)).parent.resolve()
    inputs = test_paths(src, paths)
    # llvm-lit exits with 1 when a test fails; whether it ran at all is decided by its result file.
    proc = subprocess.run([str(lit), "-q", "-j", str(jobs), "-o", str(out), *map(str, inputs)], capture_output=True, text=True)
    if proc.returncode not in (0, 1) or not out.exists():
        raise SystemExit(f"error: {lit} did not complete: {(proc.stderr or proc.stdout).strip().splitlines()[:3]}")
    return parse_results(json.loads(out.read_text()))


def test_paths(src, paths):
    src = src.resolve()
    found = []
    for value in paths:
        relative = pathlib.Path(value)
        target = (src / relative).resolve()
        if relative.is_absolute() or not target.is_relative_to(src) or not target.exists():
            raise SystemExit(f"error: test path must exist under LLVM source tree: {value}")
        found.append(target)
    return found


def parse_results(data):
    tests = data.get("tests")
    if not isinstance(tests, list) or not tests:
        raise SystemExit("error: llvm-lit returned no tests")
    result = {}
    for entry in tests:
        name, code = entry["name"], entry["code"]
        if name in result:
            raise SystemExit(f"error: duplicated llvm-lit result: {name}")
        result[name] = code
    return result


def is_worse(was, now):
    if was == now:
        return False
    if now == "absent":
        return True
    if was == "PASS":
        return now != "PASS"
    if was == "absent":
        return now != "PASS"
    if was in GOOD:
        return now not in GOOD
    return now not in GOOD


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--tc", action="append", required=True, metavar="NAME=BINDIR", help="give at least two; the first is the reference")
    ap.add_argument("paths", nargs="+", metavar="PATH")
    ap.add_argument("-j", type=int, default=6)
    args = ap.parse_args()
    builds = []
    for spec in args.tc:
        name, separator, where = spec.partition("=")
        if not separator or not where or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{0,63}", name):
            ap.error("toolchain must be NAME=BINDIR (safe name, nonempty path)")
        builds.append((name, pathlib.Path(where).expanduser().resolve()))
    if len(builds) < 2 or len({name for name, _ in builds}) != len(builds):
        ap.error("need at least two uniquely named --tc")
    if not 1 <= args.j <= 256:
        ap.error("jobs must be between 1 and 256")
    with tempfile.TemporaryDirectory(prefix="zllvm-litdiff-") as tmp:
        runs = {name: results(bindir, args.paths, args.j, pathlib.Path(tmp) / f"{name}.json") for name, bindir in builds}
    for name, res in runs.items():
        counts = collections.Counter(res.values())
        print(f"{name}: {len(res)} tests: " + ", ".join(f"{code} {n}" for code, n in sorted(counts.items())))
    (ref_name, ref), bad = next(iter(runs.items())), 0
    for name, res in list(runs.items())[1:]:
        moves = collections.Counter()
        for test in sorted(set(ref) | set(res)):
            was, now = ref.get(test, "absent"), res.get(test, "absent")
            if was == now:
                continue
            worse = is_worse(was, now)
            moves[(was, now)] += 1
            if worse or "absent" in (was, now):
                print(f"{'WORSE' if worse else 'NOTE'} {test}: {ref_name} {was}, {name} {now}")
            bad += worse
        for (was, now), n in sorted(moves.items()):
            print(f"{name} against {ref_name}: {n} tests {was} -> {now}")
        both = sum(1 for test, code in res.items() if code not in GOOD and ref.get(test) == code)
        print(f"{name} against {ref_name}: {both} tests fail in both the same way; {'no test is worse' if not bad else str(bad) + ' tests are worse'}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
