#!/usr/bin/env python3
"""Read ASL documentation regions with exact source boundaries."""

import re
from dataclasses import dataclass
from pathlib import Path


_MARKER = re.compile(r"^( *)// DOC-(BEGIN|END): ([a-z][a-z0-9-]*)$")
_SUBPROGRAM = re.compile(r"^(?:(?:pure|readonly|impdef) )?(func|accessor) ([A-Za-z_][A-Za-z0-9_]*)\b")


@dataclass(frozen=True)
class DocRegion:
    start: int
    end: int
    indent: str


def doc_regions(path: Path, lines: list[str]) -> dict[str, DocRegion]:
    regions: dict[str, DocRegion] = {}
    active: tuple[str, int, str] | None = None
    for index, line in enumerate(lines):
        marker = _MARKER.fullmatch(line)
        if marker is None:
            continue
        indent, boundary, name = marker.groups()
        if boundary == "BEGIN":
            if active is not None or name in regions:
                reason = "nested" if active is not None else "duplicate"
                raise ValueError(f"{path}:{index + 1}: {reason} documentation region {name}")
            active = (name, index + 1, indent)
        else:
            if active is None or (active[0], active[2]) != (name, indent):
                raise ValueError(f"{path}:{index + 1}: unmatched documentation end {name}")
            regions[name] = DocRegion(active[1], index, indent)
            active = None
    if active is not None:
        raise ValueError(f"{path}: unterminated documentation region {active[0]}")
    return regions


def execution_doc_function(
    path: Path, lines: list[str], regions: dict[str, DocRegion]
) -> str | None:
    """Return the function containing the two indented execution excerpts."""

    decode = regions.get("decode")
    operation = regions.get("operation")
    if not any(region and region.indent for region in (decode, operation)):
        return None

    error = f"{path}: indented Decode and Operation must be in one function body"
    if (
        decode is None or operation is None or not decode.indent
        or decode.indent != operation.indent or decode.end >= operation.start - 1
    ):
        raise ValueError(error)

    if not any(line.strip() for line in lines[decode.start:decode.end]) or not any(
        line.strip() and not line.lstrip().startswith("//")
        for line in lines[operation.start:operation.end]
    ):
        raise ValueError(f"{path}: empty execution excerpt")

    begin = next(
        (index for index in range(decode.start - 2, -1, -1) if lines[index] == "begin"),
        None,
    )
    if begin is None:
        raise ValueError(error)
    declaration = next(
        (match for line in reversed(lines[:begin]) if (match := _SUBPROGRAM.match(line))),
        None,
    )
    end = next(
        (index for index in range(begin + 1, len(lines)) if lines[index] == "end;"),
        None,
    )
    if declaration is None or declaration[1] != "func" or end is None or end <= operation.end:
        raise ValueError(error)
    return declaration[2]
