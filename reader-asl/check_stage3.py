#!/usr/bin/env python3
"""Check Reader fragment shape and shared-call arity without executing it."""

import argparse
import csv
import hashlib
import re
from collections import Counter, defaultdict

from check_samples import (
    READER, ROOT, check_links, check_stage_2_full, primitive_signatures, require,
)
from review_lineage import review_membership


TOKEN = re.compile(r"'[^'\n]*'|\w+|[^\s]", re.ASCII)
CONTROL = re.compile(r"(?m)(?:^|(?<=;))\s*(if|for|while|case|end)\b")
CLOSE = {"(": ")", "[": "]", "{": "}"}


def delimiters(tokens):
    """Map open token offsets to closing offsets."""
    stack = []
    pairs = {}
    for offset, token in enumerate(tokens):
        if token in CLOSE:
            stack.append(offset)
        elif token in CLOSE.values():
            if not stack or CLOSE[tokens[stack[-1]]] != token:
                raise ValueError(f"unmatched delimiter {token}")
            pairs[stack.pop()] = offset
    if stack:
        raise ValueError(f"unclosed delimiter {tokens[stack[-1]]}")
    return pairs


def arity(tokens, pairs, opening):
    closing = pairs[opening]
    cursor = opening + 1
    if cursor == closing:
        return 0
    count = 1
    while cursor < closing:
        if tokens[cursor] == ",":
            count += 1
        cursor = pairs.get(cursor, cursor) + 1
    return count


def registered_arities(registry):
    signatures = defaultdict(set)
    for span in primitive_signatures(registry):
        if not re.match(r"[A-Z][A-Za-z0-9_]*\(", span):
            continue
        tokens = TOKEN.findall(span)
        # Use the first call-shaped prefix. A signature may contain
        # result annotations using Reader notation such as ElemBits(t).
        depth = 0
        for end, token in enumerate(tokens[1:], 1):
            if token == "(":
                depth += 1
            elif token == ")":
                depth -= 1
                if depth == 0:
                    prefix = tokens[:end + 1]
                    signatures[tokens[0]].add(arity(prefix, delimiters(prefix), 1))
                    break
    return signatures


def check_primitive_index(registry):
    anchors = re.findall(r'^<a id="(primitive-[a-z0-9-]+)"></a>$', registry, re.M)
    require(len(anchors) == len(set(anchors)), "Duplicate shared primitive anchor")
    targets = set(anchors)
    for signature in primitive_signatures(registry):
        name = re.match(r"[A-Za-z][A-Za-z0-9_]*", signature)
        require(name and f"primitive-{name[0].lower()}" in targets,
                f"Missing anchor for shared primitive signature {signature}")
    links = set(re.findall(r"\]\(#(primitive-[a-z0-9-]+)\)", registry))
    require(links <= targets, f"Unknown primitive index links: {sorted(links - targets)}")
    return len(anchors)


def check_control_shape(code):
    """Match the fragment's statement blocks, leaving expressions to review."""
    stack = []
    for event in CONTROL.finditer(code):
        symbol = event[1]
        # Some declarations put their conditional expression after a newline.
        if symbol == "if" and code[:event.start(1)].rstrip().endswith("="):
            continue
        if symbol == "end":
            if not stack:
                raise ValueError("end without an open statement block")
            stack.pop()
        else:
            stack.append(symbol)
    if stack:
        raise ValueError(f"unclosed {stack[-1]} statement block")


def check_fragment(code, signatures):
    code = re.sub(r"//[^\n]*", "", code)
    tokens = TOKEN.findall(code)
    pairs = delimiters(tokens)
    check_control_shape(code)
    calls = 0
    for opening in pairs:
        if not opening or tokens[opening] != "(":
            continue
        name = tokens[opening - 1]
        if name not in signatures:
            continue
        supplied = arity(tokens, pairs, opening)
        if supplied not in signatures[name]:
            raise ValueError(f"{name} takes {sorted(signatures[name])} arguments, got {supplied}")
        calls += 1
    return calls


def review_digest(inputs):
    hashes = hashlib.sha256()
    for path in sorted(inputs):
        hashes.update(path.relative_to(ROOT).as_posix().encode() + b"\0")
        hashes.update(hashlib.sha256(path.read_bytes()).digest())
    return hashes.hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--require-review", action="store_true",
                        help="require exact mnemonic coverage in the independent chapter evidence")
    args = parser.parse_args()
    inventory = READER / "inventory.tsv"
    registry_path = READER / "SHARED_PRIMITIVES.md"
    with inventory.open(encoding="utf-8") as source:
        rows = {row["mnemonic"]: row for row in csv.DictReader(source, delimiter="\t")}
    registry = registry_path.read_text()
    check_links(registry_path)
    print(f"Shared primitive links: {check_primitive_index(registry)} stable anchors")
    signatures = registered_arities(registry)
    coverage = check_stage_2_full(rows, signatures.keys())
    print(f"Inventory and page checks: {sum(sum(counts.values()) for counts in coverage.values())} pages")
    fragments = 0
    calls = Counter()
    findings = []
    for row in rows.values():
        path = ROOT / row["reader_file"]
        source = path.read_text().split("## Internal reconciliation", 1)[0]
        for match in re.finditer(r"```asl\n(.*?)\n```", source, re.S):
            fragments += 1
            try:
                calls[row["surface"]] += check_fragment(match[1], signatures)
            except ValueError as error:
                line = source.count("\n", 0, match.start()) + 1
                findings.append(f"{path.relative_to(ROOT)}:{line}: {error}")
    print(f"Stage 3 shape and arity: {fragments} fragments; {sum(calls.values())} checked calls")
    require(not findings, "\n".join(findings))
    source_digest = review_digest(
        [inventory, registry_path, *(ROOT / row["reader_file"] for row in rows.values())])
    print("Reader source digest:", source_digest)
    for report in (READER / "STAGE_3.md", READER / "STAGE_4.md"):
        require(f"`{source_digest}`" in report.read_text(encoding="utf-8"),
                f"{report}: current Reader digest is stale")
    membership, pending = review_membership(rows, require_review=args.require_review)
    print(f"Original chapter lineage and current delta coverage: {len(membership)} mnemonics")
    if pending:
        print("Independent delta review pending:", ", ".join(pending))


if __name__ == "__main__":
    main()
