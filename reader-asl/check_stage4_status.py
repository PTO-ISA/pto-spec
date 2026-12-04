#!/usr/bin/env python3
"""Build or check the Stage 4 per-instruction Reader status table."""

import argparse
import csv
import io
import subprocess
from collections import Counter

from check_samples import READER, READER_PAGE_HEADER, ROOT, require
from inventory import BASELINE, CATALOGS, render_inventory
from review_lineage import review_membership


ROW_FIELDS = ("baseline_commit", "surface", "classification", "mnemonic", "id")
FIELDS = (*ROW_FIELDS, "status", "reconciliation_commit", "reader_file",
          "review_file", "delta_review_file", "delta_review_status",
          "provenance_status")
STATUSES = ("RECONCILED", "DRAFT", "BLOCKED")


def verify_reconciliation_commit(commit):
    object_check = subprocess.run(
        ["git", "cat-file", "-e", f"{commit}^{{commit}}"], cwd=ROOT,
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    require(object_check.returncode == 0,
            f"reconciliation commit {commit} does not resolve")
    baseline_check = subprocess.run(
        ["git", "merge-base", "--is-ancestor", BASELINE, commit], cwd=ROOT,
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    head_check = subprocess.run(
        ["git", "merge-base", "--is-ancestor", commit, "HEAD"], cwd=ROOT,
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    require(baseline_check.returncode == 0 and head_check.returncode == 0,
            f"reconciliation commit {commit} is not landed between the Reader baseline and HEAD")


def render_status(final=True):
    inventory = (READER / "inventory.tsv").read_text(encoding="utf-8")
    expected_inventory, _ = render_inventory()
    require(inventory == expected_inventory, "inventory.tsv differs from the pinned inventory")
    rows = {row["mnemonic"]: row for row in csv.DictReader(io.StringIO(inventory), delimiter="\t")}
    expected = {ROOT / row["reader_file"] for row in rows.values()}
    actual = {path for surface in CATALOGS for path in (READER / surface).rglob("*.md")}
    require(len(expected) == len(rows), "inventory.tsv repeats a Reader page")
    require(actual == expected,
            f"Reader pages: missing {sorted(expected - actual)}, unexpected {sorted(actual - expected)}")
    membership, _ = review_membership(rows, require_review=final)
    verified_reconciliation_commits = set()

    counts = {surface: Counter() for surface in CATALOGS}
    output = io.StringIO()
    writer = csv.DictWriter(output, FIELDS, delimiter="\t", lineterminator="\n")
    writer.writeheader()
    for name, row in rows.items():
        path = ROOT / row["reader_file"]
        header = READER_PAGE_HEADER.match(path.read_text(encoding="utf-8"))
        require(header and header.groups()[:2] == (row["id"], BASELINE),
                f"{row['reader_file']}: invalid status or header does not match the inventory")
        status = header[3]
        reconciliation_commit = header[4]
        require(not reconciliation_commit or status == "RECONCILED",
                f"{row['reader_file']}: a follow-up reconciliation commit requires RECONCILED")
        if (final and reconciliation_commit
                and reconciliation_commit not in verified_reconciliation_commits):
            verify_reconciliation_commit(reconciliation_commit)
            verified_reconciliation_commits.add(reconciliation_commit)
        counts[row["surface"]][status] += 1
        review_file, delta_review_file, delta_review_status = membership[name]
        writer.writerow({**{field: row[field] for field in ROW_FIELDS}, "status": status,
                         "reader_file": row["reader_file"], "review_file": review_file,
                         "delta_review_file": delta_review_file,
                         "delta_review_status": delta_review_status,
                         "provenance_status": (
                             "LANDED" if final and reconciliation_commit
                             else "PENDING" if reconciliation_commit else "BASELINE"),
                         "reconciliation_commit": reconciliation_commit})
    if final:
        require(len(verified_reconciliation_commits) == 1,
                "Reader follow-up pages must share one stable landed reconciliation commit")
    return output.getvalue(), counts, len(set(membership.values()))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write", action="store_true")
    mode.add_argument("--write-candidate", action="store_true")
    args = parser.parse_args()
    target = READER / "status.tsv"
    try:
        final = not args.write_candidate
        projection, counts, chapters = render_status(final=final)
        if args.write or args.write_candidate:
            target.write_text(projection, encoding="utf-8")
        else:
            require(target.read_text(encoding="utf-8") == projection,
                    "status.tsv differs from the Reader pages and chapter evidence")
    except (OSError, ValueError) as error:
        raise SystemExit(str(error)) from error

    totals = Counter()
    for surface, statuses in counts.items():
        totals.update(statuses)
        print(f"{surface}: " + ", ".join(f"{statuses[status]} {status}" for status in STATUSES))
    print(f"{sum(totals.values())} mnemonics across {chapters} review chapters: "
          + ", ".join(f"{totals[status]} {status}" for status in STATUSES))


if __name__ == "__main__":
    main()
