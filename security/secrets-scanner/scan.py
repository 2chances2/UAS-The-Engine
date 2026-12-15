#!/usr/bin/env python3
"""Conservative first-pass text scanner. Reports only counts and rule IDs."""
import argparse
import collections
import json
import pathlib
import re
import subprocess
import sys

SECURITY = pathlib.Path(__file__).resolve().parents[1]
MAX_BYTES = 4 * 1024 * 1024
RULES = [(p["id"], re.compile(p["regex"])) for p in
         json.loads((SECURITY / "sensitive-patterns.json").read_text(encoding="utf-8"))["patterns"]]

def inspect(data):
    if len(data) > MAX_BYTES or b"\x00" in data:
        return ["unsupported-artifact"]
    try:
        text = data.decode("utf-8-sig")
    except UnicodeError:
        return ["unsupported-artifact"]
    return [name for name, pattern in RULES if pattern.search(text)]

def git(*args):
    return subprocess.run(["git", *args], check=True, stdout=subprocess.PIPE,
                          stderr=subprocess.DEVNULL).stdout

def scan(staged=False, base=None):
    if staged:
        raw = git("diff", "--cached", "--name-only", "--diff-filter=ACMR", "-z")
    elif base:
        raw = git("diff", "--name-only", "--diff-filter=ACMR", "-z", base, "HEAD", "--")
    else:
        raw = git("ls-tree", "-r", "--name-only", "-z", "HEAD")
    counts = collections.Counter()
    files = 0
    for path in raw.split(b"\0"):
        if not path:
            continue
        files += 1
        counts.update(inspect(path))
        try:
            name = path.decode("utf-8")
            spec = ":" + name if staged else "HEAD:" + name
            # Inspect the Git blob, not the working-tree file or a symlink target.
            size = int(git("cat-file", "-s", spec))
            if size > MAX_BYTES:
                counts["unsupported-artifact"] += 1
                continue
            counts.update(inspect(git("show", spec)))
        except (UnicodeError, ValueError, subprocess.CalledProcessError):
            counts["unreadable-artifact"] += 1
    return {"scope": "staged" if staged else ("changed" if base else "tracked"),
            "files_examined": files, "rule_counts": dict(sorted(counts.items())),
            "text_scan_status": "HOLD" if counts else "CLEAR",
            "full_privacy_gate": "NOT_EVALUATED"}

def main():
    parser = argparse.ArgumentParser()
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--staged", action="store_true")
    group.add_argument("--base")
    args = parser.parse_args()
    try:
        result = scan(args.staged, args.base)
    except (OSError, ValueError, subprocess.CalledProcessError):
        print(json.dumps({"text_scan_status": "HOLD", "reason": "scan-unavailable"}))
        return 2
    print(json.dumps(result, sort_keys=True))
    return 1 if result["text_scan_status"] == "HOLD" else 0

if __name__ == "__main__":
    sys.exit(main())
