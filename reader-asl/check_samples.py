#!/usr/bin/env python3
"""Check the Stage 1 samples and selected Stage 2 chapters."""

import argparse
import csv
import json
import re
from collections import Counter
from pathlib import Path


READER = Path(__file__).resolve().parent
ROOT = READER.parent
SAMPLES = {
    "scalar": (
        "ADD", "ADDW", "SLL", "CMP.EQ", "SETC.EQ", "ADDTPC", "SETRET", "FABS", "FADD",
        "FCVT", "LD", "SD", "HL.LDP", "HL.LDI.PO", "SWAPW", "CASW",
    ),
    "block": ("B.DIM", "B.DATR", "BSTART.VEC", "B.SUBVIEW"),
    "tile": (
        "TABS", "TADD", "TCVT", "TROWMAX", "TROWEXPAND", "TLOAD", "TSTORE",
        "TMATMUL",
    ),
}
BUILTINS = {"UInt", "SInt", "SignExtend", "ZeroExtend", "LSL", "LSR", "ASR", "Zeros", "NOT"}
SECTIONS = ("Decode", "Operation", "Internal reconciliation")
READER_PAGE_HEADER = re.compile(
    r"\A---\nid: (\S+)\nbaseline_commit: ([0-9a-f]{40})\n"
    r"status: (RECONCILED|DRAFT|BLOCKED)\n"
    r"(?:reconciliation_commit: ([0-9a-f]{40})\n)?---\n"
)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def catalog_fields(row, path):
    owner = json.loads(path.read_text().splitlines()[0].split(": ", 1)[1])
    if row["mnemonic"] in {"BSTART.VEC", "BSTART.SFU"}:
        carrier = path.with_name("BSTART.TEPL.asl")
        owner = json.loads(carrier.read_text().splitlines()[0].split(": ", 1)[1])
    return {
        f["name"] for record in owner["catalog_records"] for f in record.get("fields", ())
    }


def check_links(path):
    for target, anchor in re.findall(r"\]\(([^)#]+)(?:#([^)]*))?\)", path.read_text()):
        linked = path.parent / target
        require(linked.is_file(), f"{path}: missing link target {target}")
        if linked.name == "SHARED_PRIMITIVES.md" and anchor.startswith("primitive-"):
            require(f'<a id="{anchor}"></a>' in linked.read_text(),
                    f"{path}: unknown primitive anchor {anchor}")


def primitive_signatures(registry):
    """Read declared signatures without treating prose examples as definitions."""
    return re.findall(r"^- `([^`\n]+)`$", registry, re.M)


def check_sample(path, row, helpers):
    source = path.read_text(encoding="utf-8")
    require(all(line == line.rstrip() for line in source.splitlines()) and source.endswith("\n"),
            f"{path}: trailing whitespace or missing final newline")
    header = READER_PAGE_HEADER.match(source)
    require(header and header.groups()[:2] == (row["id"], row["baseline_commit"]),
            f"{path}: header does not match inventory")
    require(tuple(re.findall(r"^## (.*)$", source, re.M)) == SECTIONS,
            f"{path}: expected one of each Reader section")
    decode, operation, internal = re.split(r"^## (?:Decode|Operation|Internal reconciliation)\n",
                                           source, flags=re.M)[1:]
    require("<!-- NOT FOR MANUAL -->" in internal and "Mnemonic owner" in internal,
            f"{path}: missing internal source inventory")
    if row["stage0_status"] == "BLOCKED" and header[3] != "BLOCKED":
        findings = row["finding"].split(";")
        require(all(f"**{finding}.**" in internal for finding in findings),
                f"{path}: missing recorded dispositions for Stage 0 blockers {findings}")
    for section in (decode, operation):
        require(re.search(r"```asl\n.+?\n```", section, re.S), f"{path}: missing ASL fragment")
    fragments = "\n".join(re.findall(r"```asl\n(.*?)\n```", decode + operation, re.S))
    code = re.sub(r"//[^\n]*", "", fragments)
    calls = set(re.findall(r"\b([A-Z][A-Za-z0-9_]*)\s*\(", code))
    require(not calls - helpers - BUILTINS, f"{path}: unknown calls {calls - helpers - BUILTINS}")
    delegated_core = (
        r"\b(?:Execute\w*|InstructionContract\w*|\w*Handler\w*|switch)\s*(?:\(|\{)"
        r"|\breturn\s+\w*(?:Operation|Handler)_\w+"
    )
    require(not re.search(delegated_core, code, re.I),
            f"{path}: executable dispatcher, enum return or foreign switch in Reader ASL")
    direct_write = r"\b(?:TPC|Reg5\[[^\n]+?\])\s*=(?!=)"
    effects = BLOCK_HEADER_EFFECTS.get(row["mnemonic"], ()) or SYS_EFFECTS.get(row["mnemonic"], ())
    require(re.search(r"\b(let|var|if|for)\b|" + direct_write, operation)
            or any(re.search(effect, operation) for effect in effects),
            f"{path}: missing visible dataflow or architectural effect")
    if row["mnemonic"] == "ACRE":
        check_acre_operation(path, operation)
    for field in catalog_fields(row, ROOT / row["owner"]):
        require(re.search(rf"\b{re.escape(field)}\b", decode),
                f"{path}: encoded field {field} is unaccounted for")
    if row["scoped_encoding_ids"]:
        require("let scope = Private;" in decode and "case Shareability of" in decode,
                f"{path}: scoped and ordinary forms must both identify scope")
        scoped = decode.split("case Shareability of", 1)[1].split("end;", 1)[0]
        scope_map = dict(re.findall(r"when '([01]{2})' => scope = (\w+);", scoped))
        require(scope_map == {"00": "Private", "01": "IntraCore", "10": "InterCore"},
                f"{path}: scoped selector mapping changed")
    check_links(path)
    return header[3]


def check_acre_operation(path, operation):
    code = re.sub(r"//[^\n]*", "", operation)
    required = (
        r"\bRaiseTrap\(Fault_ExecutionStateCheck,",
        r"\bRecoveryContext\[ring\]\s*=",
        r"\bCommitBlock\(",
        r"\bRestoreRecoveryContext\(",
        r"\bArchitectureRequestEpoch\s*=",
    )
    require(all(re.search(pattern, code) for pattern in required),
            f"{path}: ACRE must retain validation trap, recovery preservation, "
            "commit, restore, and request publication")


def check_selector_tables(rows):
    def operation(name):
        text = (ROOT / rows[name]["reader_file"]).read_text()
        return text.split("## Operation", 1)[1].split("## Internal reconciliation", 1)[0]

    expected_alu = dict(zip(
        ("00", "01", "10", "11"),
        ("SignExtend{PTO_XLEN}(right[31:0])", "ZeroExtend{PTO_XLEN}(right[31:0])",
         "Zeros{PTO_XLEN} - right", "right"), strict=True))
    expected_agu = dict(zip(
        ("00", "01", "10"),
        ("right", "SignExtend{PTO_XLEN}(right[31:0])", "ZeroExtend{PTO_XLEN}(right[31:0])"),
        strict=True))
    for name in ("ADD", "ADDW", "LD", "SD", "HL.LDP"):
        agu = name in ("LD", "SD", "HL.LDP")
        binding = "offset" if agu else "operand"
        actual = dict(re.findall(rf"when '([01]{{2}})' => {binding} = ([^;]+);", operation(name)))
        require(actual == (expected_agu if agu else expected_alu),
                f"{name}: right modifier selector mapping changed")
    require("UInt(right[5:0])" in operation("SLL"), "SLL: shift-width binding changed")
    require("left[31:0] + shifted[31:0]" in operation("ADDW")
            and "SignExtend{PTO_XLEN}(result)" in operation("ADDW"),
            "ADDW: word addition or sign-extension rule changed")


def check_integer_reference():
    """Evaluate selected boundaries independently of the Reader interpreter."""
    mask64 = (1 << 64) - 1
    mask32 = (1 << 32) - 1

    def signed(value, width):
        low = value & ((1 << width) - 1)
        return low - (1 << width) if low >> (width - 1) else low

    def add(left, right, selector, shift, width):
        modified = (signed(right, 32), right & mask32, -right, right)[selector]
        total = left + (modified << shift)
        if width == 32:
            return signed(total, 32) & mask64
        return total & mask64

    cases = (
        (0, 0, 3, 0, 64, 0),
        (mask64, 1, 3, 0, 64, 0),
        (0, 0x80000000, 0, 0, 64, 0xFFFFFFFF80000000),
        (0, 0x80000000, 1, 0, 64, 0x80000000),
        (0, 1 << 63, 2, 0, 64, 1 << 63),
        (5, 1, 2, 1, 64, 3),
        (1, 1, 3, 31, 64, 0x80000001),
        (0x7fffffff, 1, 3, 0, 32, 0xFFFFFFFF80000000),
        (0, mask64, 1, 31, 32, 0xFFFFFFFF80000000),
    )
    for *inputs, expected in cases:
        require(add(*inputs) == expected, f"ADD or ADDW reference case {inputs}")
    shifts = ((1, 64, 1), (1, 63, 1 << 63), (mask64, 1, mask64 - 1),
              (3, mask64, 1 << 63), (0, mask64, 0))
    for left, right, expected in shifts:
        require((left << (right & 63)) & mask64 == expected, "SLL reference case")
    return len(cases) + len(shifts)


def reader_code_sections(path):
    source = path.read_text(encoding="utf-8")
    before_internal = source.split("## Internal reconciliation", 1)[0]
    decode, operation = before_internal.split("## Decode", 1)[1].split("## Operation", 1)
    snippets = []
    for section in (decode, operation):
        fenced = re.findall(r"```asl\n(.*?)\n```", section, re.S)
        # Variant tables may bind constants in inline ASL declarations.
        inline = re.findall(r"`(let [a-z][a-z_0-9]* = [^`]+;)`", section)
        snippets.append(re.sub(r"//[^\n]*|'[^']*'", "", "\n".join(fenced + inline)))
    return snippets


def check_local_bindings(path, row, fields):
    decode, operation = reader_code_sections(path)
    code = decode + operation
    leaked = {field for field in fields
              if re.search(rf"(?<![\w.]){re.escape(field)}(?!\w)", operation)}
    require(not leaked, f"{path}: encoded fields used directly in Operation {sorted(leaked)}")
    locals_ = set(re.findall(r"\b(?:let|var|for) ([a-z][a-z_0-9]*)\b", code))
    for declaration in re.findall(r"\b(?:let|var|for)\s*\(([^)]+)\)", code):
        locals_.update(re.findall(r"\b[a-z][a-z_0-9]*\b", declaration))
    keywords = set(
        "as bit bits boolean case do downto else elsif end for if in integer let of "
        "otherwise return then to var when while".split()
    )
    # Record constructor labels name fields, not local variables. Leave
    # their value expressions in the scan.
    without_record_labels = re.sub(
        r"\b[A-Z][A-Za-z0-9_]*\s*\{([^{}]*)\}",
        lambda match: re.sub(r"\b[a-z][a-z_0-9]*\s*=(?!=)", "", match[1]),
        code,
    )
    names = set(re.findall(r"\b[a-z][a-z_0-9]*\b", without_record_labels))
    # Struct members are checked by the registered context documentation.
    members = set(re.findall(r"\.([a-z][a-z_0-9]*)\b", code))
    carrier = {"Shareability", "InnerLength"} if row["scoped_encoding_ids"] else set()
    unexpected = names - locals_ - keywords - fields - members - carrier
    require(not unexpected, f"{path}: unbound local names {sorted(unexpected)}")
    return operation


def check_scalar_effects(path, row, fields, operation):
    binding = row["dispatch_binding"]
    has = lambda pattern: re.search(pattern, operation)
    writes = re.findall(r"\bReg5\[[^\n]+?\]\s*=(?!=)", operation)
    target = r"\bSetCommitTarget\([^,]+, TRUE\);"
    if row["mnemonic"] == "C.SETC.TGT":
        require(has(target), f"{path}: missing once-only commit target effect")
    elif binding == "SetReturnAddress":
        require(has(r"GPR\[10\]\s*=") and has(r"\bReturnAddress\s*="),
                f"{path}: missing a required return address write")
    elif binding in {"JumpRelative", "JumpRegister"}:
        require(has(r"\bTPC\s*=(?!=)"), f"{path}: missing architectural transfer")
    elif binding in {"ExecuteSetCommit", "ExecuteSetCommitLogical"}:
        require(has(r"\bSetCommitCondition\("), f"{path}: missing commit condition effect")
    elif row["classification"] == "alu":
        count = 2 if {"RegDst0", "RegDst1"} <= fields else 1
        require(len(writes) == count, f"{path}: expected {count} Reader Reg5 writes")
    elif row["classification"] == "fsu":
        require(len(writes) == 1, f"{path}: missing floating destination write")
        if row["mnemonic"] != "FABS":
            require(has(r"\bRaiseFPFlags\("), f"{path}: missing numeric status effect")
    elif binding == "ScalarPrefetch":
        emits_address = row["mnemonic"] in {"HL.PRF.A", "HL.PRFI.UA"}
        require(len(writes) == int(emits_address),
                f"{path}: prefetch address publication does not match its form")
    elif {"RegDst0", "RegDst1"} <= fields:
        require(len(writes) == 2, f"{path}: missing an ordered destination write")
    elif "RegDst" in fields or binding in {"ExecuteCompare", "ExecuteCompareLogical",
                                          "ExecuteScalarLoad", "LoadReserved", "StoreConditional"}:
        require(len(writes) == 1, f"{path}: missing scalar destination write")

    if binding in {"AtomicReadModifyWrite", "CompareAndSwap"}:
        require(all(has(rf"\b{name}\(") for name in ("ProbeAtomic", "BeginAtomic", "EndAtomic")),
                f"{path}: missing a checked RMW phase")
    if binding == "ExecuteScalarLoadPair":
        phases = (
            r"ProbeMem\(", r"ProbeMem\(",
            r"ReadMemValue\(access0\)", r"ReadMemValue\(access1\)",
            r"RecordMemRead\(access0, first\)",
            r"RecordMemRead\(access1, second\)", r"Reg5\[d0\]\s*=", r"Reg5\[d1\]\s*=",
        )
        access_effects = re.findall(r"\b(?:MemRead|ReadMemValue|RecordMemRead)\(", operation)
        require(len(access_effects) == 4 and re.search(r".*?".join(phases), operation, re.S),
                f"{path}: paired load must probe, sample, record and write in order")
    elif binding in {"ExecuteScalarLoad", "ExecuteScalarStore", "ExecuteScalarStorePair"}:
        action = "MemRead" if "Load" in binding else "MemWrite"
        require(has(r"\bProbeMem\(") and has(rf"\b{action}\("),
                f"{path}: missing memory access")


def check_scalar_chapter(classification, rows, helpers):
    chapter = [r for r in rows.values()
               if r["surface"] == "scalar" and r["classification"] == classification]
    expected = {ROOT / r["reader_file"] for r in chapter}
    actual = set((READER / "scalar" / classification).rglob("*.md"))
    require(actual == expected,
            f"{classification}: missing {sorted(expected - actual)}, unexpected {sorted(actual - expected)}")
    counts = Counter()
    for row in chapter:
        path = ROOT / row["reader_file"]
        status = check_sample(path, row, helpers)
        counts[status] += 1
        fields = catalog_fields(row, ROOT / row["owner"])
        operation = check_local_bindings(path, row, fields)
        if status == "RECONCILED":
            check_scalar_effects(path, row, fields, operation)
    return counts


BLOCK_HEADER_EFFECTS = {
    "B.CATR": (r"SetControlAttributes\(",),
    "B.DATR": (r"SetDataAttributes\(",),
    "B.DIM": (r"LB\[d\]\s*=",),
    "B.FPATR": (r"SetFixedPointAttributes\(",),
    "C.B.DIMI": (r"LB\[d\]\s*=",),
    "B.ASSEMBLE": (r"BindAssemble\(",),
    "B.IOR": (r"BindScalarIO\(",),
    "B.IOS": (r"AppendSharedBinding\(", r"OpenRangeGroup\("),
    "B.IOT": (r"AppendLocalBinding\(", r"OpenRangeGroup\("),
    "B.SUBVIEW": (r"BindSubview\(",),
}

SYS_EFFECTS = {
    **{mnemonic: (r"RecordMaintenance\(",)
       for mnemonic in ("DC.IALL", "IC.IALL", "TLB.IALL")},
    **{mnemonic: (r"RaiseTrap\(Fault_SoftwareBreakpoint,",)
       for mnemonic in ("C.EBREAK", "EBREAK")},
    "ISB": (r"ReservationValid\s*=", r"InstructionCacheEpoch\s*="),
}


def check_block_header_ranges(rows, helpers):
    sections = ("attributes", "operands")
    chapter = {r["mnemonic"]: r for r in rows.values()
               if r["surface"] == "block" and r["classification"] in sections}
    require(chapter.keys() == BLOCK_HEADER_EFFECTS.keys(),
            "Block header and ranges mnemonic effects do not match inventory")
    expected = {ROOT / r["reader_file"] for r in chapter.values()}
    actual = {path for section in sections
              for path in (READER / "block" / section).rglob("*.md")}
    require(actual == expected,
            f"Block header and ranges: missing {sorted(expected - actual)}, "
            f"unexpected {sorted(actual - expected)}")
    counts = Counter()
    for mnemonic, row in chapter.items():
        path = ROOT / row["reader_file"]
        status = check_sample(path, row, helpers)
        counts[status] += 1
        fields = catalog_fields(row, ROOT / row["owner"])
        operation = check_local_bindings(path, row, fields)
        for effect in BLOCK_HEADER_EFFECTS[mnemonic]:
            require(re.search(effect, operation), f"{path}: missing header effect {effect}")
    return counts


TILE_ARITHMETIC_CLASSES = (
    "elementwise-tile-tile/arithmetic",
    "elementwise-tile-tile/format-conversion",
    "elementwise-tile-tile/logical",
    "elementwise-tile-tile/transcendental",
    "tile-scalar-and-immediate/arithmetic",
    "tile-scalar-and-immediate/logical",
)


def check_tepl_selector(path, row, decode):
    selector = re.search(r"BSTART\.(VEC|SFU) selects TEPL Mode (\d+) Function (\d+)", decode)
    require(selector is not None, f"{path}: missing TEPL selector")
    engine, mode, function = selector.groups()
    require(0 <= int(mode) <= 3 and 0 <= int(function) <= 31,
            f"{path}: TEPL selector fields are out of range")
    code = (int(mode) << 5) | int(function)
    require(engine == row["authoring_family"].split("/")[0] and
            f"BSTART.TEPL/TEPL/0x{code:03X}" == row["encoding_ids"],
            f"{path}: TEPL selector or engine changed")


def check_tile_value_page(path, row):
    decode = path.read_text().split("## Decode", 1)[1].split("## Operation", 1)[0]
    check_tepl_selector(path, row, decode)
    operation = check_local_bindings(path, row, set())
    require(re.search(r"^\s*if !participate then return; end;", operation),
            f"{path}: missing leading zero-participation guard")
    require(re.search(r"\bPublishTile(?:Group)?\(", operation),
            f"{path}: missing Tile publication")
    return operation


def check_tile_arithmetic_conversion(rows, helpers):
    chapter = [r for r in rows.values() if r["surface"] == "tile"
               and r["classification"] in TILE_ARITHMETIC_CLASSES and r["mnemonic"] != "TLEA"]
    expected = {ROOT / r["reader_file"] for r in chapter}
    actual = {path for section in TILE_ARITHMETIC_CLASSES
              for path in (READER / "tile" / section).rglob("*.md") if path.stem != "TLEA"}
    require(actual == expected,
            f"Tile arithmetic and conversion: missing {sorted(expected - actual)}, "
            f"unexpected {sorted(actual - expected)}")
    counts = Counter()
    for row in chapter:
        path = ROOT / row["reader_file"]
        status = check_sample(path, row, helpers)
        counts[status] += 1
        operation = check_tile_value_page(path, row)
        require(re.search(r"\bActive\(", operation) and re.search(r"\bInactive\(", operation),
                f"{path}: missing explicit ExecutionMask branch")
        if row["mnemonic"] in {"TCMP", "TCMPS"}:
            require(re.search(r"\bGPR\[[^\n]+?\]\s*=(?!=)", operation),
                    f"{path}: missing predicate GPR publication")
    return counts


def check_tile_reduction_broadcast(rows, helpers):
    chapter = [r for r in rows.values() if r["surface"] == "tile"
               and (r["classification"].startswith("reduce-and-expand/")
                    or r["mnemonic"] == "TEXPANDS")]
    expected = {ROOT / r["reader_file"] for r in chapter}
    actual = set((READER / "tile" / "reduce-and-expand").rglob("*.md"))
    fill = ROOT / rows["TEXPANDS"]["reader_file"]
    if fill.is_file():
        actual.add(fill)
    require(actual == expected,
            f"Tile reduction and broadcast: missing {sorted(expected - actual)}, "
            f"unexpected {sorted(actual - expected)}")
    counts = Counter()
    for row in chapter:
        path = ROOT / row["reader_file"]
        counts[check_sample(path, row, helpers)] += 1
        operation = check_tile_value_page(path, row)
        predicated = row["dispatch_binding"] != "ExecuteTileReduction"
        require(bool(re.search(r"\bActive\(", operation)) == predicated and
                bool(re.search(r"\bInactive\(", operation)) == predicated,
                f"{path}: unexpected ExecutionMask branch")
        if not predicated:
            row_scan = row["classification"] == "reduce-and-expand/row-reduction"
            destination = r"row,\s*0" if row_scan else r"0,\s*col"
            require(re.search(rf"\bPutElem\(result,\s*{destination},", operation),
                    f"{path}: missing axis-specific result coordinate")
        elif row["mnemonic"] != "TEXPANDS":
            active = re.search(r"\bActive\(", operation)
            payload = re.search(r"\bElem\(", operation)
            require(payload and active.start() < payload.start(),
                    f"{path}: broadcast needs a payload read after the ExecutionMask check")
    return counts


def check_tile_memory(rows, helpers):
    chapter = [r for r in rows.values() if r["surface"] == "tile"
               and r["classification"].startswith("memory-and-data-movement/")]
    expected = {ROOT / row["reader_file"] for row in chapter}
    actual = set((READER / "tile" / "memory-and-data-movement").rglob("*.md"))
    require(actual == expected,
            f"Tile memory: missing {sorted(expected - actual)}, "
            f"unexpected {sorted(actual - expected)}")
    counts = Counter()
    for row in chapter:
        path = ROOT / row["reader_file"]
        counts[check_sample(path, row, helpers)] += 1
        decode = path.read_text().split("## Decode", 1)[1].split("## Operation", 1)[0]
        command, engine, code = row["encoding_ids"].split("/")
        selector = re.search(rf"{re.escape(command)} selects TLSU Function (\d+)\b", decode)
        require(selector and engine == "TLSU" and int(selector[1]) == int(code, 16),
                f"{path}: TLSU selector changed or missing")
        operation = check_local_bindings(path, row, set())
        mnemonic = row["mnemonic"]
        publishes = mnemonic.startswith("MGATHER") or mnemonic in {"TLOAD", "GMOV"}
        require(("PublishTile(" in operation) == publishes,
                f"{path}: Tile publication does not match the selected form")
        if row["classification"].endswith("/irregular"):
            require("Active(" in operation and "IndexedGeneratedRequest" in decode,
                    f"{path}: missing active coordinates or indexed request class")
            atomic = "_" in mnemonic and not mnemonic.endswith("_MASK")
            if atomic:
                phases = ("ProbeAtomic(", "IndexedLaneOrder(", "BeginAtomic(", "EndAtomic(")
            elif publishes:
                phases = ("ProbeMem(", "MemRead(", "PublishTile(")
            else:
                phases = ("ProbeMem(", "IndexedLaneOrder(", "MemWrite(")
            positions = [operation.find(phase) for phase in phases]
            require(min(positions) >= 0 and positions == sorted(positions),
                    f"{path}: missing or reordered indexed preflight and effects")
        elif mnemonic == "TPREFETCH":
            require(0 <= operation.find("ProbeMem(") < operation.find("RecordPrefetch("),
                    f"{path}: prefetch requires a checked footprint before events")
    return counts


def check_tile_cube(rows, helpers):
    chapter = [row for row in rows.values() if row["surface"] == "tile"
               and row["authoring_family"].startswith("CUBE/")]
    expected = {ROOT / row["reader_file"] for row in chapter}
    actual = set((READER / "tile" / "matrix-and-matrix-vector").rglob("*.md"))
    require(actual == expected,
            f"Tile Cube: missing {sorted(expected - actual)}, "
            f"unexpected {sorted(actual - expected)}")
    counts = Counter()
    for row in chapter:
        path = ROOT / row["reader_file"]
        counts[check_sample(path, row, helpers)] += 1
        decode = path.read_text().split("## Decode", 1)[1].split("## Operation", 1)[0]
        command, engine, code = row["encoding_ids"].split("/")
        selector = re.search(rf"{re.escape(command)} selects CUBE Function (\d+)\b", decode)
        require(selector and engine == "CUBE" and int(selector[1]) == int(code, 16),
                f"{path}: CUBE selector changed or missing")
        operation = check_local_bindings(path, row, set())
        require(re.search(r"\bfor\s+\w+\s*=.*?\bto\b", operation)
                and "Elem(" in operation and "PutElem(" in operation,
                f"{path}: missing visible contraction inputs or outputs")
        require("PublishTile(" in operation and "PublishTileGroup(" in operation,
                f"{path}: missing a raw or grouped result publication boundary")
        local_only = row["classification"].endswith("/matrix-vector")
        require(("SharedTile[" in operation) != local_only,
                f"{path}: Shared source access does not match the selected form")
        multiply = "let (product, -) = FPMul(FP32, RNE,"
        accumulate = "let (next_sum, -) = FPAdd(FP32, RNE, sum[31:0], product);"
        require(0 <= operation.find(multiply) < operation.find(accumulate),
                f"{path}: expected separate FP32 RNE product and sum with no flag capture")
        mnemonic = row["mnemonic"]
        scaled = "_MX" in mnemonic
        scales = re.findall(r"\bScaleMXOperand\(", operation)
        require(len(scales) == (2 if scaled else 0),
                f"{path}: exact scale application does not match the selected form")
        if scaled:
            require(all(f"inner DIVRM {side}_group), inner MOD {side}_group" in operation
                        for side in ("a", "b")),
                    f"{path}: missing per-side scale group or lane calculation")
        require(("MatrixBiasAdd(" in operation) == mnemonic.endswith("_BIAS"),
                f"{path}: Bias effect does not match the selected form")
        require(("MatrixScaleC(" in operation) == (not local_only and mnemonic.endswith("_ACC")),
                f"{path}: CScale effect does not match the selected form")
    return counts


def check_stage_2_full(rows, helpers):
    expected = {ROOT / row["reader_file"] for row in rows.values()}
    require(len(expected) == len(rows), "Stage 2 inventory repeats a Reader path")
    actual = {path for surface in ("scalar", "block", "tile")
              for path in (READER / surface).rglob("*.md")}
    require(actual == expected,
            f"Stage 2: missing {sorted(expected - actual)}, unexpected {sorted(actual - expected)}")
    counts = {}
    for row in rows.values():
        path = ROOT / row["reader_file"]
        status = check_sample(path, row, helpers)
        fields = catalog_fields(row, ROOT / row["owner"])
        check_local_bindings(path, row, fields)
        if row["surface"] == "tile" and "/TEPL/" in row["encoding_ids"]:
            decode = path.read_text().split("## Decode", 1)[1].split("## Operation", 1)[0]
            check_tepl_selector(path, row, decode)
        counts.setdefault(row["surface"], Counter())[status] += 1
    return counts


def check_alu_reference():
    """Check expected results at fixed-width ALU boundaries."""
    def low(value, width):
        return value & ((1 << width) - 1)

    def signed(value, width):
        value = low(value, width)
        return value - (1 << width) if value >= 1 << (width - 1) else value

    def divide(dividend, divisor, width, is_signed):
        interpret = signed if is_signed else low
        n, d = interpret(dividend, width), interpret(divisor, width)
        quotient = abs(n) // abs(d) if d else 0
        if (n < 0) != (d < 0):
            quotient = -quotient
        remainder = n - quotient * d
        return tuple(low(signed(value, width), 64) for value in (quotient, remainder))

    div_cases = (
        (-7, 3, 64, True, (0xfffffffffffffffe, 0xffffffffffffffff)),
        (7, -3, 64, True, (0xfffffffffffffffe, 1)),
        (-7, -3, 64, True, (2, 0xffffffffffffffff)),
        (0x8000000000000000, -1, 64, True, (0x8000000000000000, 0)),
        (0x80000000, -1, 32, True, (0xffffffff80000000, 0)),
        (0xffffffff, 1, 32, False, (0xffffffffffffffff, 0)),
        (0x100000001, 0x100000000, 32, False, (0, 1)),
        (0x2b, 0, 64, False, (0, 0x2b)),
        (0x8000000000000000, 0xffffffffffffffff, 64, False, (0, 0x8000000000000000)),
        (0x80000000, 0xffffffff, 32, False, (0, 0xffffffff80000000)),
    )
    for *inputs, expected in div_cases:
        require(divide(*inputs) == expected, f"Division reference case {inputs}")

    def field(value, start, width):
        return sum(((value >> ((start + bit) % 64)) & 1) << bit for bit in range(width))

    field_cases = (
        (0x8000000000000001, 63, 2, 3),
        (1, 1, 64, 0x8000000000000000),
        (0x7f00, 8, 8, 0x7f),
        (0xffffffffffffffff, 63, 1, 1),
    )
    for *inputs, expected in field_cases:
        require(field(*inputs) == expected, f"Bitfield reference case {inputs}")

    def concatenate(left, right, shift, width):
        joined = (low(left, width) << width) | low(right, width)
        shifted = joined >> shift
        halves = low(shifted, width), low(shifted >> width, width)
        return tuple(low(signed(value, width), 64) for value in halves)

    ccat_cases = (
        (0x8000000000000000, 1, 0, 64, (1, 0x8000000000000000)),
        (0x8000000000000000, 1, 127, 64, (1, 0)),
        (0x80000000, 1, 0, 32, (1, 0xffffffff80000000)),
        (0x80000000, 1, 63, 32, (1, 0)),
        (0x80000000, 1, 64, 32, (0, 0)),
        (0x80000000, 1, 127, 32, (0, 0)),
    )
    for *inputs, expected in ccat_cases:
        require(concatenate(*inputs) == expected, f"Concatenation reference case {inputs}")
    return len(div_cases) + len(field_cases) + len(ccat_cases)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--scalar-alu", action="store_true",
                        help="also check exact coverage of the Scalar ALU chapter")
    parser.add_argument("--scalar-chapters", action="store_true",
                        help="also check exact coverage of BRU, FSU, AGU and AMO")
    parser.add_argument("--block-header-ranges", action="store_true",
                        help="also check exact coverage of Block attributes and operands")
    parser.add_argument("--tile-arithmetic-conversion", action="store_true",
                        help="also check exact coverage of Tile arithmetic and conversion")
    parser.add_argument("--tile-reduction-broadcast", action="store_true",
                        help="also check exact coverage of Tile reduction and broadcast")
    parser.add_argument("--tile-memory", action="store_true",
                        help="also check exact coverage of Tile memory")
    parser.add_argument("--tile-cube", action="store_true",
                        help="also check exact coverage of the Tile Cube chapter")
    parser.add_argument("--stage-2-full", action="store_true",
                        help="check exact coverage and page structure across the Stage 2 inventory")
    args = parser.parse_args()
    with (READER / "inventory.tsv").open(encoding="utf-8") as source:
        rows = {r["mnemonic"]: r for r in csv.DictReader(source, delimiter="\t")}
    registry = (READER / "SHARED_PRIMITIVES.md").read_text()
    helpers = {
        signature.split("(", 1)[0]
        for signature in primitive_signatures(registry)
        if re.match(r"[A-Z][A-Za-z0-9_]*\(", signature)
    }
    counts = Counter()
    for surface, names in SAMPLES.items():
        expected = {ROOT / rows[name]["reader_file"] for name in names}
        missing = expected - set((READER / surface).rglob("*.md"))
        require(not missing, f"{surface}: missing Stage 1 samples {sorted(missing)}")
        for name in names:
            status = check_sample(ROOT / rows[name]["reader_file"], rows[name], helpers)
            counts[status] += 1
    check_links(READER / "SHARED_PRIMITIVES.md")
    check_selector_tables(rows)
    points = check_integer_reference()
    print(f"{sum(counts.values())} samples: {dict(sorted(counts.items()))}; "
          f"{points} integer reference points passed")

    if args.scalar_alu:
        counts = check_scalar_chapter("alu", rows, helpers)
        print(f"{sum(counts.values())} Scalar ALU pages: {dict(sorted(counts.items()))}; "
              f"{check_alu_reference()} chapter reference points passed")
    if args.scalar_chapters:
        check_links(READER / "STAGE_2_SCALAR_CHAPTERS.md")
        for classification in ("bru", "fsu", "agu", "amo"):
            counts = check_scalar_chapter(classification, rows, helpers)
            print(f"{sum(counts.values())} Scalar {classification.upper()} pages: "
                  f"{dict(sorted(counts.items()))}")

    if args.block_header_ranges:
        check_links(READER / "STAGE_2_BLOCK_HEADER_RANGES.md")
        counts = check_block_header_ranges(rows, helpers)
        print(f"{sum(counts.values())} Block header and ranges pages: "
              f"{dict(sorted(counts.items()))}")

    if args.tile_arithmetic_conversion:
        check_links(READER / "STAGE_2_TILE_ARITHMETIC_CONVERSION.md")
        counts = check_tile_arithmetic_conversion(rows, helpers)
        print(f"{sum(counts.values())} Tile arithmetic and conversion pages: "
              f"{dict(sorted(counts.items()))}")

    if args.tile_reduction_broadcast:
        check_links(READER / "STAGE_2_TILE_REDUCTION_BROADCAST.md")
        counts = check_tile_reduction_broadcast(rows, helpers)
        print(f"{sum(counts.values())} Tile reduction and broadcast pages: "
              f"{dict(sorted(counts.items()))}")

    if args.tile_memory:
        check_links(READER / "STAGE_2_TILE_MEMORY.md")
        counts = check_tile_memory(rows, helpers)
        print(f"{sum(counts.values())} Tile memory pages: {dict(sorted(counts.items()))}")

    if args.tile_cube:
        check_links(READER / "STAGE_2_TILE_CUBE.md")
        counts = check_tile_cube(rows, helpers)
        print(f"{sum(counts.values())} Tile Cube pages: {dict(sorted(counts.items()))}")

    if args.stage_2_full:
        check_links(READER / "STAGE_2.md")
        for surface, counts in check_stage_2_full(rows, helpers).items():
            print(f"{sum(counts.values())} Stage 2 {surface} pages: {dict(sorted(counts.items()))}")


if __name__ == "__main__":
    main()
