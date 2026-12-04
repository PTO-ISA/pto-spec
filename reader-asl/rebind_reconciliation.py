#!/usr/bin/env python3
"""Rebind Reader follow-up pages to one stable landed formal commit."""

import argparse
import re
import subprocess
from pathlib import Path

from check_samples import READER_PAGE_HEADER
from inventory import BASELINE, CATALOGS


ROOT = Path(__file__).resolve().parent.parent
COMMIT = re.compile(r"[0-9a-f]{40}")


def require(condition, message):
    if not condition:
        raise ValueError(message)


def landed(commit):
    require(COMMIT.fullmatch(commit), f"invalid commit identity {commit}")
    exists = subprocess.run(
        ["git", "cat-file", "-e", f"{commit}^{{commit}}"], cwd=ROOT,
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    require(exists.returncode == 0, f"formal commit {commit} does not resolve")
    after_baseline = subprocess.run(
        ["git", "merge-base", "--is-ancestor", BASELINE, commit], cwd=ROOT,
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    before_head = subprocess.run(
        ["git", "merge-base", "--is-ancestor", commit, "HEAD"], cwd=ROOT,
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    require(after_baseline.returncode == 0 and before_head.returncode == 0,
            f"formal commit {commit} is not landed between {BASELINE} and HEAD")


def rebind_source(source, commit, path):
    header = READER_PAGE_HEADER.match(source)
    require(header is not None, f"{path}: invalid Reader YAML header")
    if header[4] is None:
        return source, False
    start, end = header.span(4)
    return source[:start] + commit + source[end:], True


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--commit", required=True)
    parser.add_argument("--write", action="store_true", required=True)
    args = parser.parse_args()
    try:
        landed(args.commit)
        changed = 0
        for surface in CATALOGS:
            for path in sorted((ROOT / "reader-asl" / surface).rglob("*.md")):
                source = path.read_text(encoding="utf-8")
                updated, rebound = rebind_source(source, args.commit, path)
                if rebound:
                    path.write_text(updated, encoding="utf-8")
                    changed += 1
        require(changed, "no Reader reconciliation fields found")
        print(f"Rebound {changed} Reader pages to landed formal commit {args.commit}")
    except (OSError, ValueError) as error:
        raise SystemExit(str(error)) from error


if __name__ == "__main__":
    main()
