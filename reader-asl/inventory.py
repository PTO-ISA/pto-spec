#!/usr/bin/env python3
"""Build or check the Stage 0 Reader ASL mnemonic inventory."""

import argparse
import csv
import io
import json
import subprocess
from collections import Counter, defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
BASELINE = "da417d26816aaeaf859e68fa0df68ef1a43fefcb"
CATALOGS = {
    "scalar": ("scalar-forms", "forms", "status", "accepted"),
    "block": ("command-forms", "forms", "status", "accepted"),
    "tile": ("tile-operations", "operations", "disposition", "accepted-direct-operation"),
}
BLOCKED = {
    "PTO-TILE-TADD": "TADD-FP-FORMATS",
    "PTO-TILE-TCVT": "TCVT-DEFAULT-ROUNDING;TCVT-CUBE-LB2",
    "PTO-TILE-TLOAD": "TLOAD-SHARED-COL",
}
BLOCK_ALIASES = {"BSTART.VEC", "BSTART.SFU"}
EXCLUDED_BLOCK = {"XB", "ERCOV", "ESAVE"}
FIELDS = (
    "baseline_commit", "surface", "classification", "mnemonic", "id",
    "authoring_family", "owner", "encoding_kind", "encoding_ids",
    "scoped_encoding_ids", "dispatch_binding", "stage0_status", "finding", "reader_file",
)


def name_of(record):
    return record["name"] if "name" in record else record["mnemonic"]


def owners(surface):
    result = {}
    for path in sorted((ROOT / "asl" / surface).rglob("*.asl")):
        with path.open(encoding="utf-8") as source:
            for line in source:
                if not line.startswith("// PTO-INSTRUCTION: "):
                    continue
                owner = json.loads(line.removeprefix("// PTO-INSTRUCTION: "))
                name = owner["mnemonic"]
                if name in result or owner["surface"] != surface:
                    raise ValueError(f"{path}: duplicate or misplaced mnemonic {name}")
                result[name] = (path.relative_to(ROOT), owner)
    return result


def scoped_by_base(catalog):
    scoped = defaultdict(list)
    for row in catalog.get("scoped_forms", []):
        scoped[row["base_form_id"]].append(row)
    return scoped


def ids(forms):
    return " ".join(sorted(row["form_id"] for row in forms))


def render_inventory():
    counts = Counter()
    encoding_ids = set()
    instruction_ids = set()
    output = io.StringIO()
    writer = csv.DictWriter(output, FIELDS, delimiter="\t", lineterminator="\n")
    writer.writeheader()
    for surface, (file, key, status_key, accepted) in CATALOGS.items():
        catalog = json.loads((ROOT / "spec" / "catalog" / f"{file}.json").read_text())
        by_name = defaultdict(list)
        scoped = scoped_by_base(catalog)
        for row in catalog[key]:
            by_name[name_of(row)].append(row)
        source = owners(surface)
        aliases = {
            name for name, (_, owner) in source.items()
            if owner["contract"]["encoding_class"] == "encoding-alias"
        }
        excluded = {
            name for name, forms in by_name.items()
            if all(form[status_key] != accepted for form in forms)
        }
        expected_aliases = BLOCK_ALIASES if surface == "block" else set()
        expected_excluded = EXCLUDED_BLOCK if surface == "block" else set()
        if (set(source) != set(by_name) | aliases or set(by_name) & aliases
                or aliases != expected_aliases or excluded != expected_excluded):
            raise ValueError(f"{surface}: owner/catalog/alias/reservation sets disagree")
        for name in sorted(source, key=lambda name: (source[name][1]["classification"], name)):
            owner_path, owner = source[name]
            forms = [form for form in by_name[name] if form[status_key] == accepted]
            if name in excluded:
                continue
            if len(forms) != len(by_name[name]):
                raise ValueError(f"{name}: mixed dispositions require explicit review")
            instruction_id = owner["id"]
            if instruction_id in instruction_ids:
                raise ValueError(f"duplicate instruction ID {instruction_id}")
            instruction_ids.add(instruction_id)
            classification = "/".join(owner["classification"])
            if owner_path != Path("asl", surface, classification, f"{name}.asl"):
                raise ValueError(f"{name}: owner path and metadata disagree")
            binding = " ".join(sorted({form["semantic_handler"] for form in forms}))
            scoped_forms = []
            if name in aliases:
                family = "Bundle Start Engine Alias"
                kind = "encoding-alias"
                encodings = "BSTART.TEPL"
                binding = "ExecuteBundleStart"
            elif surface == "tile":
                if len(forms) != 1:
                    raise ValueError(f"{name}: expected exactly one assigned selector")
                form = forms[0]
                family = f'{form["engine"]}/{classification.split("/")[0]}'
                kind = "bundle-selector"
                code = form["function"]
                if form["family"] == "TEPL":
                    code |= form["mode"] << 5
                    if code != int(form["selector"], 0):
                        raise ValueError(f"{name}: TEPL selector disagrees with Mode and Function")
                selector = f"0x{code:03X}"
                selector_id = f'{form["family"]}/{selector}'
                encodings = f'{form["command_mnemonic"]}/{selector_id}'
                if selector_id in encoding_ids:
                    raise ValueError(f"duplicate Tile selector {selector_id}")
                encoding_ids.add(selector_id)
            else:
                family_key = "semantic_family" if surface == "scalar" else "semantic_group"
                family = " ".join(sorted({form[family_key] for form in forms}))
                kind = " ".join(sorted({form["encoding_kind"] for form in forms}))
                encodings = ids(forms)
                for form in forms:
                    variants = scoped.pop(form["form_id"], [])
                    if variants and (
                        len(variants) != 3
                        or {v["scope"] for v in variants} != {"Private", "IntraCore", "InterCore"}
                        or any(v["status"] != accepted or v["mnemonic"] != name
                               or v["inner_length_bits"] != form["length_bits"]
                               or v["semantic_handler"] != form["semantic_handler"] for v in variants)
                    ):
                        raise ValueError(f"{name}: scoped forms disagree with the base form")
                    scoped_forms.extend(variants)
                for form in forms + scoped_forms:
                    if form["form_id"] in encoding_ids:
                        raise ValueError(f"duplicate form ID {form['form_id']}")
                    encoding_ids.add(form["form_id"])
            finding = BLOCKED.get(instruction_id, "")
            writer.writerow(dict(
                baseline_commit=BASELINE, surface=surface, classification=classification,
                mnemonic=name, id=instruction_id, authoring_family=family,
                owner=owner_path.as_posix(),
                reader_file=f"reader-asl/{surface}/{classification}/{name}.md",
                encoding_kind=kind, encoding_ids=encodings,
                scoped_encoding_ids=ids(scoped_forms), dispatch_binding=binding,
                stage0_status="BLOCKED" if finding else "", finding=finding,
            ))
            counts[surface] += 1
            counts["blocked"] += bool(finding)
        if scoped:
            raise ValueError(f"{surface}: scoped forms with no active base: {sorted(scoped)}")
    if counts != {"scalar": 468, "block": 76, "tile": 119, "blocked": 3}:
        raise ValueError(f"unexpected inventory totals {dict(counts)}")
    return output.getvalue(), counts


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--check-current", action="store_true",
                      help="compare current owner and catalog inventory with the pinned rows")
    mode.add_argument("--write", action="store_true")
    args = parser.parse_args()
    if not args.check_current:
        subprocess.run(
            ["git", "diff", "--quiet", BASELINE, "--", "asl", "spec/catalog",
             "scripts/project_asl_catalogs.py", "scripts/generate-asl-decoders"],
            cwd=ROOT, check=True,
        )
    projection, counts = render_inventory()
    target = ROOT / "reader-asl" / "inventory.tsv"
    if args.write:
        target.write_text(projection, encoding="utf-8")
    elif target.read_text(encoding="utf-8") != projection:
        raise SystemExit(f"{target}: differs from the pinned inventory")
    print(f"{sum(counts[s] for s in CATALOGS)} mnemonics, {counts['blocked']} blocked at Stage 0")


if __name__ == "__main__":
    main()
