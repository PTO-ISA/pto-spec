#!/usr/bin/env python3
"""Preserve original Reader review evidence and validate current delta review."""

import argparse
import csv
import hashlib
import io
import re
import subprocess
from pathlib import Path


READER = Path(__file__).resolve().parent
ROOT = READER.parent
ORIGINAL_READER_COMMIT = "5156e5f48264639e59c8c24df828c382b64c4b54"
ORIGINAL_BASELINE = "a89a53d48f5708328be609fe2e6296ac8bdb4bc2"
REVIEWED_FORMAL_CANDIDATE = "6f368b69b975210b11240e5cf64e4129509ffae1"
REVIEWED_FORMAL_PREDECESSOR = "ce00365a5e28d950fc78eec3be5431681e6855b0"
FORMAL_INPUT_OBJECTS = {
    ".aslref-version": "d0f23e38d92de4a3467d7cfe328d995e106a8e25",
    "asl/": "b043f5ebd7cf99de29a5a0598d52c59206e0b5be",
    "scripts/aslref": "67fb84fa60b09165861aca41a9f309a9bc4de4f6",
    "tests/asl/": "d44e14b09576bf801344225afd33ffaf2c9eff6c",
    "spec/catalog/scalar-forms.json": "b0c0f4348159043cec873fc15c2b5993ccc58ea5",
    "spec/catalog/command-forms.json": "12ae7bb40ca472daa58f2b91915f49989b279d00",
    "spec/catalog/tile-operations.json": "30d8d78664c9fdf63657814c19b50030cf10109d",
}
FORMAL_INPUT_EQUIVALENCE = " ".join(
    f"{path}={object_id}" for path, object_id in FORMAL_INPUT_OBJECTS.items())
ORIGINAL_CHAPTERS = READER / "review" / "original-chapter-lineage.tsv"
ORIGINAL_PAGES = READER / "review" / "original-page-lineage.tsv"
DELTA_REVIEW = READER / "review" / "delta"
ORIGINAL_REVIEW_ARCHIVES = {
    "reader-asl/review/stage3/scalar-bru.md":
        "reader-asl/review/stage3/scalar-bru.md.txt",
    "reader-asl/review/stage3/scalar-fsu.md":
        "reader-asl/review/stage3/scalar-fsu.md.txt",
}
CHAPTER_FIELDS = (
    "review_file", "archive_file", "baseline_commit", "mnemonic_count",
    "review_sha256", "body_sha256", "mnemonics",
)
PAGE_FIELDS = ("mnemonic", "reader_file", "body_sha256")
REVIEW_HEADER = re.compile(r"^Baseline `([0-9a-f]{40})`\. Reviewed (\d+)/(\d+)\b", re.M)
REVIEW_LIST = re.compile(r"^<!-- Reviewed mnemonics: (.+) -->$", re.M)
DELTA_MARKERS = {
    "status": re.compile(r"^<!-- Delta review status: (PENDING|CONFIRMED) -->$", re.M),
    "formal_candidate": re.compile(
        r"^<!-- Independent review formal candidate: ([0-9a-f]{40}) -->$", re.M),
    "formal_predecessor": re.compile(
        r"^<!-- Independent review formal predecessor: ([0-9a-f]{40}) -->$", re.M),
    "formal_equivalence": re.compile(
        r"^<!-- Formal input equivalence: (.+) -->$", re.M),
    "current": re.compile(r"^<!-- Current mnemonics: (.*) -->$", re.M),
    "original_digest": re.compile(r"^<!-- Original body SHA256: ([0-9a-f]{64}) -->$", re.M),
    "current_digest": re.compile(r"^<!-- Current body SHA256: ([0-9a-f]{64}) -->$", re.M),
    "unchanged": re.compile(r"^<!-- Unchanged bodies: (.*) -->$", re.M),
    "changed": re.compile(r"^<!-- Changed bodies: (.*) -->$", re.M),
    "retired": re.compile(r"^<!-- Retired mnemonics: (.*) -->$", re.M),
    "added": re.compile(r"^<!-- Added mnemonics: (.*) -->$", re.M),
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def git_bytes(path):
    return subprocess.run(
        ["git", "show", f"{ORIGINAL_READER_COMMIT}:{path}"],
        cwd=ROOT, check=True, stdout=subprocess.PIPE,
    ).stdout


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def canonical_page(data):
    """Exclude only audited commit pointers from Reader body identity."""
    text = data.decode("utf-8")
    match = re.match(r"\A---\n(?P<header>.*?)\n---\n", text, re.S)
    require(match is not None, "Reader page is missing its initial YAML header")
    normalized = []
    counts = {"baseline_commit": 0, "reconciliation_commit": 0}
    field = re.compile(r"(baseline_commit|reconciliation_commit): ([0-9a-f]{40})")
    for line in match["header"].splitlines():
        name = line.split(":", 1)[0]
        if name not in counts:
            normalized.append(line)
            continue
        parsed = field.fullmatch(line)
        require(parsed is not None, f"invalid {name} field in Reader YAML header")
        counts[name] += 1
    require(counts["baseline_commit"] == 1,
            "Reader YAML header must contain one baseline_commit")
    require(counts["reconciliation_commit"] <= 1,
            "Reader YAML header repeats reconciliation_commit")
    result = "---\n" + "\n".join(normalized) + "\n---\n" + text[match.end():]
    return result.encode("utf-8")


def body_digest(entries):
    digest = hashlib.sha256()
    for mnemonic, body_sha in sorted(entries):
        digest.update(mnemonic.encode("utf-8") + b"\0")
        digest.update(bytes.fromhex(body_sha))
    return digest.hexdigest()


def read_tsv(path):
    with path.open(encoding="utf-8") as source:
        return list(csv.DictReader(source, delimiter="\t"))


def render_tsv(fields, rows):
    output = io.StringIO()
    writer = csv.DictWriter(output, fields, delimiter="\t", lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    return output.getvalue()


def original_inventory():
    data = git_bytes("reader-asl/inventory.tsv").decode("utf-8")
    return {row["mnemonic"]: row for row in csv.DictReader(io.StringIO(data), delimiter="\t")}


def original_review_paths():
    result = subprocess.run(
        ["git", "ls-tree", "-r", "--name-only", ORIGINAL_READER_COMMIT,
         "reader-asl/review/stage3"],
        cwd=ROOT, check=True, text=True, stdout=subprocess.PIPE,
    ).stdout.splitlines()
    return [path for path in result if path.endswith(".md")]


def render_original_lineage():
    inventory = original_inventory()
    page_rows = []
    page_hashes = {}
    for mnemonic, row in sorted(inventory.items()):
        page = git_bytes(row["reader_file"])
        body_sha = sha256(canonical_page(page))
        page_hashes[mnemonic] = body_sha
        page_rows.append({
            "mnemonic": mnemonic,
            "reader_file": row["reader_file"],
            "body_sha256": body_sha,
        })

    chapter_rows = []
    for review_file in original_review_paths():
        source = git_bytes(review_file)
        text = source.decode("utf-8")
        headers = REVIEW_HEADER.findall(text)
        lists = REVIEW_LIST.findall(text)
        require(len(headers) == 1 and len(lists) == 1,
                f"{review_file}: invalid original review evidence")
        baseline, reviewed, total = headers[0]
        names = lists[0].split()
        require(baseline == ORIGINAL_BASELINE
                and int(reviewed) == int(total) == len(names),
                f"{review_file}: invalid original review baseline or count")
        chapter_rows.append({
            "review_file": review_file,
            "archive_file": ORIGINAL_REVIEW_ARCHIVES.get(review_file, review_file),
            "baseline_commit": baseline,
            "mnemonic_count": len(names),
            "review_sha256": sha256(source),
            "body_sha256": body_digest((name, page_hashes[name]) for name in names),
            "mnemonics": " ".join(names),
        })
    return (
        render_tsv(CHAPTER_FIELDS, chapter_rows),
        render_tsv(PAGE_FIELDS, page_rows),
    )


def write_original_lineage():
    chapters, pages = render_original_lineage()
    ORIGINAL_CHAPTERS.write_text(chapters, encoding="utf-8")
    ORIGINAL_PAGES.write_text(pages, encoding="utf-8")


def verify_original_git():
    chapters, pages = render_original_lineage()
    require(ORIGINAL_CHAPTERS.read_text(encoding="utf-8") == chapters,
            "original chapter lineage differs from the preserved Git object")
    require(ORIGINAL_PAGES.read_text(encoding="utf-8") == pages,
            "original page lineage differs from the preserved Git object")


def verify_formal_inputs():
    for path, expected in FORMAL_INPUT_OBJECTS.items():
        git_path = path.removesuffix("/")
        for commit in (REVIEWED_FORMAL_PREDECESSOR, REVIEWED_FORMAL_CANDIDATE):
            actual = subprocess.run(
                ["git", "rev-parse", f"{commit}:{git_path}"], cwd=ROOT,
                check=True, text=True, stdout=subprocess.PIPE,
            ).stdout.strip()
            require(actual == expected,
                    f"{commit}:{path} has object {actual}, expected {expected}")


def current_chapter_names(rows, original_names, chapter):
    current = set(rows)
    names = set(original_names) & current
    if chapter == "scalar-sys":
        names.update({"DSB", "ISB"} & current)
    return sorted(names)


def delta_state(rows, chapter_row, original_pages):
    original_review_file = Path(chapter_row["review_file"])
    archive_file = Path(chapter_row["archive_file"])
    chapter = original_review_file.stem
    original_names = chapter_row["mnemonics"].split()
    current_names = current_chapter_names(rows, original_names, chapter)
    original_set = set(original_names)
    current_set = set(current_names)
    unchanged = []
    changed = []
    current_entries = []
    for name in current_names:
        page = ROOT / rows[name]["reader_file"]
        body_sha = sha256(canonical_page(page.read_bytes()))
        current_entries.append((name, body_sha))
        if name in original_pages and original_pages[name]["body_sha256"] == body_sha:
            unchanged.append(name)
        elif name in original_set:
            changed.append(name)
    return {
        "chapter": chapter,
        "review_file": archive_file.as_posix(),
        "current": current_names,
        "original_digest": chapter_row["body_sha256"],
        "current_digest": body_digest(current_entries),
        "unchanged": unchanged,
        "changed": changed,
        "retired": sorted(original_set - current_set),
        "added": sorted(current_set - original_set),
    }


def delta_path(chapter):
    return DELTA_REVIEW / f"{chapter}.md"


def render_delta(state, status="PENDING"):
    def names(key):
        return " ".join(state[key])

    chapter_note = ""
    if state["chapter"] == "scalar-sys":
        chapter_note = (
            "\nThe original chapter review records 35 reconciled SYS pages and "
            "one ACRE draft among 36 owners. Later branch-local work promoted "
            "the ACRE page while retaining the same Reader body apart from its "
            "baseline line. The current 34-owner SYS set also retires BC.IALL "
            "and BC.IVA and replaces the two FENCE names with DSB and ISB. "
            "ACRE's current-owner alignment and landed provenance remain part "
            "of this PENDING delta review.\n"
        )
    return (
        f"# Reader delta review · {state['chapter']}\n\n"
        f"Original chapter evidence remains byte-preserved in "
        f"`{state['review_file']}`. The original body identity excludes only "
        "the page's audited `baseline_commit` and `reconciliation_commit` "
        "lines. This record describes the current "
        "author candidate and does not claim independent delta review while its "
        f"status is PENDING. An independent reviewer must check the current "
        "owner/catalog mapping, inspect every changed, retired, or added entry, "
        "and confirm that lineage-only bodies remain valid after the owner "
        "migration before setting CONFIRMED. CONFIRMED binds the content review "
        "to the recorded formal candidate through the recorded exact-input "
        "equivalence. Stage 4 validates landed provenance separately."
        f"{chapter_note}\n"
        f"<!-- Delta review status: {status} -->\n"
        f"<!-- Independent review formal candidate: {REVIEWED_FORMAL_CANDIDATE} -->\n"
        f"<!-- Independent review formal predecessor: {REVIEWED_FORMAL_PREDECESSOR} -->\n"
        f"<!-- Formal input equivalence: {FORMAL_INPUT_EQUIVALENCE} -->\n"
        f"<!-- Current mnemonics: {names('current')} -->\n"
        f"<!-- Original body SHA256: {state['original_digest']} -->\n"
        f"<!-- Current body SHA256: {state['current_digest']} -->\n"
        f"<!-- Unchanged bodies: {names('unchanged')} -->\n"
        f"<!-- Changed bodies: {names('changed')} -->\n"
        f"<!-- Retired mnemonics: {names('retired')} -->\n"
        f"<!-- Added mnemonics: {names('added')} -->\n"
    )


def lineage_rows():
    chapters = read_tsv(ORIGINAL_CHAPTERS)
    pages = {row["mnemonic"]: row for row in read_tsv(ORIGINAL_PAGES)}
    for row in chapters:
        review_path = ROOT / row["archive_file"]
        require(sha256(review_path.read_bytes()) == row["review_sha256"],
                f"{row['archive_file']}: original review evidence changed")
        require(row["baseline_commit"] == ORIGINAL_BASELINE,
                f"{row['review_file']}: original baseline changed")
    return chapters, pages


def marker(source, name, path):
    matches = DELTA_MARKERS[name].findall(source)
    require(len(matches) == 1, f"{path}: expected one {name} marker")
    return matches[0]


def review_membership(rows, require_review=False):
    chapters, original_pages = lineage_rows()
    membership = {}
    pending = []
    for chapter_row in chapters:
        state = delta_state(rows, chapter_row, original_pages)
        path = delta_path(state["chapter"])
        source = path.read_text(encoding="utf-8")
        status = marker(source, "status", path)
        expected = {
            "formal_candidate": REVIEWED_FORMAL_CANDIDATE,
            "formal_predecessor": REVIEWED_FORMAL_PREDECESSOR,
            "formal_equivalence": FORMAL_INPUT_EQUIVALENCE,
            "current": " ".join(state["current"]),
            "original_digest": state["original_digest"],
            "current_digest": state["current_digest"],
            "unchanged": " ".join(state["unchanged"]),
            "changed": " ".join(state["changed"]),
            "retired": " ".join(state["retired"]),
            "added": " ".join(state["added"]),
        }
        for name, value in expected.items():
            require(marker(source, name, path) == value,
                    f"{path}: stale {name} lineage")
        if status == "PENDING":
            pending.append(state["chapter"])
        for name in state["current"]:
            require(name not in membership, f"{path}: duplicate current coverage for {name}")
            membership[name] = (
                chapter_row["archive_file"],
                path.relative_to(ROOT).as_posix(),
                status,
            )
    require(membership.keys() == rows.keys(),
            f"Missing current review coverage for {sorted(rows.keys() - membership.keys())}")
    if require_review:
        require(not pending, f"Independent delta review pending for {pending}")
    return membership, pending


def write_delta(rows):
    chapters, original_pages = lineage_rows()
    DELTA_REVIEW.mkdir(parents=True, exist_ok=True)
    expected = set()
    for chapter_row in chapters:
        state = delta_state(rows, chapter_row, original_pages)
        path = delta_path(state["chapter"])
        path.write_text(render_delta(state), encoding="utf-8")
        expected.add(path)
    actual = set(DELTA_REVIEW.glob("*.md"))
    require(actual == expected, f"unexpected delta review files: {sorted(actual - expected)}")


def load_current_rows():
    with (READER / "inventory.tsv").open(encoding="utf-8") as source:
        return {row["mnemonic"]: row for row in csv.DictReader(source, delimiter="\t")}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write-original", action="store_true")
    mode.add_argument("--verify-original-git", action="store_true")
    mode.add_argument("--verify-formal-inputs", action="store_true")
    mode.add_argument("--write-delta", action="store_true")
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--require-review", action="store_true")
    args = parser.parse_args()
    try:
        if args.write_original:
            write_original_lineage()
        elif args.verify_original_git:
            verify_original_git()
        elif args.verify_formal_inputs:
            verify_formal_inputs()
        elif args.write_delta:
            write_delta(load_current_rows())
        else:
            _, pending = review_membership(
                load_current_rows(), require_review=args.require_review)
            print("Reader delta review:", "complete" if not pending
                  else "pending " + ", ".join(pending))
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        raise SystemExit(str(error)) from error


if __name__ == "__main__":
    main()
