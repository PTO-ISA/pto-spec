#!/usr/bin/env python3
"""Fail-closed census of Local layout and cross-role relation contracts.

The census is intentionally built from two authoritative surfaces only:
PTO-INSTRUCTION/NDF metadata for the operation/form/role inventory and the
ASL legality/destination call graph for reachable predicates.  It does not
use generated documentation or a mnemonic-name success list as a substitute
for extraction.  The exact frozen baseline is represented by a complete,
immutable signature fixture and is cross-checked against the live baseline
inventory before it is used for candidate-only delta classification.
"""
from __future__ import annotations

import argparse
import bisect
import functools
import hashlib
import io
import json
from pathlib import Path
import re
import subprocess
import sys
from typing import Any, Iterable

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from scripts.instruction_symbols import contract_symbol  # noqa: E402
KNOWN_LAYOUTS = {
    "RowMajor", "CUBE_M16", "CUBE_M32", "CUBE_N8", "ColumnMajor", "ZN", "NZ",
}
ALLOWED_LAYOUTS = {"RowMajor", "CUBE_M16", "CUBE_M32"}
TLEA_ALLOWED_LAYOUTS = {"RowMajor", "CUBE_M32"}
LOCAL_CUBE_LAYOUTS = {"CUBE_M16", "CUBE_M32"}
BIAS_LOCAL_LAYOUTS = {"CUBE_N8"}
LAYOUT_RE = re.compile(r"\b(?:TileLayout_)?(RowMajor|CUBE_M16|CUBE_M32|CUBE_N8|ColumnMajor|ZN|NZ)\b")
# ``implementation`` and ``impdef`` are authoritative ASL function
# declarations too.  Omitting those bodies makes a bundle-only traversal
# appear to have unresolved profile/legality helpers.
FUNC_RE = re.compile(r"^\s*(?:(?:readonly|pure|implementation|impdef)\s+)*func\s+([A-Za-z_]\w*)\s*\(")
CALL_HEAD_RE = re.compile(r"\b([A-Za-z_]\w*)\s*\(")
# Every catalog source*/destination* field is a Tile role unless its own
# authoritative contract proves otherwise.  In particular, role prose may
# contain words such as predicate, mask, or index without ceasing to be a
# Tile.  The only current exclusion is TGPR2T's four ordered GPR planes.
RELATION_LAYOUT_RE = re.compile(r"\blayout\b", re.IGNORECASE)
BIAS_ML_RE = re.compile(
    r"Bias\s+uses\s+the\s+resolved\s+M\s+layout.*?matching\s+D\s+and\s+Local\s+A\s+when\s+present",
    re.IGNORECASE | re.DOTALL,
)
ALL_SELECTED_LAYOUT_RE = re.compile(
    r"all\s+(?:numeric\s+)?Local\s+operands\s+must\s+use\s+the\s+selected\s+layout",
    re.IGNORECASE,
)
EXACT_34 = (
    "TADD TAND TDIV TMAX TMIN TMUL TOR TREM TSHL TSHR TSUB TXOR "
    "TABS TEXP TLOG TNEG TNOT TRECIP TRELU TRSQRT TSQRT "
    "TADDS TANDS TDIVS TMAXS TMINS TMULS TORS TREMS TSHLS TSHRS TSUBS TXORS TFMA"
).split()
R4_PACK_UNPACK_OPERATIONS = {"TPACK", "TUNPACK"}
R4_ROW_EXPANSION_OPERATIONS = {
    "TROWEXPAND", "TROWEXPANDADD", "TROWEXPANDSUB", "TROWEXPANDMUL",
    "TROWEXPANDDIV", "TROWEXPANDMAX", "TROWEXPANDMIN", "TROWEXPANDEXPDIF",
}
R4_COLUMN_EXPANSION_OPERATIONS = {
    "TCOLEXPAND", "TCOLEXPANDADD", "TCOLEXPANDSUB", "TCOLEXPANDMUL",
    "TCOLEXPANDDIV", "TCOLEXPANDMAX", "TCOLEXPANDMIN", "TCOLEXPANDEXPDIF",
}
R4_EXPANSION_OPERATIONS = R4_ROW_EXPANSION_OPERATIONS | R4_COLUMN_EXPANSION_OPERATIONS
R4_LAYOUT_OPERATIONS = R4_PACK_UNPACK_OPERATIONS | R4_EXPANSION_OPERATIONS
R4_UNARY_LAYOUT_OPERATIONS = {"TUNPACK", "TROWEXPAND", "TCOLEXPAND"}
R4_LAYOUT_CLASSIFICATION = (
    "Issue #338 frozen r4 contract-scoped pack/unpack and expansion layout closure"
)
R4_OWNER_DECISIONS = {
    "pack_unpack": (
        "Issue #338 r4; ADR-CUBE-0013; PTO-TPACK-CONTRACT-001 and "
        "PTO-TUNPACK-CONTRACT-001"
    ),
    "expansion": (
        "Issue #338 r4; ADR-TILE-0008/ADR-TILE-0010/ADR-TILE-0012; "
        "the 16 PTO-TROWEXPAND-/PTO-TCOLEXPAND-CONTRACT-001 NDF clauses"
    ),
}
R4_LAYOUT_DOMAIN_HELPERS = {
    "TileCellRearrangementLayoutLegal": {
        "path": "asl/tile/model/legality/layout-rearrangement.asl",
        "layouts": LOCAL_CUBE_LAYOUTS,
    },
    "TileReductionAndExpansionLayoutSupported": {
        "path": "asl/tile/model/legality/reduction-and-expansion.asl",
        "layouts": ALLOWED_LAYOUTS,
    },
}
R4_NEW_HELPERS = {
    "TileCellRearrangementDataTypeLegal": {
        "path": "asl/tile/model/legality/layout-rearrangement.asl",
        "layouts": set(),
        "decision": "pack_unpack",
        "callers": {
            ("ResolveBundleCellRearrangementDestinationWithWriterEffects", "asl/block/model/dispatch/cell-rearrangement-schema.asl"),
            ("TileOperandsLegal_TPACK", "asl/tile/model/legality/layout-rearrangement.asl"),
            ("TileOperandsLegal_TUNPACK", "asl/tile/model/legality/layout-rearrangement.asl"),
        },
        "additional_callers": {
            ("TileOperandsLegal_TPACKToValue", "asl/tile/model/legality/layout-rearrangement-values.asl"),
            ("TileOperandsLegal_TUNPACKToValue", "asl/tile/model/legality/layout-rearrangement-values.asl"),
        },
    },
    "TileCellRearrangementSelectedBytesDefined": {
        "path": "asl/tile/model/legality/layout-rearrangement.asl",
        "layouts": set(),
        "decision": "pack_unpack",
        "callers": {
            ("TileOperandsLegal_TPACK", "asl/tile/model/legality/layout-rearrangement.asl"),
            ("TileOperandsLegal_TUNPACK", "asl/tile/model/legality/layout-rearrangement.asl"),
        },
        "additional_callers": {
            ("TileOperandsLegal_TPACKToValue", "asl/tile/model/legality/layout-rearrangement-values.asl"),
            ("TileOperandsLegal_TUNPACKToValue", "asl/tile/model/legality/layout-rearrangement-values.asl"),
        },
    },
    "TileExpansionBroadcastLegalAs": {
        "path": "asl/tile/model/legality/reduction-and-expansion.asl",
        "layouts": set(),
        "decision": "expansion",
        "callers": {
            ("SelectedBundleClosedExpansionSchemaLegal", "asl/block/model/dispatch/expansion-schema.asl"),
            ("TileOperandsLegal_ExecuteTileExpandAs", "asl/tile/model/legality/reduction-and-expansion.asl"),
        },
        "additional_callers": {
            ("TileOperandsLegal_ExecuteTileExpandToValue", "asl/tile/model/legality/destination-value.asl"),
        },
    },
    "TileReductionAndExpansionSourceLegalAs": {
        "path": "asl/tile/model/legality/reduction-and-expansion.asl",
        "layouts": set(),
        "decision": "expansion",
        "callers": {
            ("SelectedBundleClosedExpansionSchemaLegal", "asl/block/model/dispatch/expansion-schema.asl"),
            ("TileOperandsLegal_ExecuteTileExpandAs", "asl/tile/model/legality/reduction-and-expansion.asl"),
        },
        "additional_callers": {
            ("TileReductionSourceLegalAs", "asl/tile/model/legality/reduction-and-expansion.asl"),
        },
        "owner_decision": (
            "Issue #338 r4 expansion source validation; Issue #356/#357 adds only "
            "the reduction-specific TileReductionSourceLegalAs caller "
            "(ADR-TILE-0010 amendment)"
        ),
    },
}
R4_EXECUTION_HELPER = {
    "name": "ExecuteTileExpand",
    "path": "asl/tile/model/execution/expansion.asl",
}
ISSUE356_REDUCTION_CLASSIFICATION = (
    "Issue #356/#357 reduction operation-typed source validation and "
    "Local CUBE ExecutionMask exclusion (ADR-TILE-0010 amendment)"
)
REDUCTION_OPERATION_PATHS = {
    "TCOLARGMAX": "column-reduction/TCOLARGMAX.asl",
    "TCOLARGMIN": "column-reduction/TCOLARGMIN.asl",
    "TCOLMAX": "column-reduction/TCOLMAX.asl",
    "TCOLMIN": "column-reduction/TCOLMIN.asl",
    "TCOLPROD": "column-reduction/TCOLPROD.asl",
    "TCOLSUM": "column-reduction/TCOLSUM.asl",
    "TROWARGMAX": "row-reduction/TROWARGMAX.asl",
    "TROWARGMIN": "row-reduction/TROWARGMIN.asl",
    "TROWMAX": "row-reduction/TROWMAX.asl",
    "TROWMIN": "row-reduction/TROWMIN.asl",
    "TROWPROD": "row-reduction/TROWPROD.asl",
    "TROWSUM": "row-reduction/TROWSUM.asl",
}
ISSUE356_REDUCTION_OPERATION_CALLERS = {
    (contract_symbol("Execute", mnemonic),
     f"asl/tile/reduce-and-expand/{relative_path}")
    for mnemonic, relative_path in REDUCTION_OPERATION_PATHS.items()
}
ISSUE356_REDUCTION_LEGACY_OPERATION_CALLERS = {
    (f"InstructionContractExecute_{mnemonic}",
     f"asl/tile/reduce-and-expand/{relative_path}")
    for mnemonic, relative_path in REDUCTION_OPERATION_PATHS.items()
}
ISSUE356_REDUCTION_MODEL_PATH = "asl/tile/model/legality/reduction-and-expansion.asl"
ISSUE356_REDUCTION_HELPER_DEFINITION_DELTAS = {
    "TileReductionAndExpansionSourceLegal": {
        "before": [(ISSUE356_REDUCTION_MODEL_PATH, {"RowMajor"})],
        "after": [],
        "before_callers": {
            ("SelectedBundleClosedExpansionSchemaLegal", "asl/block/model/dispatch/expansion-schema.asl"),
            ("TileOperandsLegal_ExecuteTileExpand", ISSUE356_REDUCTION_MODEL_PATH),
            ("SelectedBundleClosedReductionSchemaLegal", "asl/block/model/dispatch/reduction-schema.asl"),
            ("TileOperandsLegal_ExecuteTileReduction", ISSUE356_REDUCTION_MODEL_PATH),
        },
        "after_callers": set(),
    },
    "TileReductionSourceLegalAs": {
        "before": [],
        "after": [(ISSUE356_REDUCTION_MODEL_PATH, set())],
        "before_callers": set(),
        "after_callers": {
            ("SelectedBundleClosedReductionSchemaLegal", "asl/block/model/dispatch/reduction-schema.asl"),
            ("TileOperandsLegal_ExecuteTileReduction", ISSUE356_REDUCTION_MODEL_PATH),
            ("TileOperandsLegal_ExecuteTileReductionToValue",
             "asl/tile/model/legality/destination-value.asl"),
        },
    },
}
ISSUE356_REDUCTION_HELPER_BODY_CHANGES = {
    "ExecuteTileReduction": {
        "path": "asl/tile/model/execution/reduction.asl",
        "layouts": set(),
        "before_callers": ISSUE356_REDUCTION_LEGACY_OPERATION_CALLERS,
        "after_callers": ISSUE356_REDUCTION_OPERATION_CALLERS,
    },
}
READABLE_SHARED_HELPER_RENAMES = {
    "ReadScalarRegisterOperand": "ReadReg5",
    "WriteScalarDestination": "WriteReg5",
    "ScalarDecodedSelector": "DecodeReg5",
    "ReadDecodedScalarRegister": "ReadDecodedReg5",
    "ScalarFPFusedProfile": "FPMulAdd",
    "ReferenceScalarFPFusedProfile": "ReferenceFPMulAdd",
    "ExecuteDecodedFPFused": "ExecuteFPMulAdd",
    "ApplyScalarRightModifier": "ModifyScalarOperand",
    "PrepareScalarRight": "ShiftModifiedScalar",
    "DecodeScalarBinaryRightModifier": "DecodeBinaryModifier",
    "DecodeScalarComparisonRightModifier": "DecodeCompareModifier",
    "DecodeScalarSelectRightModifier": "DecodeSelectModifier",
    "DecodeScalarAddressRightModifier": "DecodeAddressModifier",
    "TileMemoryStridedByteAddress": "TileElementAddress",
    "TileDenseRowStrideBytes": "TileDenseRowBytes",
}
READABLE_SHARED_HELPER_CLASSIFICATION = "mechanical readable-helper rename"
READABLE_TLSU_CALLER_RENAMES = {
    f"InstructionContract{role}_{mnemonic}": contract_symbol(role, mnemonic)
    for role in ("DenseStride", "GMAddress")
    for mnemonic in ("TLOAD", "TSTORE")
}
# The frozen layout baseline predates the TSTORE (#398) and Scalar GM (#427)
# changes. Preserve their exact caller changes when checking later renames.
READABLE_TLSU_CALLER_CHANGES = {
    "TileDenseRowStrideBytes": (
        {("BundleTileInstructionOperands", "asl/block/model/dispatch/tile-schema.asl")},
        {
            ("BundleTileInstructionOperands", "asl/block/model/dispatch/tile-instruction-operands.asl"),
            ("ExecuteBundleAtomicTSTOREOperation", "asl/block/model/dispatch/tlsu-atomic-tstore.asl"),
        },
    ),
    "TileMemoryStridedByteAddress": (
        {
            ("TLOAD", "asl/tile/model/memory/load-store.asl"),
            ("TSTORE", "asl/tile/model/memory/load-store.asl"),
        },
        {
            ("ExecuteAtomicTStoreDirect", "asl/tile/model/memory/atomic-tstore.asl"),
            ("ExecuteAtomicTStoreSnapshotProgress", "asl/tile/model/memory/atomic-tstore.asl"),
            ("ExecuteTileStoreSnapshotProgress", "asl/tile/model/memory/load-store.asl"),
            ("PreflightAtomicTStore", "asl/tile/model/memory/atomic-tstore.asl"),
            ("TLOADToValue", "asl/tile/model/memory/load-store.asl"),
            ("TileStoreFootprintIsValidated", "asl/tile/model/memory/load-store.asl"),
        },
    ),
}
BIAS = ("TMATMUL_BIAS", "TGEMV_BIAS", "TMATMUL_MX_BIAS", "TGEMV_MX_BIAS")
INDEXED_TLSU = {
    "MGATHER", "MGATHER_MASK", "MGATHER_CAS",
    "MGATHER_ADD", "MGATHER_AND", "MGATHER_DEC", "MGATHER_EXCH",
    "MGATHER_INC", "MGATHER_MAX", "MGATHER_MIN", "MGATHER_OR",
    "MGATHER_XOR", "MSCATTER", "MSCATTER_MASK", "MSCATTER_ADD",
    "MSCATTER_AND", "MSCATTER_DEC", "MSCATTER_INC", "MSCATTER_MAX",
    "MSCATTER_MIN", "MSCATTER_OR", "MSCATTER_POPC", "MSCATTER_XOR",
}
OWNER_DECISIONS = {
    "GMOV": "ADR-MEM-0009 / PTO-GMOV-CORE4-PEER-001",
    "INDEXED_TLSU": "ADR-MEM-0009 2026-09-16 amendment / Issue #301",
    "BIAS": "ADR-CUBE-0003, ADR-CUBE-0006, ADR-CUBE-0009",
    "TCVT": "ADR-TILE-0008/ADR-CUBE-0017 2026-09-16 amendment / Issue #254",
    "EXACT_34": "ADR-CUBE-0013",
    "R4_PACK_UNPACK": R4_OWNER_DECISIONS["pack_unpack"],
    "R4_EXPANSION": R4_OWNER_DECISIONS["expansion"],
    "TEXPDIF": "Issue #333 / ADR-TILE-0008 accepted amendment",
    "TLEA": "Issue #371 / ADR-TILE-0009 accepted amendment",
}
ISSUE395_SHARED_TMOV_CLASSIFICATION = (
    "Issue #395 exact-capacity Local CUBE writer geometry and Function-2 "
    "CUBE-to-Shared-ND TMOV "
    "(ADR-CUBE-0005/0016 amendments)"
)
ISSUE395_WRITER_EFFECT_CLASSIFICATION = (
    "Issue #395 explicit by-value Local CUBE writer effects "
    "(ADR-CUBE-0005/0016 amendments)"
)
ISSUE422_SHARED_ND_TO_CUBE_CLASSIFICATION = (
    "Issue #422 reverse Shared ND-to-CUBE TMOV legality and execution closure"
)
ISSUE395_GENERATED_WRITER_DISPATCH_PATH = (
    "generated/scripts/generate-asl-decoders:decoder"
)


def _issue395_writer_effect_helper(path: str, callers: set[tuple[str, str]],
                                   layouts: set[str] | None = None) -> dict[str, Any]:
    return {
        "before": [],
        "after": [(path, layouts or set())],
        "before_callers": set(),
        "after_callers": callers,
    }


# Exact owner, lexical layout domain, and direct callers for the Issue #395
# value/effect seam. Keep these entries explicit: the census must fail closed
# when a new output path is added without extending this caller review.
ISSUE395_WRITER_EFFECT_HELPER_DEFINITION_DELTAS = {
    "BundleLocalGenerationCubeWriterPreflightLegal": _issue395_writer_effect_helper(
        "asl/block/model/operands/local-generation-cube-writer-effects.asl",
        {
            ("BundleLocalGenerationCubeWriterView", "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("ResolveBundleTCVTCubeDestination", "asl/block/model/dispatch/tcvt-destination.asl"),
            ("ResolveBundleTileDestinationsWithShapeAndTypeAndWriterEffects", "asl/block/model/dispatch/destination-shape.asl"),
        },
        {"CUBE_M16"},
    ),
    "BundleLocalGenerationCubeLayout": _issue395_writer_effect_helper(
        "asl/block/model/operands/local-generation-cube.asl",
        {
            ("AddBundleLocalGenerationCubeWriterEffect", "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("BeginBundleLocalGenerationCubeWriterEffects", "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("BundleConsumerDependencyRequiredRange", "asl/block/model/operands/portable-carriers.asl"),
            ("BundleLocalGenerationCubeWriterLegal", "asl/block/model/operands/local-generation-cube.asl"),
            ("BundleLocalGenerationCubeWriterPreflightLegal", "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("BundleLocalGenerationCubeWriterValueLegal", "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("BundleLocalGenerationDescriptorMatches", "asl/block/model/operands/local-generation.asl"),
            ("BundleLocalGenerationPEPublicationEligible", "asl/block/model/operands/tile-bindings.asl"),
            ("BundleLocalGenerationPublicationEligible", "asl/block/model/operands/portable-carriers.asl"),
            ("CommitBundleLocalGenerationWithWriterEffects", "asl/block/model/operands/local-generation.asl"),
            ("ValidateBundleLocalGenerationWritersWithWriterEffects", "asl/block/model/operands/local-generation-cube.asl"),
        },
        LOCAL_CUBE_LAYOUTS,
    ),
    "TileCubePhysicalCellRangeComplete": _issue395_writer_effect_helper(
        "asl/tile/model/shape/cube-double-cell.asl",
        {
            ("BundleCubeSubviewDescriptorOf", "asl/block/model/operands/subview-descriptor.asl"),
            ("BundleLocalGenerationCubeFinalizationWithWriterLegal", "asl/block/model/operands/local-generation-cube-validation.asl"),
            ("BundleLocalGenerationCubeWriterPreflightLegal", "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("BundleLocalGenerationCubeWriterValueLegal", "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
        },
    ),
    "BundleGMOVDestinationValueMatches": _issue395_writer_effect_helper(
        "asl/block/model/dispatch/tlsu-gmov-helpers.asl",
        {("ExecuteBundleGMOVOperation", "asl/block/model/dispatch/tlsu-gmov.asl")},
    ),
    "BundleLocalGenerationCubeWriterEffectWithOutput": _issue395_writer_effect_helper(
        "asl/block/model/operands/local-generation-cube-writer-effects.asl",
        {
            ("ExecuteBundleCubeTransportOperation", "asl/block/model/dispatch/tlsu-layout-conversion.asl"),
            ("ExecuteBundleComparisonGPRCarrierWithWriterEffects", "asl/block/model/dispatch/tile-execution.asl"),
            ("ExecuteBundleGMAtomRedOperation", "asl/block/model/dispatch/tlsu-gm-atom-red.asl"),
            ("ExecuteBundleGMOVOperation", "asl/block/model/dispatch/tlsu-gmov.asl"),
            ("ExecuteBundleMGATHERCASOperation", "asl/block/model/dispatch/tlsu-mgather-cas.asl"),
            ("ExecuteBundleMGATHERMASKOperation", "asl/block/model/dispatch/tlsu-mgather-mask.asl"),
            ("ExecuteBundleMGATHEROperation", "asl/block/model/dispatch/tlsu-mgather.asl"),
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
            ("ExecuteBundleSharedTMOVSharedNDToCube", "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
            ("ExecuteBundleTMATMULWriterValues", "asl/block/model/dispatch/cube-tmatmul-writer-values.asl"),
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules", "asl/block/model/dispatch/tile-execution.asl"),
        },
    ),
    "BundleLocalGenerationCubeWriterValueForDestination": _issue395_writer_effect_helper(
        "asl/block/model/operands/local-generation-cube-writer-effects.asl",
        {
            ("CommitBundleLocalGenerationWithWriterEffects", "asl/block/model/operands/local-generation.asl"),
            ("ExecuteBundleComparisonGPRCarrierWithWriterEffects", "asl/block/model/dispatch/tile-execution.asl"),
            ("ExecuteBundleGMAtomRedOperation", "asl/block/model/dispatch/tlsu-gm-atom-red.asl"),
            ("ExecuteBundleGMOVOperation", "asl/block/model/dispatch/tlsu-gmov.asl"),
            ("ExecuteBundleMGATHERCASOperation", "asl/block/model/dispatch/tlsu-mgather-cas.asl"),
            ("ExecuteBundleMGATHERMASKOperation", "asl/block/model/dispatch/tlsu-mgather-mask.asl"),
            ("ExecuteBundleMGATHEROperation", "asl/block/model/dispatch/tlsu-mgather.asl"),
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
            ("ExecuteBundleSharedTMOVSharedNDToCube", "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
            ("ExecuteBundleTMATMULWriterValues", "asl/block/model/dispatch/cube-tmatmul-writer-values.asl"),
        },
    ),
    "ExecuteBundleTMATMULWriterValues": _issue395_writer_effect_helper(
        "asl/block/model/dispatch/cube-tmatmul-writer-values.asl",
        {("ExecuteBundleTMATMULOperation", "asl/block/model/dispatch/cube-tmatmul.asl")},
    ),
    "ExecuteTileInstructionWithoutTimeWithDestinationValue": _issue395_writer_effect_helper(
        ISSUE395_GENERATED_WRITER_DISPATCH_PATH,
        {("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules", "asl/block/model/dispatch/tile-execution.asl")},
    ),
    "ExecuteTileBinaryToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/elementwise.asl",
        {
            ("ExecuteTileBinary", "asl/tile/model/execution/elementwise.asl"),
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
        },
    ),
    "ExecuteTileCompareAsToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/comparison-value.asl",
        {("ExecuteTileCompareToValue", "asl/tile/model/execution/comparison-value.asl")},
    ),
    "ExecuteTileCompareCellAsToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/execution-mask-comparison.asl",
        {
            ("ExecuteTileCompareAsToValue", "asl/tile/model/execution/comparison-value.asl"),
            ("ExecuteTileCompareCellAs", "asl/tile/model/execution/execution-mask-comparison.asl"),
        },
    ),
    "ExecuteTileCompareCellScalarAsToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/execution-mask-comparison.asl",
        {
            ("ExecuteTileCompareCellScalarAs", "asl/tile/model/execution/execution-mask-comparison.asl"),
            ("ExecuteTileCompareScalarAsToValue", "asl/tile/model/execution/comparison-value.asl"),
        },
    ),
    "ExecuteTileCompareScalarAsToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/comparison-value.asl",
        {("ExecuteTileCompareScalarToValue", "asl/tile/model/execution/comparison-value.asl")},
    ),
    "ExecuteTileCompareScalarToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/comparison-value.asl",
        {("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH)},
    ),
    "ExecuteTileCompareToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/comparison-value.asl",
        {("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH)},
    ),
    "ExecuteTileExpandToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/expansion.asl",
        {
            ("ExecuteTileExpand", "asl/tile/model/execution/expansion.asl"),
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
        },
    ),
    "ExecuteTileExpdifToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/expdif.asl",
        {
            ("ExecuteTileExpdif", "asl/tile/model/execution/expdif.asl"),
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
        },
    ),
    "ExecuteTileFillScalarToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/elementwise.asl",
        {
            ("ExecuteTileFillScalar", "asl/tile/model/execution/elementwise.asl"),
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
        },
    ),
    "ExecuteTileReductionToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/reduction.asl",
        {
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
            ("ExecuteTileReduction", "asl/tile/model/execution/reduction.asl"),
        },
    ),
    "ExecuteTileScalarToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/elementwise.asl",
        {
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
            ("ExecuteTileScalar", "asl/tile/model/execution/elementwise.asl"),
        },
    ),
    "ExecuteTileSelectScalarToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/comparison-value.asl",
        {("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH)},
    ),
    "ExecuteTileSelectToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/comparison-value.asl",
        {("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH)},
    ),
    "ExecuteTileUnaryToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/unary.asl",
        {
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
            ("ExecuteTileUnary", "asl/tile/model/execution/unary.asl"),
        },
    ),
    "IndexedTLSUNumericValueDescriptorLegal": _issue395_writer_effect_helper(
        "asl/tile/model/legality/indexed-layout.asl",
        {
            ("MGATHER_MASKToValue", "asl/tile/model/memory/gather-scatter-values.asl"),
            ("TileOperandsLegal_GM_ATOM_CASToValue", "asl/tile/model/memory/gm-atom-red-values.asl"),
            ("TileOperandsLegal_GM_ATOM_VALUEToValue", "asl/tile/model/memory/gm-atom-red-values.asl"),
            ("TileOperandsLegal_MGATHERToValue", "asl/tile/model/legality/memory-schema.asl"),
            ("TileOperandsLegal_MGATHER_CASToValue", "asl/tile/model/legality/memory-schema.asl"),
            ("TileOperandsLegal_MGATHER_MASKToValue", "asl/tile/model/legality/memory-schema.asl"),
        },
    ),
    "ResolveBundleTCVTCubeDestinationWithWriterEffects": _issue395_writer_effect_helper(
        "asl/block/model/dispatch/tcvt-destination.asl",
        {("ResolveBundleTileDestinationsForOperationAndWriterEffects", "asl/block/model/dispatch/destination-operation.asl")},
    ),
    "ResolveBundleTMATMULDestinationWithWriterEffects": _issue395_writer_effect_helper(
        "asl/block/model/dispatch/cube-destination.asl",
        {("ExecuteBundleTMATMULOperation", "asl/block/model/dispatch/cube-tmatmul.asl")},
    ),
    "ResolveBundleTileDestinationsForOperationAndWriterEffects": _issue395_writer_effect_helper(
        "asl/block/model/dispatch/destination-operation.asl",
        {
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules", "asl/block/model/dispatch/tile-execution.asl"),
            ("ResolveBundleTileDestinationsForOperation", "asl/block/model/dispatch/destination-operation.asl"),
        },
        {"CUBE_M16", "CUBE_M32", "RowMajor"},
    ),
    "ResolveBundleTileDestinationsWithShapeAndTypeAndWriterEffects": _issue395_writer_effect_helper(
        "asl/block/model/dispatch/destination-shape.asl",
        {
            ("ExecuteBundleGMAtomRedOperation", "asl/block/model/dispatch/tlsu-gm-atom-red.asl"),
            ("ExecuteBundleGMOVOperation", "asl/block/model/dispatch/tlsu-gmov.asl"),
            ("ExecuteBundleMGATHERCASOperation", "asl/block/model/dispatch/tlsu-mgather-cas.asl"),
            ("ExecuteBundleMGATHERMASKOperation", "asl/block/model/dispatch/tlsu-mgather-mask.asl"),
            ("ExecuteBundleMGATHEROperation", "asl/block/model/dispatch/tlsu-mgather.asl"),
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
            ("ExecuteBundleSharedTMOVSharedNDToCube",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
            ("ResolveBundleTileDestinationsForOperationAndWriterEffects", "asl/block/model/dispatch/destination-operation.asl"),
            ("ResolveBundleTileDestinationsWithShapeAndType", "asl/block/model/dispatch/destination-shape.asl"),
        },
        {"CUBE_M16", "CUBE_M32"},
    ),
    "TCICubeToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/generation.asl",
        {
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules", "asl/block/model/dispatch/tile-execution.asl"),
            ("TCICube", "asl/tile/model/execution/generation.asl"),
        },
        {"CUBE_M16", "CUBE_M32"},
    ),
    "TCVTToValue": _issue395_writer_effect_helper(
        "asl/tile/model/numeric/formats.asl",
        {
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
            ("TCVT", "asl/tile/model/numeric/formats.asl"),
        },
    ),
    "TFMAWithDestinationValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/fused-multiply-add.asl",
        {
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
            ("TFMA", "asl/tile/model/execution/fused-multiply-add.asl"),
        },
    ),
    "TGATHERToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/indexed-rearrangement.asl",
        {
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
            ("TGATHER", "asl/tile/model/execution/indexed-rearrangement.asl"),
        },
    ),
    "TGPR2TToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/predicate-carriers-value.asl",
        {("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH)},
        {"CUBE_M32"},
    ),
    "TLEAToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/lea.asl",
        {
            ("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH),
            ("TLEA", "asl/tile/model/execution/lea.asl"),
        },
    ),
    "TLOADToValue": _issue395_writer_effect_helper(
        "asl/tile/model/memory/load-store.asl",
        {
            ("ExecuteBundleCubeTransportOperation", "asl/block/model/dispatch/tlsu-layout-conversion.asl"),
            ("TLOAD", "asl/tile/model/memory/load-store.asl"),
        },
    ),
    "TPACKToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/rearrangement-values.asl",
        {("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH)},
    ),
    "TPERMUTEToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/rearrangement-values.asl",
        {("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH)},
    ),
    "TSHUFToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/rearrangement-values.asl",
        {("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH)},
    ),
    "TUNPACKToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/rearrangement-values.asl",
        {("ExecuteTileInstructionWithoutTimeWithDestinationValue", ISSUE395_GENERATED_WRITER_DISPATCH_PATH)},
    ),
    "TileCellRearrangementOutputValueDescriptorLegal": _issue395_writer_effect_helper(
        "asl/tile/model/legality/layout-rearrangement-values.asl",
        {
            ("TileOperandsLegal_TPACKToValue", "asl/tile/model/legality/layout-rearrangement-values.asl"),
            ("TileOperandsLegal_TPERMUTEToValue", "asl/tile/model/legality/layout-rearrangement-values.asl"),
            ("TileOperandsLegal_TSHUFToValue", "asl/tile/model/legality/layout-rearrangement-values.asl"),
            ("TileOperandsLegal_TUNPACKToValue", "asl/tile/model/legality/layout-rearrangement-values.asl"),
        },
    ),
    "TileElementwiseCubeValueShapeMatches": _issue395_writer_effect_helper(
        "asl/tile/model/legality/destination-value.asl",
        {
            ("TileOperandsLegal_ExecuteTileBinaryToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileScalarToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileSelectScalarToValue", "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileOperandsLegal_ExecuteTileSelectToValue", "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileOperandsLegal_ExecuteTileUnaryToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_TFMAToValue", "asl/tile/model/legality/destination-value-operations.asl"),
        },
        {"CUBE_M16", "CUBE_M32"},
    ),
    "TileOutputValueSourceContentsDefined": _issue395_writer_effect_helper(
        "asl/tile/model/legality/destination-value.asl",
        {
            ("TileOperandsLegal_ExecuteTileBinaryToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileScalarToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileUnaryToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_TFMAToValue", "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileOutputValueSourceEncodingsValidAs", "asl/tile/model/legality/destination-value.asl"),
        },
    ),
    "TileOutputValueSourceEncodingsValidAs": _issue395_writer_effect_helper(
        "asl/tile/model/legality/destination-value.asl",
        {
            ("TileOperandsLegal_ExecuteTileBinaryToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileExpandToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileScalarToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileUnaryToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_TFMAToValue", "asl/tile/model/legality/destination-value-operations.asl"),
        },
    ),
    "TileOutputValueSourceTile": _issue395_writer_effect_helper(
        "asl/tile/model/legality/destination-value.asl",
        {
            ("TileOperandsLegal_ExecuteTileBinaryToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileCompareScalarToValue", "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileOperandsLegal_ExecuteTileCompareToValue", "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileOperandsLegal_ExecuteTileExpandToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileExpdifToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileScalarToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_ExecuteTileSelectScalarToValue", "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileOperandsLegal_ExecuteTileSelectToValue", "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileOperandsLegal_ExecuteTileUnaryToValue", "asl/tile/model/legality/destination-value.asl"),
            ("TileOperandsLegal_TFMAToValue", "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileOutputValueSourceEncodingsValidAs", "asl/tile/model/legality/destination-value.asl"),
        },
    ),
    "TilePredicateCellValueDescriptorLegal": _issue395_writer_effect_helper(
        "asl/tile/model/legality/destination-value-operations.asl",
        {
            ("TileOperandsLegal_ExecuteTileCompareScalarToValue", "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileOperandsLegal_ExecuteTileCompareToValue", "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileCubeNumericOrPredicateCellDescriptorLegal", "asl/tile/model/legality/destination-value-operations.asl"),
        },
    ),
    "TileCubeNumericOrPredicateCellDescriptorLegal": _issue395_writer_effect_helper(
        "asl/tile/model/legality/destination-value-operations.asl",
        {
            ("BundleLocalGenerationCubeWriterView", "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("BundleLocalGenerationCubeWriterValueLegal", "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("BundleLocalGenerationCubeWriterLegal", "asl/block/model/operands/local-generation-cube.asl"),
        },
    ),
    "ExecuteBundleComparisonGPRCarrier": {
        "before": [("asl/block/model/dispatch/tile-execution.asl", set())],
        "after": [("asl/block/model/dispatch/predicate-destination.asl", set())],
        "before_callers": {
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/tile-execution.asl"),
        },
        "after_callers": {
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/tile-execution.asl"),
        },
    },
    "ExecuteBundleComparisonGPRCarrierWithWriterEffects": _issue395_writer_effect_helper(
        "asl/block/model/dispatch/tile-execution.asl",
        {("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
          "asl/block/model/dispatch/tile-execution.asl")},
    ),
    "ExecuteTileSelectCUBEGPRAs": {
        "before": [("asl/tile/model/execution/predicate-carriers.asl", set())],
        "after": [],
        "before_callers": {
            ("ExecuteBundleComparisonGPRCarrier", "asl/block/model/dispatch/tile-execution.asl"),
            ("ExecuteTileSelectCUBEGPR", "asl/tile/model/execution/predicate-carriers.asl"),
        },
        "after_callers": {
            ("ExecuteTileSelectCUBEGPR", "asl/tile/model/execution/predicate-carriers.asl"),
        },
    },
    "ExecuteTileSelectCUBEGPRAsToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/predicate-carriers-value.asl",
        {("ExecuteBundleComparisonGPRCarrierWithWriterEffects",
          "asl/block/model/dispatch/tile-execution.asl")},
    ),
    "ExecuteTileSelectScalarCUBEGPRAs": {
        "before": [("asl/tile/model/execution/predicate-carriers.asl", set())],
        "after": [],
        "before_callers": {
            ("ExecuteBundleComparisonGPRCarrier", "asl/block/model/dispatch/tile-execution.asl"),
            ("ExecuteTileSelectScalarCUBEGPR", "asl/tile/model/execution/predicate-carriers.asl"),
        },
        "after_callers": {
            ("ExecuteTileSelectScalarCUBEGPR", "asl/tile/model/execution/predicate-carriers.asl"),
        },
    },
    "ExecuteTileSelectScalarCUBEGPRAsToValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/predicate-carriers-value.asl",
        {("ExecuteBundleComparisonGPRCarrierWithWriterEffects",
          "asl/block/model/dispatch/tile-execution.asl")},
    ),
    "ResolveBundleCUBESelectDestination": {
        "before": [("asl/block/model/dispatch/predicate-destination.asl", set())],
        "after": [],
        "before_callers": {
            ("ResolveBundleTileDestinationsForOperation",
             "asl/block/model/dispatch/destination-shape.asl"),
        },
        "after_callers": set(),
    },
    "ResolveBundleCUBESelectDestinationWithWriterEffects": _issue395_writer_effect_helper(
        "asl/block/model/dispatch/predicate-destination.asl",
        {
            ("ResolveBundleCUBESelectDestination", "asl/block/model/dispatch/predicate-destination.asl"),
            ("ResolveBundleTileDestinationsForOperationAndWriterEffects",
             "asl/block/model/dispatch/destination-operation.asl"),
        },
        {"CUBE_M16"},
    ),
    "ResolveBundleCellRearrangementDestination": {
        "before": [("asl/block/model/dispatch/cell-rearrangement-schema.asl", set())],
        "after": [],
        "before_callers": {
            ("ResolveBundleTileDestinationsForOperation",
             "asl/block/model/dispatch/destination-shape.asl"),
        },
        "after_callers": set(),
    },
    "ResolveBundleCellRearrangementDestinationWithWriterEffects": _issue395_writer_effect_helper(
        "asl/block/model/dispatch/cell-rearrangement-schema.asl",
        {
            ("ResolveBundleCellRearrangementDestination",
             "asl/block/model/dispatch/cell-rearrangement-schema.asl"),
            ("ResolveBundleTileDestinationsForOperationAndWriterEffects",
             "asl/block/model/dispatch/destination-operation.asl"),
        },
        {"CUBE_M16", "CUBE_M32"},
    ),
    "ResolveBundlePredicateDestinationWithWriterEffects": _issue395_writer_effect_helper(
        "asl/block/model/dispatch/predicate-destination.asl",
        {("ResolveBundleTileDestinationsForOperationAndWriterEffects",
          "asl/block/model/dispatch/destination-operation.asl")},
    ),
    "ResolveBundleTileDestinations": {
        "before": [("asl/block/model/dispatch/destination-shape.asl", set())],
        "after": [],
        "before_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
            ("ResolveBundleTileDestinationsForOperation",
             "asl/block/model/dispatch/destination-shape.asl"),
        },
        "after_callers": set(),
    },
    "TileSelectCUBEGPRAsValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/predicate-carriers.asl",
        {
            ("ExecuteTileSelectCUBEGPRAs", "asl/tile/model/execution/predicate-carriers.asl"),
            ("ExecuteTileSelectCUBEGPRAsToValue",
             "asl/tile/model/execution/predicate-carriers-value.asl"),
        },
    ),
    "TileSelectScalarCUBEGPRAsValue": _issue395_writer_effect_helper(
        "asl/tile/model/execution/predicate-carriers.asl",
        {
            ("ExecuteTileSelectScalarCUBEGPRAs",
             "asl/tile/model/execution/predicate-carriers.asl"),
            ("ExecuteTileSelectScalarCUBEGPRAsToValue",
             "asl/tile/model/execution/predicate-carriers-value.asl"),
        },
    ),
    "TileCommitConversionResult": {
        "before": [("asl/tile/model/numeric/formats.asl", set())],
        "after": [],
        "before_callers": {("TCVT", "asl/tile/model/numeric/formats.asl")},
        "after_callers": set(),
    },
}
ISSUE395_TMOV_LEGACY_LAYOUTS = {"ColumnMajor", "NZ", "RowMajor", "ZN"}
OWNER_DECISIONS["TMOV"] = ISSUE395_SHARED_TMOV_CLASSIFICATION
# Keep new and moved helper definitions, lexical layout domains, and direct
# caller sets exact. The capacity helper is also part of Issue #395's Stage A
# change; its existing geometry callers are listed so this Stage B census
# remains closed over the combined candidate.
ISSUE395_SHARED_TMOV_HELPER_DEFINITION_DELTAS = {
    "BundleSharedTMOVCubeToNDCandidate": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-cube-to-nd.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
    },
    "BundleSharedTMOVCubeToNDSchemaLegal": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-cube-to-nd.asl", LOCAL_CUBE_LAYOUTS)],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVLocalSchemaLegal", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
    },
    "BundleSharedTMOVCubeToNDSelected": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-cube-to-nd.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVLocalSchemaLegal", "asl/block/model/dispatch/shared-tlsu.asl"),
            ("CommitBundleSharedGenerationCandidateForCurrentPE",
             "asl/block/model/operands/shared-generation-pe-requests.asl"),
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
            ("ValidateBundleSharedGeneration",
             "asl/block/model/operands/shared-generation-pe-requests.asl"),
        },
    },
    "BundleSharedTMOVGenerationModeLegal": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-cube-to-nd.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVCubeToNDSchemaLegal",
             "asl/block/model/dispatch/shared-tmov-cube-to-nd.asl"),
            ("BundleSharedTMOVLocalSchemaLegal", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
    },
    "BundleSharedTMOVNormalCarrierCompatible": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tlsu-helpers.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVDestinationSchemaLegal",
             "asl/block/model/dispatch/shared-tlsu-helpers.asl"),
            ("BundleSharedTMOVLocalSchemaLegal",
             "asl/block/model/dispatch/shared-tlsu.asl"),
        },
    },
    "TileCubePhysicalColumnsFromCapacity": {
        "before": [],
        "after": [("asl/tile/model/shape/cube-double-cell.asl", LOCAL_CUBE_LAYOUTS)],
        "before_callers": set(),
        "after_callers": {
            ("BundleLocalGenerationCubeWriterPreflightLegal",
             "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("BundleLocalGenerationCubeFinalizationWithWriterLegal",
             "asl/block/model/operands/local-generation-cube-validation.asl"),
            ("BundleLocalGenerationCubeWriterColumns",
             "asl/block/model/operands/local-generation-cube.asl"),
            ("BundleLocalGenerationCubeWriterValueLegal",
             "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("BundleLocalGenerationCubeWriterView",
             "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("BundleReusedDestinationDescriptorMatches",
             "asl/block/model/dispatch/destination-shape.asl"),
            ("BundleSharedTMOVCubeToNDSchemaLegal",
             "asl/block/model/dispatch/shared-tmov-cube-to-nd.asl"),
            ("BundleSharedTMOVSharedNDToCubeFragmentForPE",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
            ("ConfigureCubeTileForMask", "asl/tile/model/state/allocation.asl"),
            ("FinalizeBundleLocalGenerationCube",
             "asl/block/model/operands/local-generation-cube-writer-effects.asl"),
            ("ResolveBundleCUBESelectDestinationWithWriterEffects",
             "asl/block/model/dispatch/predicate-destination.asl"),
            ("ResolveBundleCellRearrangementDestinationWithWriterEffects",
             "asl/block/model/dispatch/cell-rearrangement-schema.asl"),
            ("ResolveBundleCubeTransportDestination",
             "asl/block/model/dispatch/tlsu-layout-conversion.asl"),
            ("ResolveBundleTCVTCubeDestination",
             "asl/block/model/dispatch/tcvt-destination.asl"),
            ("ResolveBundleTMATMULCubeDestinationGroup",
             "asl/block/model/dispatch/cube-destination.asl"),
            ("ResolveBundleTileDestinationsWithShapeAndTypeAndWriterEffects",
             "asl/block/model/dispatch/destination-shape.asl"),
            ("SelectedBundleComparisonShapeMatches",
             "asl/block/model/dispatch/comparison-schema.asl"),
            ("SharedTileFromLocalCubeToND",
             "asl/tile/model/memory/shared-cube-to-nd.asl"),
            ("TileCubeDescriptorShapeAndPhysicalLegal",
             "asl/tile/model/shape/cube-cell.asl"),
            ("TileCubeDescriptorShapeLegal", "asl/tile/model/shape/cube-cell.asl"),
            ("TileExpdifBundleGeometryMatches",
             "asl/tile/model/legality/expdif-operands.asl"),
            ("TileOperandsLegal_ExecuteTileReduction",
             "asl/tile/model/legality/reduction-and-expansion.asl"),
            ("TileOperandsLegal_ExecuteTileReductionToValue",
             "asl/tile/model/legality/destination-value.asl"),
        },
    },
    "TileDataLayoutIsCubeToSharedND": {
        "before": [],
        "after": [("asl/block/model/state/control-state.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVCubeToNDSelected",
             "asl/block/model/dispatch/shared-tmov-cube-to-nd.asl"),
            ("SelectedBundleTileDataAttributesLegal",
             "asl/block/model/dispatch/tile-schema.asl"),
        },
    },
}

# Issue #422's reverse Shared ND-to-CUBE path is intentionally confined to
# this helper inventory. These exact owners, lexical layout mentions, and
# callers prevent a new semantic path from becoming an unreviewed helper
# whitelist. The source-payload predicate is called by existing Tile execution
# dispatch; conversion helpers are called only by the shared TLSU path.
ISSUE422_SHARED_ND_TO_CUBE_HELPER_DEFINITION_DELTAS = {
    "BundleSharedSourcePayloadsAvailable": {
        "before": [],
        "after": [("asl/block/model/operands/shared-bindings.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/tile-execution.asl"),
            ("RequireBundleSharedSourcePayloadReadiness",
             "asl/block/model/operands/shared-bindings.asl"),
            ("RequireBundleSharedSourcePayloads",
             "asl/block/model/operands/shared-bindings.asl"),
        },
    },
    "BundleSharedTMOVDestinationSchemaLegal": {
        "before": [("asl/block/model/dispatch/shared-tlsu.asl", set())],
        "after": [("asl/block/model/dispatch/shared-tlsu-helpers.asl", set())],
        "before_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
        "after_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
    },
    "BundleSharedTMOVSharedNDToCubeFirstParticipatingPE": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-nd-to-cube.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleSharedTMOVSharedNDToCube",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
        },
    },
    "BundleSharedTMOVSharedNDToCubeFragmentForPE": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-nd-to-cube.asl", {"RowMajor"})],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVSharedNDToCubeSchemaLegal",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
            ("BundleSharedTMOVSharedNDToCubeValue",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
            ("ExecuteBundleSharedTMOVSharedNDToCube",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
        },
    },
    "BundleSharedTMOVSharedNDToCubeLayout": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-nd-to-cube.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVSharedNDToCubeFragmentForPE",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
        },
    },
    "BundleSharedTMOVSharedNDToCubeRows": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-nd-to-cube.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVSharedNDToCubeFragmentForPE",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
        },
    },
    "BundleSharedTMOVSharedNDToCubeSchemaLegal": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-nd-to-cube.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVLocalSchemaLegal", "asl/block/model/dispatch/shared-tlsu.asl"),
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
    },
    "BundleSharedTMOVSharedNDToCubeSelected": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-nd-to-cube.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVLocalSchemaLegal", "asl/block/model/dispatch/shared-tlsu.asl"),
            ("BundleSharedTMOVSharedNDToCubeFragmentForPE",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
            ("BundleSharedTMOVSharedNDToCubeLayout",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
            ("BundleSharedTMOVSharedNDToCubeRows",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/tile-execution.asl"),
        },
    },
    "BundleSharedTMOVSharedNDToCubeTypePairLegal": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-nd-to-cube.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedTMOVSharedNDToCubeFragmentForPE",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
        },
    },
    "BundleSharedTMOVSharedNDToCubeValue": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-nd-to-cube.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleSharedTMOVSharedNDToCube",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
        },
    },
    "ExecuteBundleSharedTMOVSharedNDToCube": {
        "before": [],
        "after": [("asl/block/model/dispatch/shared-tmov-nd-to-cube.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
    },
    "TileDataLayoutIsSharedNDToCube": {
        "before": [],
        "after": [("asl/block/model/state/control-state.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleOperationScalarBindingSchemaLegal",
             "asl/block/model/dispatch/scalar-schema.asl"),
            ("BundleSharedTMOVSharedNDToCubeSelected",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
            ("ResolveBundleTileDestinationsWithShapeAndTypeAndWriterEffects",
             "asl/block/model/dispatch/destination-shape.asl"),
            ("SelectedBundleTileDataAttributesLegal",
             "asl/block/model/dispatch/tile-schema.asl"),
        },
    },
}
TEXPDIF_LAYOUT_CLASSIFICATION = (
    "TEXPDIF RowMajor/CUBE_M16/CUBE_M32 Local contract "
    "(Issue #333 / ADR-TILE-0008)"
)
TEXPDIF_COMMON_HELPERS = {
    "ExecuteTileExpdif",
    "ResolveBundleTileDestinationsForOperation",
    "TileExpandExpdifTypePairLegal",
    "TileExpdifBundleGeometryMatches",
    "TileExpdifLogicalShapeMatch",
    "TileExpdifSourceOperationType",
    "TileExpdifSourcesLegal",
    "TileExpdifTypePairLegal",
    "TileExpdifValueWithTypesAndFlags",
    "TileOperationUsesClosedBinarySchema",
    "TileExpandValueWithTypesAndFlags",
}
TEXPDIF_COMMON_HELPER_PATHS = {
    "ExecuteTileExpdif": "asl/tile/model/execution/expdif.asl",
    "ResolveBundleTileDestinationsForOperation": "asl/block/model/dispatch/destination-operation.asl",
    "TileExpdifBundleGeometryMatches": "asl/tile/model/legality/expdif-operands.asl",
    "TileExpdifLogicalShapeMatch": "asl/tile/model/legality/expdif-operands.asl",
    "TileExpdifSourceOperationType": "asl/tile/model/legality/expdif-operands.asl",
    "TileExpdifSourcesLegal": "asl/tile/model/legality/expdif-operands.asl",
    "TileExpdifTypePairLegal": "asl/tile/model/legality/dtype-layout.asl",
    "TileExpdifValueWithTypesAndFlags": "asl/tile/model/execution/expdif.asl",
    "TileOperationUsesClosedBinarySchema": "asl/block/model/dispatch/binary-operation-classification.asl",
    "TileExpandValueWithTypesAndFlags": "asl/tile/model/execution/expansion.asl",
}
TLEA_LAYOUT_CLASSIFICATION = (
    "TLEA RowMajor/CUBE_M32 Local same-logical-shape contract "
    "(Issue #371 / ADR-TILE-0009)"
)
TLEA_NEW_HELPER_PATHS = {
    "TileLEABundleLogicalShapeMatches": "asl/tile/model/legality/lea-operands.asl",
    "TileLEAByteOffset": "asl/tile/model/execution/lea.asl",
    "TileLEAByteScale": "asl/tile/model/execution/lea.asl",
    "TileLEADestinationDataType": "asl/tile/model/legality/lea-operands.asl",
    "TileLEAElementBitsLegal": "asl/tile/model/legality/lea-operands.asl",
    "TileLEAExtendedIndex": "asl/tile/model/execution/lea.asl",
    "TileLEAIndexDataTypeLegal": "asl/tile/model/legality/lea-operands.asl",
    "TileLEASourceOperationType": "asl/tile/model/legality/lea-operands.asl",
}
TLEA_COMMON_HELPERS = set(TLEA_NEW_HELPER_PATHS) | {
    "BundleProducerEffectClassOfHandler",
    "ResolveBundleEffectiveDataType",
    "ResolveBundleTileDestinationsForOperation",
    "SelectedBundleClosedSchemasLegal",
    "TileOperationExecutionMaskEligible",
}
ISSUE371_B64_CLASSIFICATION = (
    "Local CUBE_M32 FP64/S64/U64 double-CELL and Local 64-bit applicability "
    "closure (Issue #371 / ADR-CUBE-0004/ADR-CUBE-0005/ADR-TILE-0009, "
    "baseline e182c9b70)"
)
ISSUE371_HELPER_DEFINITION_DELTAS = {
    "ReferenceCommonFloatingEndpoint": {
        "before": [("asl/arch/profile/reference-conversion.asl", set())],
        "after": [("asl/tile/model/numeric/reference-fixed-binary.asl", set())],
    },
    "ReferenceCommonReducedFloatingEncoding": {
        "before": [],
        "after": [("asl/tile/model/numeric/reference-fixed-binary.asl", set())],
    },
    "TileCubeDataTypeSupported": {
        "before": [("asl/tile/model/shape/cube-cell.asl", set())],
        "after": [("asl/tile/model/shape/cube-double-cell.asl", set())],
    },
    "TileA7DataTypeSupported": {
        "before": [],
        "after": [("asl/tile/model/legality/dtype-layout.asl", set())],
    },
    "TileF3DataTypeSupported": {
        "before": [],
        "after": [("asl/tile/model/legality/dtype-layout.asl", set())],
    },
    "TileCubeLayoutDataTypeSupported": {
        "before": [],
        "after": [("asl/tile/model/shape/cube-double-cell.asl", {"CUBE_M32", "CUBE_N8"})],
    },
    "TileCubeLogicalGroupsForPhysicalCells": {
        "before": [],
        "after": [("asl/tile/model/shape/cube-double-cell.asl", set())],
    },
    "TileCubeM32B64DataType": {
        "before": [],
        "after": [("asl/tile/model/shape/cube-double-cell.asl", set())],
    },
    "TileCubeM32B64PayloadIndex": {
        "before": [],
        "after": [("asl/tile/model/shape/cube-double-cell.asl", set())],
    },
    "TileCubeM32B64RawPlaneWord": {
        "before": [],
        "after": [("asl/tile/model/shape/cube-double-cell.asl", set())],
    },
    "TileCubeM32B64WithRawPlaneWord": {
        "before": [],
        "after": [("asl/tile/model/shape/cube-double-cell.asl", set())],
    },
    "TileCubePhysicalCellsPerLogicalGroup": {
        "before": [],
        "after": [("asl/tile/model/shape/cube-double-cell.asl", {"CUBE_M32"})],
    },
    "TileLayoutIsCube": {
        "before": [("asl/tile/model/shape/cube-cell.asl", {"CUBE_M16", "CUBE_M32", "CUBE_N8"})],
        "after": [("asl/tile/model/shape/cube-double-cell.asl", {"CUBE_M16", "CUBE_M32", "CUBE_N8"})],
    },
    "TileShuffleSelectedRow": {
        "before": [],
        "after": [("asl/tile/model/legality/layout-rearrangement.asl", {"CUBE_M32"})],
    },
}
ISSUE371_NUMERIC_REFERENCE_HELPERS = {
    "ReferenceCommonFloatingEndpoint",
    "ReferenceCommonReducedFloatingEncoding",
}
ISSUE371_HELPER_BODY_CHANGES = {
    "TileA9DataTypeSupported": "asl/tile/model/legality/dtype-layout.asl",
    "TileTTRIDataTypeSupported": "asl/tile/model/execution/generation.asl",
    "TileTTRIOneEncoding": "asl/tile/model/execution/generation.asl",
}
COMMON_PREFIXES = (
    "Tile", "Bundle", "CurrentBundle", "ResolveBundle", "ConfigureBundle",
    "ExecuteTile", "ExecuteBundle", "IndexedTLSU",
)
ISSUE395_VALUE_HANDLER_ROOTS = {
    "TCVTToValue", "TFMAWithDestinationValue", "TLEAToValue",
    "TGATHERToValue", "TGPR2TToValue", "TPERMUTEToValue", "TSHUFToValue",
    "TPACKToValue", "TUNPACKToValue", "TLOADToValue", "TCICubeToValue",
}
BUNDLE_PIPELINE_ROOTS = (
    "CompleteBundleAtWithAcceptedApplicabilityRules",
    "ExecuteBundleTileOperationWithAcceptedApplicabilityRules",
    "ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
    "ResolveBundleTileDestinationsForOperation",
    "ConfigureBundleTileDestination",
)
OPTIONAL_BUNDLE_PIPELINE_ROOTS = {
    # Introduced by Issue #395; older synthetic and pinned baseline fixtures do
    # not contain this split dispatch entrypoint.
    "ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
}
BASELINE_OBJECT = "577e7b06422d87ec09c925401b477b4e524eded3"
BASELINE_FIXTURE_PATH = ROOT / "spec/evidence/layout-relation-census-baseline-577e7b06422d87ec09c925401b477b4e524eded3.json"
# Prior exact-object fixture kept only as a derivation seed for the exact-34
# and Bias families (see _generate_baseline_fixture).  GMOV is deliberately
# NOT seeded: its frozen {RowMajor} value was an extraction artifact, and the
# ADR-MEM-0009 breaking disclosure (2026-09-15) records the true live
# baseline {ColumnMajor, NZ, RowMajor, ZN} with the ordinary-layout
# retirements classified explicitly.
HISTORICAL_BASELINE_FIXTURE_PATH = ROOT / "spec/evidence/layout-relation-census-baseline-ef2d23cdee03e74057099dc69943e8b909809ce0.json"
# This helper's CUBE_N8 branch is the accepted SUBVIEW representation
# closure; it was introduced as part of TileLocation retirement.  It is kept
# explicit so a generic helper cannot gain a non-portable layout by merely
# becoming reachable through the bundle dispatcher.
LOCATION_RETIREMENT_LAYOUT_HELPERS = {"BundleCubeSubviewDescriptorOf"}
# ADR-TILE-0010 (2026-09-15 amendment, Issue #233) authorizes the explicit
# physical-column decomposition of the CUBE geometry helpers: TCI
# CUBE_M16/CUBE_M32 expresses the physical column count independently of
# ValidCol, so each original wrapper delegates to a ``*ForColumns`` or
# ``*WithColumns`` variant that takes the physical columns directly.  The
# ``TileCubeStorageElements`` wrapper is retired because its only callers
# moved to the decomposed variant.
TCI_PHYSICAL_COLUMN_HELPERS = {
    "TileCubeCellCountForColumns",
    "TileCubeDescriptorShapeLegalWithColumns",
    "TileCubeGeometryLegalWithColumns",
    "TileCubeKRepeatForColumns",
    "TileCubeNRepeatForColumns",
    "TileCubeRequiredBytesForColumns",
    "TileCubeStorageElements",
    "TileCubeStorageElementsForColumns",
}
TCI_PHYSICAL_COLUMN_CLASSIFICATION = (
    "TCI explicit physical-column decomposition "
    "(ADR-TILE-0010 2026-09-15 amendment, Issue #233)"
)
# TileCubePayloadIndex is the shared CUBE cell-payload indexer whose CUBE_N8
# branch is inherited unchanged from the frozen baseline.  The amendment
# authorizes only its M16/M32 k_repeat sourcing from the physical column
# count; any growth of the non-portable layout set still fails closed.
TCI_PAYLOAD_INDEX_HELPERS = {"TileCubePayloadIndex"}
TCI_PAYLOAD_INDEX_CLASSIFICATION = (
    "TCI CUBE physical-column payload indexing "
    "(ADR-TILE-0010 2026-09-15 amendment, Issue #233)"
)
# ADR-TILE-0008's packed ordinary carrier and ADR-CUBE-0017's 2026-09-16
# amendment share one canonical X2 logical-column pairing.  Keep this helper
# set explicit so the row-local representation cannot become an unclassified
# common-helper change while unrelated layout growth still fails closed.
PACKED_X2_ROW_LOCAL_HELPERS = {
    "PackedTileDataTypeUsesRowLocalPairs",
    "PackedTileRowPairColumns",
    "PackedTileRowStorageBytes",
    "TileInfoWithPackedRowSlack",
    "TilePackedLinearIndex",
    "TilePackedRowPairIndex",
    "TilePackedRowSlackIndex",
    "TilePackedRowsHavePhysicalSlack",
}
PACKED_X2_ROW_LOCAL_CLASSIFICATION = (
    "TCVT packed-X2 row-local pairing "
    "(ADR-TILE-0008/ADR-CUBE-0017 2026-09-16 amendment, Issue #254)"
)
TCVT_PHYSICAL_SHAPE_HELPERS = {
    "BundleDestinationIsOrdinaryTCVT",
    "TileDataTypeAllowsOddPhysicalColumns",
    "TileDescriptorPhysicalShapeLegal",
    "TileStorageBytes",
    "TileStorageFitsCapacity",
}
TCVT_PHYSICAL_SHAPE_CLASSIFICATION = (
    "TCVT ordinary odd-column physical shape and capacity closure "
    "(ADR-TILE-0008/ADR-CUBE-0017 2026-09-16 amendment, Issue #254)"
)
# ADR-CUBE-0004 and ADR-TILE-0012 (2026-09-15 amendments, Issue #311)
# authorize CUBE reduction destinations to preserve the source's reduced-axis
# physical envelope independently of the valid rectangle.  Keep this helper
# set explicit so unrelated shared geometry changes continue to fail closed.
CUBE_REDUCTION_PHYSICAL_GEOMETRY_HELPERS = {
    "TileCubeCellCount",
    "TileCubeDescriptorShapeAndPhysicalLegal",
    "TileCubeKRepeat",
    "TileCubeNRepeat",
    "TileCubePhysicalCellCount",
    "TileCubePhysicalKRepeat",
    "TileCubePhysicalNRepeat",
    "TileCubePhysicalRequiredBytes",
    "TileCubePhysicalStorageElements",
    "TileCubeRequiredBytes",
    "TileReductionSourceCapacityLegal",
}
CUBE_REDUCTION_PHYSICAL_GEOMETRY_CLASSIFICATION = (
    "CUBE reduction physical-geometry decoupling "
    "(ADR-CUBE-0004/ADR-TILE-0012 2026-09-15 amendments, Issue #311)"
)
# Issue #339 closes Local Matrix CellReg auxiliary ownership and the
# descriptor-level CUBE_N8/U64 exception without broadening generic CUBE
# capability.  Keep the affected helper set explicit so the receipt records
# this accepted contract delta while unrelated helper changes still fail closed.
CUBE_AUX_CELLREG_HELPERS = {
    "BundleCubeTransportDataTypeSupported",
    "TileCubeCellColumns",
    "TileCubeLayoutDataTypeSupported",
    "TileMatrixAuxiliarySourceSchemaLegal",
    "TileMatrixBiasShapeLegal",
    "TileMatrixInfoBiasLegal",
    "TileMatrixLocalBiasSchemaLegal",
    "TileMatrixLocalRowMaxSchemaLegal",
    "TileMatrixLocalVectorParameterSchemaLegal",
}
CUBE_AUX_CELLREG_CLASSIFICATION = (
    "Local Matrix CellReg auxiliary and narrow CUBE_N8/U64 closure "
    "(Issue #339 / ADR-CUBE-0002..0006)"
)
# Issue #345 adds pure B.FPATR effective-type helpers for final-D reductions.
# They carry no layout relation; keep the allowlist strict so this semantic
# helper closure cannot authorize a new portable layout.
FPATR_EFFECTIVE_TYPE_HELPERS = {
    "BundleFPATREffectiveDataType",
    "BundleFPATRReductionDataTypeLegal",
}
FPATR_EFFECTIVE_TYPE_CLASSIFICATION = (
    "B.FPATR final-D effective data-type resolution (Issue #345 / ADR-NUM-0012)"
)
# Issue #360 adds Core-scoped GM obligation capture/TSTORE progress and
# actual-PE Shared request completion/eligibility helpers. Issue #341 extends
# that exact layout-neutral bookkeeping closure with participant-aware Local
# source selection and Shared publication pinning. These helpers are
# visible to this census because their names/call graph overlap the bundle and
# Tile execution roots, but they carry no portable-layout relation. Keep the
# exact owner paths, empty layout sets, and direct caller closure here so the
# accepted request bookkeeping cannot authorize unrelated layout edits.
ISSUE360_GM_OBLIGATION_HELPERS = {
    "BundleFirstGMSourceTile": {
        "before": [],
        "after": [("asl/block/model/dispatch/gm-obligation-dispatch.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTileOperationWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
        },
    },
    "BundleGMOVPESourceTile": {
        "before": [],
        "after": [("asl/block/model/dispatch/tlsu-gmov.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleGMOVCore4SourceReady", "asl/block/model/dispatch/tlsu-gmov.asl"),
            ("BundleGMOVPESourceAvailable", "asl/block/model/dispatch/tlsu-gmov.asl"),
            ("ExecuteBundleGMOVOperation", "asl/block/model/dispatch/tlsu-gmov.asl"),
        },
    },
    "BundleGMOVPESourcePayloadLive": {
        "before": [],
        "after": [("asl/block/model/dispatch/tlsu-gmov.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleGMOVCore4SourceReady", "asl/block/model/dispatch/tlsu-gmov.asl"),
        },
    },
    "BundleGMOVSourceParticipantMask": {
        "before": [],
        "after": [("asl/block/model/dispatch/tlsu-gmov.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleGMOVOperation", "asl/block/model/dispatch/tlsu-gmov.asl"),
        },
    },
    "BundleGMOVSourceSelectionIdentityMatches": {
        "before": [],
        "after": [("asl/block/model/dispatch/tlsu-gmov.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleGMOVCore4SourceReady", "asl/block/model/dispatch/tlsu-gmov.asl"),
            ("CaptureBundleGMOVSourceSelection", "asl/block/model/dispatch/tlsu-gmov.asl"),
            ("CompleteBundleGMOVSourceSelection", "asl/block/model/dispatch/tlsu-gmov.asl"),
        },
    },
    "BundleSharedPublicationAvailable": {
        "before": [],
        "after": [("asl/block/model/operands/shared-bindings.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/tile-execution.asl"),
        },
    },
    "BundleSharedStoreColumns": {
        "before": [("asl/block/model/dispatch/shared-tlsu.asl", set())],
        "after": [("asl/block/model/dispatch/shared-tlsu-helpers.asl", set())],
        "before_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
        "after_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
    },
    "BundleSharedStoreValidColumns": {
        "before": [("asl/block/model/dispatch/shared-tlsu.asl", set())],
        "after": [("asl/block/model/dispatch/shared-tlsu-helpers.asl", set())],
        "before_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
        "after_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
    },
    "BundleSharedStoreValidRows": {
        "before": [("asl/block/model/dispatch/shared-tlsu.asl", set())],
        "after": [("asl/block/model/dispatch/shared-tlsu-helpers.asl", set())],
        "before_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
        "after_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
        },
    },
    "BundleGMOVPESourceTileReady": {
        "before": [],
        "after": [("asl/block/model/dispatch/tlsu-gmov-helpers.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleGMOVCore4SourceReady", "asl/block/model/dispatch/tlsu-gmov.asl"),
            ("ExecuteBundleGMOVOperation", "asl/block/model/dispatch/tlsu-gmov.asl"),
        },
    },
    "BundleGMOVSourceDescriptorsMatch": {
        "before": [],
        "after": [("asl/block/model/dispatch/tlsu-gmov-helpers.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleGMOVCore4SourceReady", "asl/block/model/dispatch/tlsu-gmov.asl"),
        },
    },
    "BundleLocalGenerationSlotForDestination": {
        "before": [],
        "after": [("asl/block/model/operands/local-generation.asl", set())],
        "before_callers": {
            ("AbortBundleLocalGenerationsForBundle", "asl/block/model/operands/local-generation.asl"),
            ("BundleLocalGenerationQueueInsertionLegal", "asl/block/model/operands/local-generation.asl"),
            ("BundleLocalGenerationSlotForSource", "asl/block/model/operands/portable-carriers.asl"),
            ("CommitBundleLocalGeneration", "asl/block/model/operands/local-generation.asl"),
            ("ReuseBundleLocalGenerationDestination", "asl/block/model/operands/local-generation.asl"),
            ("ValidateBundleLocalGeneration", "asl/block/model/operands/local-generation.asl"),
        },
        "after_callers": {
            ("AbortBundleLocalGenerationsForBundle", "asl/block/model/operands/local-generation.asl"),
            ("BundleLocalGenerationQueueInsertionLegal", "asl/block/model/operands/local-generation.asl"),
            ("BundleLocalGenerationSlotForSource", "asl/block/model/operands/portable-carriers.asl"),
            ("CommitBundleLocalGenerationWithWriterEffects", "asl/block/model/operands/local-generation.asl"),
            # Issue #349's implicit PredicateCell MERGE source uses the same
            # exact Local generation identity lookup as encoded consumers.
            ("PrepareSelectedBundleExecutionMaskMerge", "asl/block/model/dispatch/execution-mask-schema.asl"),
            ("ReuseBundleLocalGenerationDestination", "asl/block/model/operands/local-generation.asl"),
            ("ValidateBundleLocalGenerationStructure", "asl/block/model/operands/local-generation.asl"),
            ("ValidateBundleLocalGenerationWritersWithWriterEffects", "asl/block/model/operands/local-generation-cube.asl"),
        },
    },
    "BundleLocalGenerationSlotForSource": {
        "before": [],
        "after": [("asl/block/model/operands/portable-carriers.asl", set())],
        "before_callers": {
            ("BundlePrepareConsumerSource", "asl/block/model/operands/portable-carriers.asl"),
        },
        "after_callers": {
            ("BundlePrepareConsumerSource", "asl/block/model/operands/portable-carriers.asl"),
            ("ExecuteBundleTileOperationWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
            ("RetireAtomicTStoreConsumerDependencies",
             "asl/block/model/operands/portable-carriers.asl"),
            ("TileStoreSourceGeneration", "asl/tile/model/memory/load-store.asl"),
        },
    },
    "BundleAtomicTStoreCurrentPENonparticipant": {
        "before": [],
        "after": [("asl/block/model/dispatch/tlsu-atomic-tstore.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/tile-execution.asl"),
        },
    },
    "BundleAtomicTStoreCurrentPESelected": {
        "before": [],
        "after": [("asl/block/model/dispatch/tlsu-atomic-tstore.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/tile-execution.asl"),
        },
    },
    "BundleAtomicTStoreSelected": {
        "before": [],
        "after": [("asl/block/model/dispatch/tlsu-atomic-tstore.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleAtomicTStoreCurrentPENonparticipant",
             "asl/block/model/dispatch/tlsu-atomic-tstore.asl"),
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/tile-execution.asl"),
            ("ExecuteBundleTileOperationWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
        },
    },
    "BundleSharedSubviewLegalForPE": {
        "before": [],
        "after": [("asl/block/model/operands/shared-generation.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleSharedSubviewLegal",
             "asl/block/model/operands/shared-generation.asl"),
            ("ExecuteBundleAtomicTSTOREOperation",
             "asl/block/model/dispatch/tlsu-atomic-tstore.asl"),
            ("MaterializeBundleSharedSubviewForPE",
             "asl/block/model/operands/shared-generation.asl"),
        },
    },
    "BundleSharedSubviewOffsetRawForPE": {
        "before": [("asl/block/model/operands/shared-generation.asl", set())],
        "after": [("asl/block/model/operands/shared-bindings.asl", set())],
        "before_callers": {
            ("BundleSharedSubviewLegal",
             "asl/block/model/operands/shared-generation.asl"),
            ("BundleSharedSubviewMatrixMetadataLegalForPE",
             "asl/block/model/dispatch/shared-cube-matrix.asl"),
            ("BundleSharedSubviewOffsetCellsForPE",
             "asl/block/model/operands/shared-generation.asl"),
        },
        "after_callers": {
            ("BundleSharedSubviewLegalForPE",
             "asl/block/model/operands/shared-generation.asl"),
            ("BundleSharedSubviewMatrixMetadataLegalForPE",
             "asl/block/model/dispatch/shared-cube-matrix.asl"),
            ("BundleSharedSubviewOffsetCellsForPE",
             "asl/block/model/operands/shared-bindings.asl"),
            ("BundleSharedTMOVSharedNDToCubeFragmentForPE",
             "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"),
        },
    },
    "ExecuteBundleAtomicTSTOREOperation": {
        "before": [],
        "after": [("asl/block/model/dispatch/tlsu-atomic-tstore.asl", {"RowMajor"})],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/tile-execution.asl"),
        },
    },
    "BundleTileGMRequestClass": {
        "before": [],
        "after": [("asl/block/model/dispatch/gm-obligation-dispatch.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTileOperationWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
        },
    },
    "BundleTileOperationHasGMEffect": {
        "before": [],
        "after": [("asl/block/model/dispatch/gm-obligation-dispatch.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTileOperationWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
        },
    },
    "BundleSharedGenerationRequestWaiting": {
        "before": [],
        "after": [("asl/block/model/operands/shared-generation-pe-requests.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleSharedTLSUOperation", "asl/block/model/dispatch/shared-tlsu.asl"),
            ("ExecuteBundleTileOperationWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
            ("RetireFailedEarlySharedGenerationRequest",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
        },
    },
    "BundleCurrentPEIsNonparticipantSharedAssembly": {
        "before": [],
        "after": [("asl/block/model/operands/shared-generation-pe-requests.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTileOperationWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
            ("PrepareSelectedBundleStage2",
             "asl/block/model/operands/subview-descriptor.asl"),
            ("ValidateSharedGenerationEarlyRetirementStructure",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
        },
    },
    "BundleSharedGenerationCompletionAvailableForCurrentPE": {
        "before": [],
        "after": [("asl/block/model/operands/shared-generation-pe-requests.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ConsumeBundleSharedGenerationCompletionForCurrentPE",
             "asl/block/model/operands/shared-generation-pe-requests.asl"),
            ("ExecuteBundleTileOperationWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
            ("PrepareSelectedBundleStage2",
             "asl/block/model/operands/subview-descriptor.asl"),
            ("ValidateSharedGenerationEarlyRetirementStructure",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
        },
    },
    "ExecuteBundleTileOperationWithAcceptedApplicabilityRules": {
        "before": [("asl/block/model/dispatch/tile-execution.asl", set())],
        "after": [("asl/block/model/dispatch/gm-obligation-dispatch.asl", set())],
        "before_callers": {
            ("CompleteBundleAtWithAcceptedApplicabilityRules", "asl/block/model/commit/validation.asl"),
            ("ExecuteBundleTileOperation", "asl/block/model/dispatch/tile-execution.asl"),
        },
        "after_callers": {
            ("CompleteBundleAtWithAcceptedApplicabilityRules", "asl/block/model/commit/validation.asl"),
            ("ExecuteBundleTileOperation", "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
        },
    },
    "ExecuteTileStoreSnapshot": {
        "before": [],
        "after": [("asl/tile/model/memory/load-store.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("TSTORE", "asl/tile/model/memory/load-store.asl"),
        },
    },
    "ExecuteTileStoreSnapshotProgress": {
        "before": [],
        "after": [("asl/tile/model/memory/load-store.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteTileStoreSnapshot", "asl/tile/model/memory/load-store.asl"),
            ("ProgressKernelGMObligationsForCore",
             "asl/tile/model/memory/gm-obligation-progress.asl"),
        },
    },
    "TileStoreFootprintIsValidated": {
        "before": [],
        "after": [("asl/tile/model/memory/load-store.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("TSTORE", "asl/tile/model/memory/load-store.asl"),
        },
    },
    "TileStoreHasActiveElements": {
        "before": [],
        "after": [("asl/tile/model/memory/load-store.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("TSTORE", "asl/tile/model/memory/load-store.asl"),
        },
    },
    "TileStoreSourceGeneration": {
        "before": [],
        "after": [("asl/tile/model/memory/load-store.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleAtomicTSTOREOperation",
             "asl/block/model/dispatch/tlsu-atomic-tstore.asl"),
            ("TSTOREFromValue",
             "asl/tile/memory-and-data-movement/regular/TSTORE.asl"),
        },
    },
}
ISSUE360_GM_OBLIGATION_HELPER_CLASSIFICATION = (
    "Issue #360/#341 Core-scoped GM, source-lifetime, and Shared request plumbing "
    "(layout-neutral)"
)
# Issue #277/#349 adds a carrier-independent ExecutionMask to existing Local
# CUBE operations. These definitions enter or leave the shared-helper closure
# without changing any operation's accepted layout tuple or same-layout
# relation. Keep the exact owner paths and lexical layout domains here so an
# unrelated helper, relocation, duplicate, or layout-bearing mutation still
# fails closed. Current meaning is owned by ADR-TILE-0008 and
# PTO-TILE-MODEL-EXECUTION-MASK-APPLICABILITY-001.
RECONCILIATION_HELPER_DELTAS = {'BundleEffectiveTStoreColumns': {'after': [('asl/block/model/dispatch/tile-instruction-operands.asl',
                                             set())],
                                  'after_callers': {('BundleTileInstructionOperands',
                                                     'asl/block/model/dispatch/tile-instruction-operands.asl'),
                                                    ('ExecuteBundleNormalLocalTSTORE',
                                                     'asl/block/model/dispatch/tile-instruction-operands.asl')},
                                  'before': [],
                                  'before_callers': set()},
 'BundleGMOVPeerWord': {'after': [('asl/block/model/dispatch/tlsu-gmov.asl', set())],
                        'after_callers': {('CaptureBundleGMOVSourceSelection',
                                           'asl/block/model/dispatch/tlsu-gmov.asl'),
                                          ('ExecuteBundleGMOVOperation',
                                           'asl/block/model/dispatch/tlsu-gmov.asl')},
                        'before': [],
                        'before_callers': set()},
 'ExecuteBundleNormalLocalTSTORE': {'after': [('asl/block/model/dispatch/tile-instruction-operands.asl',
                                               {'RowMajor'})],
                                    'after_callers': {('ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules',
                                                       'asl/block/model/dispatch/tile-execution.asl')},
                                    'before': [],
                                    'before_callers': set()},
 'TileExpdifValueWithFlags': {'after': [('asl/tile/model/execution/expdif.asl', set())],
                              'after_callers': {('TileExpdifValueWithTypesAndFlags',
                                                 'asl/tile/model/execution/expdif.asl')},
                              'before': [],
                              'before_callers': set()},
 'TileMatrixAccumulatorDestinationLegal': {'after': [],
                                           'after_callers': set(),
                                           'before': [('asl/tile/model/legality/matrix-shape.asl', set())],
                                           'before_callers': {('TileOperandsLegal_TMATMUL_ACC',
                                                               'asl/tile/model/legality/matrix-shape.asl'),
                                                              ('TileOperandsLegal_TMATMUL_MX_ACC',
                                                               'asl/tile/model/legality/matrix-shape.asl')}},
 'TileMatrixMXInputTypesLegal': {'after': [('asl/tile/model/legality/matrix-functions.asl', set())],
                                 'after_callers': {('ExecuteBundleTMATMULOperation',
                                                    'asl/block/model/dispatch/cube-tmatmul.asl')},
                                 'before': [],
                                 'before_callers': set()},
 'TileMatrixResultShapeLegal': {'after': [('asl/tile/model/legality/matrix-shape.asl', set())],
                                'after_callers': {('TileMatrixDestinationLegal',
                                                   'asl/tile/model/legality/matrix-shape.asl'),
                                                  ('TileOperandsLegal_TMATMUL_ACC',
                                                   'asl/tile/model/legality/matrix-shape.asl'),
                                                  ('TileOperandsLegal_TMATMUL_MX_ACC',
                                                   'asl/tile/model/legality/matrix-shape.asl')},
                                'before': [],
                                'before_callers': set()},
 'TileNarrowArithmeticDataType': {'after': [('asl/tile/model/numeric/reference-conversion.asl', set())],
                                  'after_callers': {('ReferenceTileNarrowBinary',
                                                     'asl/tile/model/numeric/reference-conversion.asl'),
                                                    ('ReferenceTileUnaryFinite',
                                                     'asl/tile/model/numeric/reference-conversion.asl'),
                                                    ('TileProfileBinaryWithFlags',
                                                     'asl/tile/model/execution/elementwise.asl')},
                                  'before': [],
                                  'before_callers': set()},
 'TileProfileBinary': {'after': [],
                       'after_callers': set(),
                       'before': [('asl/tile/model/execution/elementwise.asl', set())],
                       'before_callers': {('ExecuteTileBinary', 'asl/tile/model/execution/elementwise.asl')}},
 'TileScalarBinaryDataTypeSupported': {'after': [('asl/tile/model/legality/dtype-layout.asl', set())],
                                       'after_callers': {('SelectedBundleClosedTileScalarBinarySchemaLegal',
                                                          'asl/block/model/dispatch/tile-scalar-schema.asl'),
                                                         ('TADDSDataTypeLegal',
                                                          'asl/tile/tile-scalar-and-immediate/arithmetic/TADDS.asl'),
                                                         ('TDIVSDataTypeLegal',
                                                          'asl/tile/tile-scalar-and-immediate/arithmetic/TDIVS.asl'),
                                                         ('TileOperandsLegal_ExecuteTileScalar',
                                                          'asl/tile/model/legality/operand-schema.asl'),
                                                         ('TileOperandsLegal_ExecuteTileScalarToValue',
                                                          'asl/tile/model/legality/destination-value.asl')},
                                       'before': [],
                                       'before_callers': set()}}

EXECUTION_MASK_HELPER_DEFINITION_DELTAS = {
    "BundleExecutionMaskActiveAt": {
        "before": [],
        "after": [("asl/tile/model/execution/execution-mask-state.asl", set())],
    },
    "BundleExecutionMaskHasActiveCoordinate": {
        "before": [],
        "after": [("asl/tile/model/execution/execution-mask-state.asl", set())],
    },
    "BundleExecutionMaskCoordinateBit": {
        "before": [],
        "after": [("asl/tile/model/execution/execution-mask-state.asl", set())],
    },
    "BundleExecutionMaskDataAttributesLegal": {
        "before": [],
        "after": [("asl/block/model/dispatch/command-data-attributes.asl", LOCAL_CUBE_LAYOUTS)],
    },
    "BundleExecutionMaskCoordinateLayout": {
        "before": [],
        "after": [("asl/block/model/dispatch/execution-mask-schema.asl", set())],
    },
    "BundleExecutionMaskCoordinateSourceOrdinal": {
        "before": [],
        "after": [("asl/block/model/dispatch/execution-mask-schema.asl", set())],
    },
    "BundleExecutionMaskCoordinateValidColumns": {
        "before": [],
        "after": [("asl/block/model/dispatch/execution-mask-schema.asl", set())],
    },
    "BundleExecutionMaskCoordinateValidRows": {
        "before": [],
        "after": [("asl/block/model/dispatch/execution-mask-schema.asl", set())],
    },
    "BundleExecutionMaskDestinationValue": {
        "before": [],
        "after": [("asl/tile/model/execution/execution-mask-state.asl", set())],
    },
    "BundleExecutionMaskGPRBindingSchemaLegal": {
        "before": [],
        "after": [("asl/block/model/dispatch/scalar-schema.asl", LOCAL_CUBE_LAYOUTS)],
    },
    "BundleExecutionMaskGPRCarrierShapeLegal": {
        "before": [],
        "after": [("asl/block/model/dispatch/execution-mask-schema.asl", LOCAL_CUBE_LAYOUTS)],
    },
    "BundleExecutionMaskGPRSourceSelector": {
        "before": [],
        "after": [("asl/block/model/dispatch/scalar-schema.asl", set())],
    },
    "BundleExecutionMaskGPRWordCount": {
        "before": [],
        "after": [("asl/block/model/dispatch/scalar-schema.asl", {"CUBE_M32"})],
    },
    "BundleExecutionMaskLocalTileSourceCount": {
        "before": [],
        "after": [("asl/block/model/dispatch/execution-mask-schema.asl", set())],
    },
    "BundleExecutionMaskOrdinaryTileSourceCount": {
        "before": [],
        "after": [("asl/block/model/dispatch/execution-mask-schema.asl", set())],
    },
    "BundleExecutionMaskOperationGPRSourceCount": {
        "before": [],
        "after": [("asl/block/model/dispatch/scalar-schema.asl", set())],
    },
    "BundleExecutionMaskTileCarrierPresent": {
        "before": [],
        "after": [("asl/block/model/dispatch/execution-mask-schema.asl", set())],
    },
    "BundleExecutionMaskTileCarrierSchemaLegal": {
        "before": [],
        "after": [("asl/block/model/dispatch/execution-mask-schema.asl", set())],
    },
    "BundleExecutionMaskTileSourceAt": {
        "before": [],
        "after": [("asl/block/model/dispatch/execution-mask-schema.asl", set())],
    },
    "BundleTileInstructionOperands": {
        "before": [("asl/block/model/dispatch/tile-schema.asl", set())],
        "after": [("asl/block/model/dispatch/tile-instruction-operands.asl", LOCAL_CUBE_LAYOUTS | {"RowMajor"})],
    },
    "ExecuteTileCompareCellAs": {
        "before": [("asl/tile/model/execution/comparison.asl", set())],
        "after": [("asl/tile/model/execution/execution-mask-comparison.asl", set())],
    },
    "ExecuteTileCompareCellScalarAs": {
        "before": [("asl/tile/model/execution/comparison.asl", set())],
        "after": [("asl/tile/model/execution/execution-mask-comparison.asl", set())],
    },
    "IndexedTLSUExecutionMaskContentsDefined": {
        "before": [],
        "after": [("asl/tile/model/legality/memory-schema.asl", set())],
    },
    "TileBroadcastPayloadNonzero": {
        "before": [("asl/tile/model/legality/allocation-capacity.asl", set())],
        "after": [],
    },
    "TileCellRearrangementByteHasActiveCoordinate": {
        "before": [],
        "after": [("asl/tile/model/legality/layout-rearrangement.asl", set())],
    },
    "TileCellRearrangementElementWordIndex": {
        "before": [],
        "after": [("asl/tile/model/legality/layout-rearrangement.asl", set())],
    },
    "TileCellRearrangementValidRegionDefined": {
        "before": [("asl/tile/model/legality/layout-rearrangement.asl", set())],
        "after": [],
    },
    "TileReadCellWord": {
        "before": [("asl/tile/model/execution/rearrangement.asl", set())],
        "after": [],
    },
    "TileCubePredicateGPRBit": {
        "before": [("asl/tile/model/execution/predicate-carriers.asl", set())],
        "after": [("asl/tile/model/execution/execution-mask-state.asl", {"CUBE_M32"})],
    },
    "TileElementDefined": {
        "before": [],
        "after": [("asl/tile/model/definedness/elements.asl", set())],
    },
    "TileElementwiseSourceContentsDefined": {
        "before": [("asl/tile/model/legality/operand-schema.asl", set())],
        "after": [("asl/tile/model/legality/execution-mask-source-schema.asl", set())],
    },
    "TileElementwiseSourceEncodingsValid": {
        "before": [("asl/tile/model/legality/operand-schema.asl", set())],
        "after": [("asl/tile/model/legality/execution-mask-source-schema.asl", set())],
    },
    "TileElementwiseSourceEncodingsValidAs": {
        "before": [("asl/tile/model/legality/operand-schema.asl", set())],
        "after": [("asl/tile/model/legality/execution-mask-source-schema.asl", set())],
    },
    "TileExecutionMaskPredicateGPRResult": {
        "before": [],
        "after": [("asl/tile/model/execution/predicate-carriers.asl", set())],
    },
    "TileExecutionMaskPredicateCellShapeLegal": {
        "before": [],
        "after": [("asl/tile/model/legality/predicate-carriers.asl", LOCAL_CUBE_LAYOUTS)],
    },
    "TilePredicateCellOperationValuesLegal": {
        "before": [],
        "after": [("asl/tile/model/legality/predicate-carriers.asl", set())],
    },
    "TileExpansionBroadcastElementsLegalAs": {
        "before": [],
        "after": [("asl/tile/model/legality/reduction-and-expansion.asl", set())],
    },
    "TileExpansionBroadcastNonzero": {
        "before": [],
        "after": [("asl/tile/model/legality/reduction-and-expansion.asl", set())],
    },
    "TileOperationExecutionMaskEligible": {
        "before": [],
        "after": [("asl/tile/model/execution/predicate-carriers.asl", set())],
    },
    "TilePackedRowPaddingColumn": {
        "before": [],
        "after": [("asl/tile/model/definedness/packed-boundary.asl", set())],
    },
}
EXECUTION_MASK_HELPER_BODY_CHANGES = {
    "ExecuteTileFillScalar": (
        "asl/tile/model/execution/elementwise.asl", set(),
    ),
    "ExecuteTileSelectAs": (
        "asl/tile/model/execution/comparison.asl", set(),
    ),
    "ExecuteTileSelectScalarAs": (
        "asl/tile/model/execution/comparison.asl", set(),
    ),
    "TileGatherReferencesLegal": (
        "asl/tile/model/legality/indexed-rearrangement.asl", set(),
    ),
    "TileReductionAndExpansionSourceContentsDefined": (
        "asl/tile/model/legality/reduction-and-expansion.asl", set(),
    ),
    "TileReductionAndExpansionSourceLegal": (
        "asl/tile/model/legality/reduction-and-expansion.asl", {"RowMajor"},
    ),
}
EXECUTION_MASK_HELPER_CLASSIFICATION = (
    "Local CUBE ExecutionMask support (Issues #277/#349, ADR-TILE-0008, "
    "PTO-TILE-MODEL-EXECUTION-MASK-APPLICABILITY-001)"
)
# Issue #349 also admits U8 PredicateCell logical/select consumers and
# Local-generation continuation masks. Keep those newly reachable helpers in
# a separate exact owner/layout/caller inventory: their CUBE_M16/CUBE_M32
# domain is deliberately limited to the existing Local contract.
ISSUE349_PREDICATECELL_CLASSIFICATION = (
    "Issue #349 U8 PredicateCell composition and Local-generation continuity "
    "(ADR-TILE-0008; layout-neutral except the existing M16/M32 predicate domain)"
)
ISSUE349_PREDICATECELL_HELPER_DEFINITION_DELTAS = {
    "BundleLocalGenerationMaskSubset": {
        "before": [],
        "after": [("asl/block/model/operands/local-generation-cube.asl", set())],
        "before_callers": {
            ("BundleLocalGenerationDescriptorMatches",
             "asl/block/model/operands/local-generation.asl"),
            ("ValidateBundleLocalGeneration",
             "asl/block/model/operands/local-generation.asl"),
        },
        "after_callers": {
            ("BundleLocalGenerationDescriptorMatches",
             "asl/block/model/operands/local-generation.asl"),
            ("ResolveBundlePredicateDestination",
             "asl/block/model/dispatch/predicate-destination.asl"),
            ("ValidateBundleLocalGenerationStructure",
             "asl/block/model/operands/local-generation.asl"),
        },
    },
    "TilePredicateCellInfoDescriptorLegal": {
        "before": [],
        "after": [("asl/tile/model/legality/predicate-carriers.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("TilePredicateCellDescriptorLegal",
             "asl/tile/model/legality/predicate-carriers.asl"),
            ("TilePredicateLogicalOperandsLegal",
             "asl/tile/model/legality/operand-schema.asl"),
        },
    },
    "TilePredicateCellSelectShapeMatchesNumericAs": {
        "before": [],
        "after": [("asl/tile/model/legality/predicate-carriers.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("SelectedBundleClosedTSELSSchemaLegal",
             "asl/block/model/dispatch/tile-scalar-schema.asl"),
            ("SelectedBundleClosedTSELSchemaLegal",
             "asl/block/model/dispatch/comparison-schema.asl"),
            ("TileOperandsLegal_ExecuteTileSelectAs",
             "asl/tile/model/legality/operand-schema.asl"),
            ("TileOperandsLegal_ExecuteTileSelectScalarAs",
             "asl/tile/model/legality/operand-schema.asl"),
            ("TileOperandsLegal_ExecuteTileSelectScalarToValue",
             "asl/tile/model/legality/destination-value-operations.asl"),
            ("TileOperandsLegal_ExecuteTileSelectToValue",
             "asl/tile/model/legality/destination-value-operations.asl"),
        },
    },
    "TilePredicateLogicalOperandsLegal": {
        "before": [],
        "after": [("asl/tile/model/legality/operand-schema.asl", LOCAL_CUBE_LAYOUTS)],
        "before_callers": set(),
        "after_callers": {
            ("TileOperandsLegal_ExecuteTileBinary",
             "asl/tile/model/legality/operand-schema.asl"),
            ("TileOperandsLegal_ExecuteTileBinaryToValue",
             "asl/tile/model/legality/destination-value.asl"),
        },
    },
}
# Issue #374 changes cooperative Shared Matrix execution views while preserving
# the portable Local layout inventory. The private right-primary view may use
# ColumnMajor only as an internal dense representation for packed four-bit
# data; published Shared descriptors remain RowMajor and Local operands keep
# their existing layout domains. Keep the helper owners, call sites, and
# internal layout footprint exact so this exception cannot widen operation
# layouts or authorize an unrelated ColumnMajor source.
ISSUE374_SHARED_MATRIX_CLASSIFICATION = (
    "Issue #374 cooperative Shared Matrix logical views and packed-even rule "
    "(ADR-CUBE-0007/0003/0009/0012)"
)
ISSUE374_SHARED_MATRIX_HELPER_DEFINITION_DELTAS = {
    "BundleMatrixCooperativeInfosMatchDimensions": {
        "before": [],
        "after": [(
            "asl/block/model/dispatch/matrix-scale.asl", set(),
        )],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTMATMULOperation", "asl/block/model/dispatch/cube-tmatmul.asl"),
        },
    },
    "BundleMatrixCooperativeScalesLegal": {
        "before": [],
        "after": [(
            "asl/block/model/dispatch/matrix-scale.asl", {"CUBE_M32", "RowMajor"},
        )],
        "before_callers": set(),
        "after_callers": {
            ("ExecuteBundleTMATMULOperation", "asl/block/model/dispatch/cube-tmatmul.asl"),
        },
    },
    "BundleMatrixPrivateSharedViewLegal": {
        "before": [],
        "after": [(
            "asl/block/model/dispatch/shared-cube-matrix.asl",
            {"ColumnMajor", "RowMajor"},
        )],
        "before_callers": set(),
        "after_callers": {
            ("BundleMatrixCooperativeInfosMatchDimensions",
             "asl/block/model/dispatch/matrix-scale.asl"),
            ("BundleMatrixCooperativeScalesLegal",
             "asl/block/model/dispatch/matrix-scale.asl"),
        },
    },
    "TileMatrixInfosMatchDimensions": {
        "before": [(
            "asl/tile/model/legality/matrix-shape.asl", set(),
        )],
        "after": [],
        "before_callers": {
            ("ExecuteBundleTMATMULOperation", "asl/block/model/dispatch/cube-tmatmul.asl"),
        },
        "after_callers": set(),
    },
}
# Issue #207 adds the selected-CUBE row-expansion byte-offset selector. Keep
# these helpers under their own classification so the census does not attribute
# their provenance to the separate ExecutionMask decision above.
ROW_EXPANSION_BROADCAST_HELPER_DEFINITION_DELTAS = {
    "TileExpansionBroadcastByteOffset": {
        "before": [],
        "after": [("asl/tile/model/legality/reduction-and-expansion.asl", set())],
    },
    "TileExpansionBroadcastSelectorLegal": {
        "before": [],
        "after": [("asl/tile/model/legality/reduction-and-expansion.asl",
                   {"CUBE_M16", "CUBE_M32", "RowMajor"})],
    },
    "TileExpansionBroadcastSlot": {
        "before": [],
        "after": [("asl/tile/model/legality/reduction-and-expansion.asl", {"RowMajor"})],
        "after_issue371": [("asl/tile/model/legality/reduction-and-expansion.asl",
                            {"CUBE_M32", "RowMajor"})],
        "classification_issue371": (
            "Issue #207 selected-CUBE row-expansion byte-offset selector plus "
            "Issue #371 M32-only b64 broadcast slot"
        ),
    },
}
ROW_EXPANSION_BROADCAST_HELPER_CLASSIFICATION = (
    "Issue #207 selected-CUBE row-expansion byte-offset selector support"
)
# Issue #323 makes the generic Local M16/M32 one-physical-M-block invariant
# authoritative and removes the reduction-local duplicate row-limit helper.
# Keep these names explicit so the census records the owner change while
# unrelated common-helper mutations continue to fail closed.
LOCAL_SINGLE_M_BLOCK_HELPERS = {
    "TileCubeStorageRows",
    "TileReductionAndExpansionRowLimitLegal",
}
LOCAL_SINGLE_M_BLOCK_CLASSIFICATION = (
    "Local M16/M32 single-physical-M-block geometry "
    "(ADR-CUBE-0004/ADR-TILE-0012/ADR-CUBE-0012 2026-09-17 amendments, Issue #323)"
)
INDEXED_TLSU_HELPERS = {
    "IndexedTLSUDataShapeMatchesIndex",
    "IndexedTLSUIndexDataTypeLegal",
    "IndexedTLSULayoutSupported",
    "IndexedTLSUMemoryIndexDataTypeLegal",
    "IndexedTLSUNumericContentsDefined",
    "IndexedTLSUNumericDescriptorLegal",
    "IndexedTLSUOrdinaryTransferDataTypeLegal",
    "IndexedTLSUPhysicalShapeLegal",
    "IndexedTLSUPredicateDescriptorLegal",
    "IndexedTLSUPredicateValuesLegal",
    "TileIndexLinearElementIndex",
    "TileIndexedTLSURow",
    "TileMemoryIndexedStridedAddress",
}
INDEXED_TLSU_CLASSIFICATION = (
    "indexed TLSU byte-displacement and Local layout closure "
    "(ADR-MEM-0009 2026-09-16 amendment, Issue #301)"
)
INDEXED_TLSU_RANGE_HELPER_CLASSIFICATION = (
    "indexed TLSU range descriptor and complete-bundle schema "
    "(ADR-MEM-0011 / ADR-BLOCK-0005, Issue #414)"
)
INDEXED_TLSU_RANGE_HELPER_DEFINITION_DELTAS = {
    "BundleIndexedTLSUCurrentPEBoundsOrdered": {
        "before": [],
        "after": [("asl/block/model/dispatch/indexed-tlsu-range-schema.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleOperationGPRBindingValuesLegal",
             "asl/block/model/dispatch/scalar-schema.asl"),
        },
    },
    "BundleIndexedTLSUCurrentPEParticipates": {
        "before": [],
        "after": [("asl/block/model/dispatch/indexed-tlsu-range-schema.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleIndexedTLSUCurrentPEBoundsOrdered",
             "asl/block/model/dispatch/indexed-tlsu-range-schema.asl"),
        },
    },
    "BundleIndexedTLSURangeDescriptorPresent": {
        "before": [],
        "after": [("asl/block/model/dispatch/indexed-tlsu-range-schema.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleIndexedTLSUCurrentPEBoundsOrdered",
             "asl/block/model/dispatch/indexed-tlsu-range-schema.asl"),
            ("BundleIndexedTLSURangeMaskCommandAllowed",
             "asl/block/model/dispatch/indexed-tlsu-range-command-stream.asl"),
            ("BundleIndexedTLSURangeMaskSecondPending",
             "asl/block/model/dispatch/indexed-tlsu-range-schema.asl"),
            ("BundleMarkIndexedTLSURangeMaskSecondPending",
             "asl/block/model/dispatch/indexed-tlsu-range-command-stream.asl"),
            ("BundleOperationGPRInputCount",
             "asl/block/model/dispatch/bundle-gpr-input-count.asl"),
            ("BundleOperationScalarBindingSchemaLegal",
             "asl/block/model/dispatch/scalar-schema.asl"),
        },
    },
    "BundleOperationGPRInputCount": {
        "before": [("asl/block/model/dispatch/scalar-schema.asl", set())],
        "after": [("asl/block/model/dispatch/bundle-gpr-input-count.asl", set())],
        "before_callers": {
            ("BundleOperationGPRBindingValuesLegal",
             "asl/block/model/dispatch/scalar-schema.asl"),
            ("BundleOperationScalarBindingSchemaLegal",
             "asl/block/model/dispatch/scalar-schema.asl"),
        },
        "after_callers": {
            ("BundleExecutionMaskOperationGPRSourceCount",
             "asl/block/model/dispatch/scalar-schema.asl"),
            ("BundleOperationGPRBindingValuesLegal",
             "asl/block/model/dispatch/scalar-schema.asl"),
            ("BundleOperationScalarBindingSchemaLegal",
             "asl/block/model/dispatch/scalar-schema.asl"),
        },
    },
    "BundleOperationUsesIndexedTLSU": {
        "before": [],
        "after": [("asl/block/model/dispatch/indexed-tlsu-range-schema.asl", set())],
        "before_callers": set(),
        "after_callers": {
            ("BundleIndexedTLSURangeDescriptorPresent",
             "asl/block/model/dispatch/indexed-tlsu-range-schema.asl"),
            ("BundleIndexedTLSURangeMaskCommandAllowed",
             "asl/block/model/dispatch/indexed-tlsu-range-command-stream.asl"),
            ("BundleIndexedTLSURangeMaskSecondPending",
             "asl/block/model/dispatch/indexed-tlsu-range-schema.asl"),
            ("BundleMarkIndexedTLSURangeMaskSecondPending",
             "asl/block/model/dispatch/indexed-tlsu-range-command-stream.asl"),
            ("BundleOperationGPRBindingValuesLegal",
             "asl/block/model/dispatch/scalar-schema.asl"),
            ("BundleOperationScalarBindingSchemaLegal",
             "asl/block/model/dispatch/scalar-schema.asl"),
            ("ExecuteBundleTileOperationWithAcceptedApplicabilityRules",
             "asl/block/model/dispatch/gm-obligation-dispatch.asl"),
        },
    },
}

# ADR-GOV-0012 (Issue #282) removes the reference/target profile concept and
# folds every selected ``implementation func`` body into its owning ASL unit.
# The helpers below only change their definition owner; their portable layout
# relations are unchanged, so unrelated common-helper movement still fails
# closed through the UNCLASSIFIED path.
PROFILE_FOLD_HELPERS = {
    "ReferenceCommonFloatingEndpoint",
    "TileExponential",
    "TileLogarithm",
    "TileProfileConvert",
    "TileProfileFloatingCompare",
    "TileProfileFloatingModulo",
    "TileProfileFloatingModuloFlags",
    "TileProfileFusedInvalidResult",
    "TileProfileFusedMultiplyAdd",
    "TileProfileMixedExpdifFP32",
    "TileProfilePredicateNullGPRPadding",
    "TileProfileReductionInitial",
    "TileProfileUnary",
    "TileReciprocal",
    "TileReciprocalSquareRoot",
    "TileSquareRoot",
    "TileUnaryValue",
}
PROFILE_FOLD_CLASSIFICATION = (
    "reference/target profile concept removal: selected implementation folded "
    "into its owning ASL unit (ADR-GOV-0012, Issue #282)"
)


def git(*args: str) -> str:
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True, stderr=subprocess.PIPE)


def _resolved_ref(ref: str) -> str:
    if ref in {"working-tree", "fixture-baseline", "fixture-candidate"}:
        return ref
    try:
        return git("rev-parse", "--verify", ref).strip()
    except subprocess.CalledProcessError:
        return ref


def _git_text(ref: str, path: str) -> str:
    if ref == "working-tree":
        local = ROOT / path
        return local.read_text(encoding="utf-8") if local.is_file() else ""
    try:
        return git("show", f"{ref}:{path}")
    except subprocess.CalledProcessError:
        return ""


def _ref_texts(ref: str, paths: Iterable[str]) -> dict[str, str]:
    paths = list(paths)
    if ref == "working-tree":
        return {p: ((ROOT / p).read_text(encoding="utf-8") if (ROOT / p).is_file() else "") for p in paths}
    process = subprocess.run(
        ["git", "cat-file", "--batch"], cwd=ROOT,
        input="".join(f"{ref}:{p}\n" for p in paths).encode(),
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True,
    )
    output = io.BytesIO(process.stdout)
    result: dict[str, str] = {}
    for path in paths:
        header = output.readline()
        if not header:
            result[path] = ""
            continue
        fields = header.split()
        if len(fields) < 3 or fields[1] == b"missing":
            result[path] = ""
            continue
        data = output.read(int(fields[2]))
        output.readline()
        result[path] = data.decode("utf-8")
    return result


def source_paths(baseline: str, candidate: str) -> list[str]:
    old = set(git("ls-tree", "-r", "--name-only", baseline, "asl").splitlines())
    if candidate == "working-tree":
        new = {p.relative_to(ROOT).as_posix() for p in (ROOT / "asl").rglob("*.asl")}
    else:
        new = set(git("ls-tree", "-r", "--name-only", candidate, "asl").splitlines())
    return sorted(old | new)


def instruction_metadata(content: str) -> dict[str, Any] | None:
    marker = "// PTO-INSTRUCTION: "
    for line in content.splitlines():
        if line.startswith(marker):
            return json.loads(line[len(marker):])
    return None


def ndf_text(content: str) -> str:
    lines = content.splitlines()
    begin = next((i for i, line in enumerate(lines) if line.startswith("// NDF-BEGIN:")), None)
    end = next((i for i, line in enumerate(lines) if line.startswith("// NDF-END:")), None)
    return "\n".join(lines[begin:end + 1]) if begin is not None and end is not None and end >= begin else ""


def _metadata_map(source_map: dict[str, str]) -> tuple[list[tuple[str, dict[str, Any]]], list[str]]:
    result: list[tuple[str, dict[str, Any]]] = []
    errors: list[str] = []
    for path, content in sorted(source_map.items()):
        if not content:
            continue
        try:
            meta = instruction_metadata(content)
        except json.JSONDecodeError as exc:
            errors.append(f"{path}: malformed PTO-INSTRUCTION JSON: {exc}")
            continue
        is_instruction_path = (
            path.startswith("asl/tile/")
            and not path.startswith("asl/tile/model/")
            and path.endswith(".asl")
        )
        if isinstance(meta, dict) and isinstance(meta.get("mnemonic"), str):
            result.append((path, meta))
        elif is_instruction_path:
            errors.append(f"{path}: missing authoritative PTO-INSTRUCTION mnemonic")
    return result, errors


def _is_tile_metadata(path: str, meta: dict[str, Any]) -> bool:
    return meta.get("surface") == "tile" or path.startswith("asl/tile/")


def _operand_role_is_layout_bearing(operand: dict[str, Any]) -> bool:
    field = operand.get("field")
    if not isinstance(field, str):
        return False
    if not field.startswith(("source", "destination")):
        return False
    return True


def _catalog_legality_handler(meta: dict[str, Any]) -> str | None:
    records = meta.get("catalog_records")
    if isinstance(records, list) and len(records) == 1 and isinstance(records[0], dict):
        value = records[0].get("legality_handler")
        if isinstance(value, str):
            return value
    return None


def _layout_role_exclusion_reason(meta: dict[str, Any], operand: dict[str, Any]) -> str | None:
    """Return an authoritative reason for excluding a Tile-looking role.

    TGPR2T's source fields are ordered GPR planes, despite their catalog field
    spelling.  This is a field-level exclusion justified by the authoritative
    operand role and block contract; all other Tile source/destination fields,
    including GM, predicate, mask, and index Tiles, remain layout-bearing.
    """
    field, role = operand.get("field"), operand.get("role", "")
    if not isinstance(field, str) or not isinstance(role, str):
        return None
    contract = json.dumps(meta.get("contract", {}), sort_keys=True)
    if field.startswith("source") and re.search(r"ordered\s+source-only\s+GPR", contract, re.IGNORECASE):
        return f"authoritative contract.operands.role identifies {role} as an ordered source-only GPR plane, not a Tile"
    return None


def _layout_roles(meta: dict[str, Any], path: str = "") -> tuple[list[dict[str, str]], list[str]]:
    records = meta.get("catalog_records")
    if not isinstance(records, list) or len(records) != 1:
        return [], [f"{path}: expected exactly one catalog_record"]
    operands = records[0].get("operands")
    if not isinstance(operands, list):
        return [], [f"{path}: missing authoritative operand inventory"]
    result: list[dict[str, str]] = []
    seen: set[str] = set()
    errors: list[str] = []
    for operand in operands:
        if not isinstance(operand, dict):
            errors.append(f"{path}: malformed operand inventory entry")
            continue
        field = operand.get("field")
        role = operand.get("role")
        if not isinstance(field, str) or not isinstance(role, str):
            errors.append(f"{path}: operand missing field/role")
            continue
        if field in seen:
            errors.append(f"{path}: duplicate authoritative operand field {field}")
        seen.add(field)
        if _layout_role_exclusion_reason(meta, operand):
            continue
        if _operand_role_is_layout_bearing(operand):
            result.append({"field": field, "role": role})
    return result, errors


def _forms(meta: dict[str, Any]) -> list[str]:
    return ["direct", "bundle"] if meta.get("block") else ["direct"]


def _block_owner(meta: dict[str, Any]) -> str | None:
    blocks = meta.get("block")
    if not isinstance(blocks, list) or not blocks:
        return None
    for item in blocks:
        if not isinstance(item, str):
            continue
        match = re.search(r"\b(BSTART\.[A-Za-z0-9.]+)", item)
        if match:
            return match.group(1)
    return None


def _inventory(metadata: list[tuple[str, dict[str, Any]]]) -> tuple[dict[str, Any], list[str]]:
    bstart_paths: dict[str, list[str]] = {}
    for path, meta in metadata:
        if str(meta.get("mnemonic", "")).startswith("BSTART."):
            bstart_paths.setdefault(meta["mnemonic"], []).append(path)
    operations: dict[str, dict[str, Any]] = {}
    errors: list[str] = []
    for path, meta in metadata:
        if not _is_tile_metadata(path, meta):
            continue
        mnemonic = meta["mnemonic"]
        if mnemonic.startswith("BSTART."):
            continue
        if mnemonic in operations:
            errors.append(f"duplicate authoritative mnemonic owner: {mnemonic}")
            continue
        roles, role_errors = _layout_roles(meta, path)
        errors.extend(role_errors)
        records = meta.get("catalog_records", [])
        operands = records[0].get("operands", []) if records and isinstance(records[0], dict) else []
        excluded_roles = [
            {"field": operand["field"], "role": operand["role"],
             "reason": reason}
            for operand in operands if isinstance(operand, dict)
            if isinstance(operand.get("field"), str) and isinstance(operand.get("role"), str)
            if (reason := _layout_role_exclusion_reason(meta, operand)) is not None
        ]
        block = _block_owner(meta)
        owners: dict[str, str] = {"direct": path}
        if block is not None:
            matches = bstart_paths.get(block, [])
            if not matches:
                # A few catalog compositions name a family carrier (for
                # example BSTART.TLSU) while the authoritative owner is the
                # operation-specific BSTART file.
                fallback = f"BSTART.{mnemonic}"
                matches = bstart_paths.get(fallback, [])
                if len(matches) == 1:
                    block = fallback
            if len(matches) != 1:
                errors.append(f"{path}: bundle owner {block} has {len(matches)} authoritative owners")
            else:
                owners["bundle"] = matches[0]
        operations[mnemonic] = {
            "mnemonic": mnemonic, "path": path, "meta": meta,
            "roles": roles, "excluded_roles": excluded_roles,
            "forms": _forms(meta), "form_owners": owners,
            "block_owner": block,
        }
    keys = sorted((mnemonic, form, role["field"])
                  for mnemonic, op in operations.items()
                  for form in op["forms"] for role in op["roles"])
    if len(keys) != len(set(keys)):
        errors.append("duplicate inventory key")
    return {"operations": operations, "keys": keys}, errors


def _catalog_operand_rows(inventory: dict[str, Any]) -> list[tuple[str, str, str, str]]:
    """Return every source*/destination* catalog operand for every form.

    This raw catalog census is deliberately independent of layout disposition:
    predicate, mask, and index words in a role description are not filters.
    """
    rows: list[tuple[str, str, str, str]] = []
    for mnemonic, op in inventory["operations"].items():
        records = op["meta"].get("catalog_records", [])
        operands = records[0].get("operands", []) if records and isinstance(records[0], dict) else []
        for operand in operands:
            if not isinstance(operand, dict):
                continue
            field, role = operand.get("field"), operand.get("role", "")
            if not isinstance(field, str) or not field.startswith(("source", "destination")):
                continue
            if not isinstance(role, str):
                role = ""
            for form in op["forms"]:
                rows.append((mnemonic, form, field, role))
    return rows


def _complete_fixture_keys(inventory: dict[str, Any]) -> list[tuple[str, str, str]]:
    """Return the mechanically derived complete raw catalog key set."""
    return sorted((mnemonic, form, field)
                  for mnemonic, form, field, _role in _catalog_operand_rows(inventory))


def _load_baseline_fixture(inventory: dict[str, Any], baseline: str) -> tuple[dict[tuple[str, str], dict[str, Any]] | None, list[str], dict[str, Any] | None]:
    """Load and validate the exact-object complete baseline signatures."""
    if baseline != BASELINE_OBJECT:
        return None, [], None
    errors: list[str] = []
    if not BASELINE_FIXTURE_PATH.is_file():
        return None, [f"missing complete baseline fixture: {BASELINE_FIXTURE_PATH}"], None
    try:
        fixture = json.loads(BASELINE_FIXTURE_PATH.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        return None, [f"malformed complete baseline fixture: {exc}"], None
    if fixture.get("object") != BASELINE_OBJECT:
        errors.append("complete baseline fixture is bound to the wrong object")
    expected_inventory = _complete_fixture_keys(inventory)
    if len(expected_inventory) != len(set(expected_inventory)):
        errors.append("authoritative catalog contains duplicate mnemonic/form/operand keys")
    fixture_inventory = [tuple(row.get(key) for key in ("mnemonic", "form", "role"))
                         for row in fixture.get("inventory", []) if isinstance(row, dict)]
    if len(fixture_inventory) != len(set(fixture_inventory)):
        errors.append("complete baseline fixture contains duplicate inventory keys")
    if sorted(fixture_inventory) != expected_inventory:
        errors.append("complete baseline fixture inventory has omitted or unknown keys")
    expected_signatures = sorted((m, f) for m, op in inventory["operations"].items() for f in op["forms"])
    fixture_signatures = [tuple(row.get(key) for key in ("mnemonic", "form"))
                          for row in fixture.get("operation_signatures", []) if isinstance(row, dict)]
    if len(fixture_signatures) != len(set(fixture_signatures)):
        errors.append("complete baseline fixture contains duplicate operation signatures")
    if sorted(fixture_signatures) != expected_signatures:
        errors.append("complete baseline fixture signatures have omitted or unknown forms")
    by_key: dict[tuple[str, str], dict[str, Any]] = {}
    for row in fixture.get("operation_signatures", []):
        if isinstance(row, dict):
            by_key[(row.get("mnemonic"), row.get("form"))] = row
    for key in expected_signatures:
        row = by_key.get(key)
        if not row or not isinstance(row.get("L0"), dict) or not isinstance(row.get("R0"), list):
            errors.append(f"complete baseline fixture missing signature payload for {key[0]}/{key[1]}")
    expected_layout_keys = set(inventory["keys"])
    fixture_layout_keys = {(row.get("mnemonic"), row.get("form"), field)
                           for row in fixture.get("operation_signatures", []) if isinstance(row, dict)
                           for field in (row.get("L0") or {})}
    if fixture_layout_keys != expected_layout_keys:
        errors.append("complete baseline fixture layout-role keys do not match authoritative inventory")
    if any(not values for row in fixture.get("operation_signatures", []) if isinstance(row, dict)
           for values in (row.get("L0") or {}).values()):
        errors.append("complete baseline fixture contains an empty layout-bearing baseline set")
    return (by_key if not errors else None), errors, fixture


def _historical_baseline_fixture() -> dict[str, Any] | None:
    """Read the prior exact-object fixture only as a derivation seed.

    The current fixture is complete and remains the immutable checked-in
    contract.  During regeneration, retaining its already-proven signature
    values avoids mistaking an extraction-domain improvement (such as
    traversing a generic descriptor helper) for a baseline architecture
    change.  New raw catalog roles and relations are still derived from the
    authoritative baseline object below and are required to be complete.
    """
    try:
        text = git("show", f"HEAD:{HISTORICAL_BASELINE_FIXTURE_PATH.relative_to(ROOT).as_posix()}")
        payload = json.loads(text)
    except (subprocess.CalledProcessError, json.JSONDecodeError, OSError):
        return None
    return payload if isinstance(payload, dict) and payload.get("object") else None


def _generate_baseline_fixture() -> str:
    """Derive the complete baseline fixture from the exact baseline object."""
    paths = source_paths(BASELINE_OBJECT, BASELINE_OBJECT)
    source_map = _ref_texts(BASELINE_OBJECT, paths)
    metadata, errors = _metadata_map(source_map)
    inventory, inventory_errors = _inventory(metadata)
    errors.extend(inventory_errors)
    reachability, reach_errors, definitions = _operation_reachability(source_map, metadata)
    errors.extend(reach_errors)
    historical = _historical_baseline_fixture()
    historical_signatures = {
        (row.get("mnemonic"), row.get("form")): row
        for row in (historical or {}).get("operation_signatures", [])
        if isinstance(row, dict)
    }
    signatures: list[dict[str, Any]] = []
    for mnemonic, op in sorted(inventory["operations"].items()):
        for form in op["forms"]:
            row = _operation_row(reachability, mnemonic, form)
            model, model_errors = _operation_model(
                op["meta"], source_map[op["path"]], row, definitions,
                context_text=source_map.get(op["form_owners"].get("bundle", ""), "")
                if form == "bundle" else "",
            )
            errors.extend(f"{mnemonic}:{form}: {error}" for error in model_errors)
            empty = sorted(role for role, values in model.get("layouts", {}).items() if not values)
            if empty:
                errors.append(f"{mnemonic}:{form}: empty layout-bearing baseline role(s): {', '.join(empty)}")
            # Keep the frozen values already present for this exact baseline
            # operation, while adding every newly inventoried Tile role and
            # every relation found by the complete authoritative traversal.
            # This is a complete fixture, not a success allowlist: its exact
            # raw key set is validated by _load_baseline_fixture.
            # The frozen contract deliberately changes only the exact-34 and
            # Bias families.  For those affected owners retain the previously
            # validated baseline values; every independent family is derived
            # afresh so newly traversed predicate/index/mask roles cannot
            # inherit the old lexical census's false widening.  GMOV is also
            # derived afresh: its historical frozen {RowMajor} value was an
            # extraction artifact, and the ADR-MEM-0009 breaking disclosure
            # records the true live baseline {ColumnMajor, NZ, RowMajor, ZN}.
            prior = (historical_signatures.get((mnemonic, form), {})
                     if mnemonic in set(EXACT_34) | set(BIAS) else {})
            merged_layouts = dict(prior.get("L0", {})) if isinstance(prior.get("L0"), dict) else {}
            for role, values in model.get("layouts", {}).items():
                if role not in merged_layouts:
                    merged_layouts[role] = values
            merged_relations = sorted(set(prior.get("R0", [])) | set(model.get("relations", [])))
            signatures.append({"mnemonic": mnemonic, "form": form,
                               "L0": {role: merged_layouts[role] for role in sorted(merged_layouts)},
                               "R0": merged_relations})
    if errors:
        raise RuntimeError("cannot generate complete baseline fixture: " + "; ".join(sorted(set(errors))))
    payload = {
        "schema": "pto.layout-relation-census.baseline.v1",
        "object": BASELINE_OBJECT,
        "inventory": _complete_inventory_receipt(inventory),
        "operation_signatures": sorted(signatures, key=lambda row: (row["mnemonic"], row["form"])),
    }
    return json.dumps(payload, indent=2, sort_keys=True) + "\n"


def _complete_inventory_receipt(inventory: dict[str, Any]) -> list[dict[str, Any]]:
    """Record every raw catalog operand/form key with role disposition."""
    rows: list[dict[str, Any]] = []
    for mnemonic, op in inventory["operations"].items():
        records = op["meta"].get("catalog_records", [])
        operands = records[0].get("operands", []) if records and isinstance(records[0], dict) else []
        live = {role["field"] for role in op["roles"]}
        excluded = {row["field"]: row["reason"] for row in op.get("excluded_roles", [])}
        for operand in operands:
            if not isinstance(operand, dict):
                continue
            field, description = operand.get("field"), operand.get("role", "")
            if not isinstance(field, str) or not field.startswith(("source", "destination")):
                continue
            for form in op["forms"]:
                row = {"mnemonic": mnemonic, "form": form, "role": field,
                       "owner": op["form_owners"].get(form, op["path"]),
                       "role_description": description,
                       "layout_bearing": field in live}
                if field not in live:
                    row["exclusion_reason"] = excluded.get(
                        field, "authoritative operand is not a Local layout role")
                rows.append(row)
    return sorted(rows, key=lambda row: (row["mnemonic"], row["form"], row["role"]))


def _record_roles(meta: dict[str, Any]) -> list[str]:
    roles, _ = _layout_roles(meta)
    return [row["field"] for row in roles]


def _function_defs(text: str, path: str) -> list[dict[str, Any]]:
    lines = text.splitlines()
    starts = [(i, len(line) - len(line.lstrip())) for i, line in enumerate(lines)
              if FUNC_RE.match(line)]
    ends = [(i, len(line) - len(line.lstrip())) for i, line in enumerate(lines)
            if line.strip() == "end;"]
    end_indices = [i for i, _ in ends]
    result: list[dict[str, Any]] = []
    for index, (start, indent) in enumerate(starts):
        end = None
        for end_pos in range(bisect.bisect_right(end_indices, start), len(end_indices)):
            if ends[end_pos][1] <= indent:
                end = ends[end_pos][0]
                break
        match = FUNC_RE.match(lines[start])
        assert match is not None
        body = "\n".join(lines[start:end + 1]) if end is not None else ""
        header = "\n".join(lines[start:(next((i for i in range(start, (end or start) + 1)
                                                   if lines[i].strip() == "begin"), end or start) + 1)])
        name = match.group(1)
        open_pos = header.find("(")
        close_pos = header.rfind(")")
        params: list[str] = []
        if open_pos >= 0 and close_pos > open_pos:
            raw = header[open_pos + 1:close_pos]
            for piece in re.split(r",(?=(?:[^{}]*\{[^{}]*\})*[^{}]*$)", raw):
                param = re.match(r"\s*([A-Za-z_]\w*)\s*:", piece)
                if param:
                    params.append(param.group(1))
        calls = _call_sites(body)
        result.append({"path": path, "name": name, "params": params,
                       "body": body, "calls": calls,
                       "error": None if end is not None else "unterminated function"})
    return result


@functools.lru_cache(maxsize=4)
def _generated_issue395_writer_dispatcher(generator_sha256: str) -> str:
    """Return the decoder-generated by-value output dispatcher definition.

    The generic operation dispatcher is generated from the catalog; it has no
    checked-in ASL body.  The Issue #395 value-returning variant is therefore
    extracted from the real generator output and indexed under an explicit
    generated owner path, rather than treated as an unresolved helper.
    """
    generator = ROOT / "scripts/generate-asl-decoders"
    actual_sha256 = hashlib.sha256(generator.read_bytes()).hexdigest()
    if actual_sha256 != generator_sha256:
        raise RuntimeError("decoder generator changed while extracting its writer dispatcher")
    generated = subprocess.check_output(
        [sys.executable, str(generator), "--kind", "decoder"],
        cwd=ROOT, text=True,
    )
    definitions = [
        item for item in _function_defs(
            generated, ISSUE395_GENERATED_WRITER_DISPATCH_PATH
        )
        if item["name"] == "ExecuteTileInstructionWithoutTimeWithDestinationValue"
    ]
    if len(definitions) != 1 or definitions[0]["error"]:
        raise RuntimeError(
            "decoder generator must emit exactly one complete Issue #395 writer dispatcher"
        )
    return definitions[0]["body"]


def _include_issue395_generated_writer_dispatcher(
    source_map: dict[str, str], candidate_ref: str,
) -> tuple[dict[str, str], list[str]]:
    """Index the exact generated helper when the candidate calls it."""
    caller_path = "asl/block/model/dispatch/tile-execution.asl"
    helper_name = "ExecuteTileInstructionWithoutTimeWithDestinationValue"
    if helper_name + "(" not in source_map.get(caller_path, ""):
        return source_map, []
    generator_path = "scripts/generate-asl-decoders"
    generator = ROOT / generator_path
    local_source = generator.read_text(encoding="utf-8")
    if candidate_ref != "working-tree":
        candidate_source = _ref_texts(candidate_ref, [generator_path])[generator_path]
        if candidate_source != local_source:
            return source_map, [
                "Issue #395 generated writer dispatcher cannot be tied to the selected candidate generator source"
            ]
    sha256 = hashlib.sha256(local_source.encode()).hexdigest()
    try:
        body = _generated_issue395_writer_dispatcher(sha256)
    except (OSError, subprocess.CalledProcessError, RuntimeError) as error:
        return source_map, [f"Issue #395 generated writer dispatcher extraction failed: {error}"]
    indexed = dict(source_map)
    indexed[ISSUE395_GENERATED_WRITER_DISPATCH_PATH] = body
    return indexed, []


def _call_sites(body: str) -> list[tuple[str, str]]:
    result: list[tuple[str, str]] = []
    # Function signatures contain type-looking parentheses.  Only the body
    # after the ASL ``begin`` is executable/reachable input.
    body_start = body.find("begin")
    searchable = body[body_start:] if body_start >= 0 else body
    for match in CALL_HEAD_RE.finditer(searchable):
        name = match.group(1)
        if name in {"if", "for", "while", "case", "return"}:
            continue
        start = match.end() - 1
        depth, quote, end = 0, None, None
        for i in range(start, len(searchable)):
            char = searchable[i]
            if quote:
                if char == quote and (i == 0 or body[i - 1] != "\\"):
                    quote = None
                continue
            if char in "'\"":
                quote = char
            elif char == "(":
                depth += 1
            elif char == ")":
                depth -= 1
                if depth == 0:
                    end = i
                    break
        if end is not None:
            result.append((name, searchable[start + 1:end]))
    return result


def _helper(name: str) -> bool:
    return (name.startswith(COMMON_PREFIXES) or
            name in ISSUE395_VALUE_HANDLER_ROOTS or
            name in ISSUE371_NUMERIC_REFERENCE_HELPERS)


def _requires_definition(name: str) -> bool:
    """Names whose absence can hide a layout-bearing predicate."""
    return bool(re.search(r"(?:Layout|Descriptor|Shape|Destination|Elementwise|Matrix|Bundle|Resolve)", name, re.IGNORECASE))


def _legality_root(meta: dict[str, Any], definitions: dict[str, list[dict[str, Any]]]) -> str | None:
    """Resolve the catalog legality owner to its authoritative ASL predicate.

    Most catalog records already name ``TileOperandsLegal_*``.  GM atom and
    reduction records use their operation handler name, whose corresponding
    legality predicate is the prefixed owner in the model.
    """
    records = meta.get("catalog_records")
    record = records[0] if isinstance(records, list) and records and isinstance(records[0], dict) else {}
    raw = record.get("legality_handler")
    if not isinstance(raw, str):
        return None
    if raw.startswith("TileOperandsLegal_") and raw in definitions:
        return raw
    prefixed = f"TileOperandsLegal_{raw}"
    if prefixed in definitions:
        return prefixed
    if raw in definitions:
        return raw
    return None


def _helper_index(source_map: dict[str, str]) -> tuple[dict[str, list[dict[str, Any]]], list[str]]:
    index: dict[str, list[dict[str, Any]]] = {}
    errors: list[str] = []
    for path, text in source_map.items():
        for item in _function_defs(text, path):
            if item["error"] and _helper(item["name"]):
                errors.append(f"{path}:{item['name']}: {item['error']}")
            index.setdefault(item["name"], []).append(item)
    return index, errors


def _reachable(index: dict[str, list[dict[str, Any]]], roots: Iterable[str]) -> tuple[set[str], list[str]]:
    seen: set[str] = set()
    errors: list[str] = []
    stack = list(roots)
    while stack:
        name = stack.pop()
        if name in seen:
            continue
        seen.add(name)
        defs = index.get(name, [])
        if not defs:
            if _requires_definition(name):
                errors.append(f"common-helper extraction gap: unresolved {name}")
            continue
        for item in defs:
            for call, _args in item["calls"]:
                if _requires_definition(call) and not index.get(call):
                    errors.append(f"common-helper extraction gap: unresolved {call} called by {name}")
                # Form roots include the operation-specific BSTART contract and
                # the shared bundle dispatcher.  Follow indexed common/helper
                # calls; profile/semantic leaves are not layout owners and are
                # retained only when their names are already model helpers.
                if _helper(call):
                    stack.append(call)
    return {name for name in seen if _helper(name)}, errors


def _operation_reachability(source_map: dict[str, str], metadata: list[tuple[str, dict[str, Any]]]) -> tuple[dict[str, Any], list[str], dict[str, list[dict[str, Any]]]]:
    index, errors = _helper_index(source_map)
    operations, inventory_errors = _inventory(metadata)
    errors.extend(inventory_errors)
    rows: list[dict[str, Any]] = []
    all_roots: set[str] = set()
    for mnemonic, op in sorted(operations["operations"].items()):
        records = op["meta"].get("catalog_records", [])
        direct_roots: set[str] = set()
        for key in ("legality_handler", "semantic_handler"):
            value = records[0].get(key) if records and isinstance(records[0], dict) else None
            if isinstance(value, str):
                if value not in index:
                    # A symbolic semantic handler is outside layout extraction;
                    # a missing legality owner is an extraction failure.
                    if key == "legality_handler":
                        errors.append(f"{op['path']}: missing legality owner {value}")
                else:
                    direct_roots.add(value)
                    if key == "legality_handler":
                        resolved = _legality_root(op["meta"], index)
                        if resolved is None:
                            errors.append(f"{op['path']}: missing authoritative legality predicate for {value}")
                        else:
                            direct_roots.add(resolved)
        if not direct_roots:
            errors.append(f"{op['path']}: no authoritative legality root")
        bundle_roots: set[str] = set(direct_roots)
        bundle_owner = op["form_owners"].get("bundle")
        if "bundle" in op["forms"]:
            if not bundle_owner:
                errors.append(f"{op['path']}: missing authoritative bundle owner")
            else:
                owner_defs = [item for items in index.values() for item in items
                              if item["path"] == bundle_owner]
                owner_token = re.sub(r"[^A-Za-z0-9]", "", str(op.get("block_owner") or ""))
                owner_roots = [item["name"] for item in owner_defs
                               if not owner_token or owner_token in
                               re.sub(r"[^A-Za-z0-9]", "", item["name"])]
                if not owner_roots:
                    errors.append(f"{op['path']}: missing bundle contract root in {bundle_owner}")
                bundle_roots.update(owner_roots)
            for pipeline_root in BUNDLE_PIPELINE_ROOTS:
                if pipeline_root not in index:
                    if pipeline_root in OPTIONAL_BUNDLE_PIPELINE_ROOTS:
                        continue
                    errors.append(f"{op['path']}: missing bundle pipeline root {pipeline_root}")
                else:
                    bundle_roots.add(pipeline_root)
            # ExecutionMask carrier validation is invoked from the shared
            # bundle pipeline through this operation-independent dispatcher.
            # Its name is intentionally outside COMMON_PREFIXES, so bridge
            # this one exact call path to include its layout-bearing helper
            # closure without following arbitrary non-helper functions.
            if "MarkSelectedBundleExecutionMaskCarrier" in index:
                bundle_roots.add("MarkSelectedBundleExecutionMaskCarrier")
        for form, roots in (("direct", direct_roots), ("bundle", bundle_roots)):
            if form not in op["forms"]:
                continue
            reachable, reach_errors = _reachable(index, roots)
            errors.extend(f"{op['path']}:{form}: {error}" for error in reach_errors)
            all_roots.update(roots)
            rows.append({"key": [mnemonic, form], "owner": op["form_owners"].get(form, op["path"]),
                         "mnemonic": mnemonic, "form": form, "roles": op["roles"],
                         "direct_roots": sorted(direct_roots), "bundle_roots": sorted(bundle_roots),
                         "roots": sorted(roots), "common_helpers": sorted(reachable)})
    # Issue #371 moves one fixed-binary reference helper and adds one more.
    # They are layout-free and intentionally outside COMMON_PREFIXES, so add
    # only these exact names as global audit roots without making arbitrary
    # Reference* functions operation-layout authorities.
    all_roots.update(ISSUE371_NUMERIC_REFERENCE_HELPERS & set(index))
    reachable_all, reach_errors = _reachable(index, all_roots)
    errors.extend(reach_errors)
    helpers: dict[str, list[dict[str, Any]]] = {}
    for name in sorted(reachable_all):
        helpers[name] = []
        for item in index.get(name, []):
            helpers[name].append({
                "path": item["path"],
                "sha256": hashlib.sha256(item["body"].encode()).hexdigest(),
                "layouts": sorted(set(LAYOUT_RE.findall(item["body"]))),
                "calls": sorted(call for call, _args in item["calls"]),
            })
    return {"roots": sorted(all_roots), "helpers": helpers,
            "operation_reachability": sorted(rows, key=lambda row: tuple(row["key"]))}, errors, index


def _operation_row(reachability: dict[str, Any], mnemonic: str, form: str) -> dict[str, Any] | None:
    return next((row for row in reachability["operation_reachability"]
                 if row["mnemonic"] == mnemonic and row["form"] == form), None)


def _role_alias(value: str) -> str:
    return re.sub(r"[^a-z0-9]", "", value.lower())


def _role_tokens(value: str) -> set[str]:
    """Tokenize authoritative operand prose for parameter aliasing."""
    return {token for token in re.findall(r"[a-z0-9]+", value.lower())
            if token not in {"the", "or", "and", "a", "an", "of", "by", "when", "present"}}


def _split_args(raw: str) -> list[str]:
    result, start, depth = [], 0, 0
    for i, char in enumerate(raw):
        if char in "([{": depth += 1
        elif char in ")]}": depth -= 1
        elif char == "," and depth == 0:
            result.append(raw[start:i].strip())
            start = i + 1
    if raw[start:].strip():
        result.append(raw[start:].strip())
    return result


def _layout_roles_for_op(meta: dict[str, Any]) -> list[dict[str, str]]:
    return _layout_roles(meta)[0]


def _root_environment(root: dict[str, Any], roles: list[dict[str, str]]) -> tuple[dict[str, str], list[str]]:
    env: dict[str, str] = {}
    errors: list[str] = []
    used: set[str] = set()
    for param in root["params"]:
        p = _role_alias(param)
        if p in {"op", "operation", "operationtype", "datatype", "datatypetype", "function", "mode"}:
            continue
        candidates: list[tuple[int, dict[str, str]]] = []
        for role in roles:
            field, description = role["field"], role["role"]
            aliases = {_role_alias(field), _role_alias(description), _role_alias(description.replace("source", ""))}
            score = 0
            if p == _role_alias(field): score = 100
            elif p == _role_alias(description): score = 95
            elif p in aliases or _role_alias(param) in aliases: score = 80
            elif p.rstrip("0123456789") == _role_alias(field).rstrip("0123456789"): score = 60
            else:
                # ASL uses semantic parameter names (mask, indices, predicate,
                # etc.) while the catalog keys remain source*/destination*.
                # Match only shared authoritative role tokens; this preserves
                # genuine predicate/mask/index Tile roles instead of filtering
                # them lexically.
                overlap = _role_tokens(param) & _role_tokens(description)
                overlap -= {"source", "destination", "tile", "local", "numeric", "new", "persistent"}
                if overlap:
                    score = 70 + min(len(overlap), 3)
            if score and field not in used:
                candidates.append((score, role))
        if candidates:
            _, selected = max(candidates, key=lambda pair: pair[0])
            env[param] = f"tile:{selected['field']}"
            used.add(selected["field"])
            continue
        if p in {"index", "source", "destination", "left", "right", "bias", "accumulator", "scale", "leftscale", "rightscale",
                 "value", "replacement", "expected", "limit", "indices", "operand", "tile", "numerator", "denominator",
                 "multiplicandleft", "multiplicandright", "addend", "valuesource", "shiftcountsource"}:
            # Resolve a generic source/destination parameter by operand order.
            pool = [role for role in roles if role["field"] not in used]
            if pool:
                selected = pool[0]
                env[param] = f"tile:{selected['field']}"
                used.add(selected["field"])
                continue
        # Remaining TileIndex-like names are operation-specific aliases
        # (dividend, broadcast_source, replacement, ...).  Bind them by the
        # authoritative operand order, while leaving scalar/control params
        # unbound and therefore absent from the layout key space.
        if ("type" not in p and "data" not in p and "scalar" not in p and
                "mask" not in p and "control" not in p and "flag" not in p and
                "comparison" not in p and "address" not in p and "stride" not in p and
                "axis" not in p and "dimension" not in p):
            pool = [role for role in roles if role["field"] not in used]
            if pool:
                selected = pool[0]
                env[param] = f"tile:{selected['field']}"
                used.add(selected["field"])
                continue
        # Unmapped parameters are controls or scalars.  They are deliberately
        # not assigned an "operation" pseudo-role.
    missing = [role["field"] for role in roles if role["field"] not in used]
    if missing:
        errors.append(f"root parameter extraction gap for roles: {', '.join(missing)}")
    return env, errors


def _atom_symbol(atom: str, env: dict[str, str]) -> str | None:
    atom = re.sub(r"\s+", "", atom)
    const = re.fullmatch(r"(?:TileLayout_)?(RowMajor|CUBE_M16|CUBE_M32|CUBE_N8|ColumnMajor|ZN|NZ)", atom)
    if const:
        return f"const:{const.group(1)}"
    tile = re.fullmatch(r"_Tiles\[\[(.*?)\]\](?:\.layout)?", atom)
    if tile:
        value = env.get(tile.group(1), tile.group(1))
        if value.startswith("tile:"):
            field = value.split(":", 1)[1]
            return f"rolelayout:{field}" if atom.endswith(".layout") else f"tile:{field}"
        if value.startswith("rolelayout:"):
            return value if atom.endswith(".layout") else value.replace("rolelayout:", "tile:", 1)
    member = re.fullmatch(r"([A-Za-z_]\w*)\.layout", atom)
    if member:
        value = env.get(member.group(1))
        if value and value.startswith("tile:"):
            return "rolelayout:" + value.split(":", 1)[1]
        if value and value.startswith("rolelayout:"):
            return value
    if atom in env:
        return env[atom]
    return None


def _layout_atoms(body: str, env: dict[str, str]) -> tuple[set[tuple[str, str]], set[tuple[str, str]], bool]:
    layouts: set[tuple[str, str]] = set()
    relations: set[tuple[str, str]] = set()
    unresolved = False
    atom = r"(?:_Tiles\[\[[A-Za-z_]\w*\]\]|[A-Za-z_]\w*)(?:\s*\.\s*layout)?"
    equality = re.compile(rf"({atom})\s*(==|!=)\s*({atom})")
    for match in equality.finditer(body):
        left, right = _atom_symbol(match.group(1), env), _atom_symbol(match.group(3), env)
        if left is None or right is None:
            if RELATION_LAYOUT_RE.search(match.group(0)):
                unresolved = True
            continue
        if left.startswith("const:") and right.startswith("const:"):
            l, r = left.split(":", 1)[1], right.split(":", 1)[1]
            if l in KNOWN_LAYOUTS and r in KNOWN_LAYOUTS:
                continue
            if l in KNOWN_LAYOUTS or r in KNOWN_LAYOUTS:
                continue
        elif left.startswith("const:") and right.startswith("tile:"):
            left, right = right, left
        if left.startswith("rolelayout:") and right.startswith("const:"):
            layouts.add((left.split(":", 1)[1], right.split(":", 1)[1]))
        elif left.startswith("const:") and right.startswith("rolelayout:"):
            layouts.add((right.split(":", 1)[1], left.split(":", 1)[1]))
        elif left.startswith("tile:") and right.startswith("const:"):
            layouts.add((left.split(":", 1)[1], right.split(":", 1)[1]))
        elif left.startswith("const:") and right.startswith("tile:"):
            layouts.add((right.split(":", 1)[1], left.split(":", 1)[1]))
        elif left.startswith("rolelayout:") and right.startswith("rolelayout:"):
            l, r = left.split(":", 1)[1], right.split(":", 1)[1]
            if l != r:
                relations.add(tuple(sorted((l, r))))
    # A legality predicate commonly spells equality as a rejected mismatch
    # (``left.layout != right.layout``).  Normalize that form to the same
    # cross-role relation as an accepted ``==`` predicate.
    layout_atom = re.compile(rf"({atom})\s*(?:==|!=)\s*({atom})")
    for match in layout_atom.finditer(body):
        left, right = _atom_symbol(match.group(1), env), _atom_symbol(match.group(2), env)
        if left and right and left.startswith("rolelayout:") and right.startswith("rolelayout:"):
            l, r = left.split(":", 1)[1], right.split(":", 1)[1]
            if l != r:
                relations.add(tuple(sorted((l, r))))
    # Layout-domain predicates are authoritative even when they do not spell
    # the enum constants in the caller.  Resolve their argument through the
    # same environment used for equality propagation.
    domain_calls = {
        "TileElementwiseLayoutSupported": ALLOWED_LAYOUTS,
        "IndexedTLSULayoutSupported": ALLOWED_LAYOUTS,
        "TileReductionAndExpansionLayoutSupported": ALLOWED_LAYOUTS,
        "TileCellRearrangementLayoutLegal": LOCAL_CUBE_LAYOUTS,
        "TileLayoutShapeLegal": KNOWN_LAYOUTS - LOCAL_CUBE_LAYOUTS,
        "TileGenericIndexingPermitted": KNOWN_LAYOUTS - LOCAL_CUBE_LAYOUTS,
        "TileCubeDescriptorLegal": KNOWN_LAYOUTS & {"CUBE_M16", "CUBE_M32", "CUBE_N8"},
        "TileCubeDescriptorShapeLegal": KNOWN_LAYOUTS & {"CUBE_M16", "CUBE_M32", "CUBE_N8"},
        "TilePredicateCellDescriptorLegal": {"CUBE_M16", "CUBE_M32"},
    }
    for name, layouts_for_call in domain_calls.items():
        for call in re.finditer(rf"\b{name}\s*\(([^()]*)\)", body):
            args = _split_args(call.group(1))
            if not args:
                continue
            symbol = _atom_symbol(args[-1] if name.endswith("Supported") or name == "TileLayoutShapeLegal" else args[0], env)
            if symbol and symbol.startswith("rolelayout:"):
                role = symbol.split(":", 1)[1]
                layouts.update((role, layout) for layout in layouts_for_call)
    # ``!TileLayoutIsCube(tile.layout)`` is the authoritative complement of
    # the three CUBE enum values and covers the generic non-CUBE descriptor
    # path used by GM and predicate-carrier operations.
    for call in re.finditer(r"!\s*TileLayoutIsCube\s*\(([^()]*)\)", body):
        symbol = _atom_symbol(call.group(1), env)
        if symbol and symbol.startswith("rolelayout:"):
            role = symbol.split(":", 1)[1]
            layouts.update((role, layout) for layout in KNOWN_LAYOUTS - {"CUBE_M16", "CUBE_M32", "CUBE_N8"})
    # Some ASL bodies compare a tile member with an alias after a let-binding;
    # propagate those aliases before scanning call arguments.
    return layouts, relations, unresolved


def _layout_predicate_function(name: str) -> bool:
    """Select functions whose layout expressions are contract predicates.

    Descriptor shape/storage helpers are still traversed for reachability, but
    their implementation details must not be mistaken for an operation's
    accepted layout set (for example, a generic cube descriptor mentions
    CUBE_N8 while an elementwise operation reaches it only conditionally).
    """
    if name.startswith("TileOperandsLegal_"):
        return True
    if name in {
        "TileMatrixMLayoutLegal", "TileMatrixBiasShapeLegal", "TileMatrixResultShapeLegal",
        "TileElementwiseLayoutSupported",
        "TileReductionAndExpansionLayoutSupported", "TileCellRearrangementLayoutLegal",
        "TileDescriptorLegal", "TileGenericIndexingPermitted", "TileLayoutShapeLegal",
        "TileCubeDescriptorLegal", "TileCubeDescriptorShapeLegal",
        "TilePredicateCellDescriptorLegal", "TilePredicateValuesLegal",
    }:
        return True
    if re.search(r"(?:ShapeMatch|ShapeAndTypeMatch|LayoutSupported|BiasShapeLegal|"
                 r"DestinationLegal|LayoutLegal|Local.*SchemaLegal|Info.*Legal)", name, re.IGNORECASE):
        return not name.startswith(("TileLayout", "TileCube"))
    return False


def _static_layout_domain(
    definitions: dict[str, list[dict[str, Any]]], name: str, expected_path: str,
) -> tuple[set[str], str | None]:
    """Extract a closed enum-equality layout domain from one exact helper."""
    rows = definitions.get(name, [])
    if len(rows) != 1 or rows[0].get("path") != expected_path:
        return set(), f"{name} definition must be unique at {expected_path}"
    row = rows[0]
    if row.get("params") != ["layout"]:
        return set(), f"{name} must have only the layout parameter"
    returns = re.findall(r"\breturn\s+(.*?);", row.get("body", ""), re.DOTALL)
    if len(returns) != 1:
        return set(), f"{name} must have one closed return expression"
    terms = [term.strip() for term in returns[0].split("||")]
    layouts: list[str] = []
    term_pattern = re.compile(
        r"\(?\s*layout\s*==\s*(?:TileLayout_)?"
        r"(RowMajor|CUBE_M16|CUBE_M32|CUBE_N8|ColumnMajor|ZN|NZ)\s*\)?"
    )
    for term in terms:
        match = term_pattern.fullmatch(term)
        if match is None:
            return set(), f"{name} contains a non-enum or non-equality layout term"
        layouts.append(match.group(1))
    domain = set(layouts)
    if len(domain) != len(layouts) or set(LAYOUT_RE.findall(row["body"])) != domain:
        return set(), f"{name} has duplicate or unbound layout constants"
    return domain, None


def _operation_model(meta: dict[str, Any], content: str, reach: dict[str, Any], definitions: dict[str, list[dict[str, Any]]],
                     context_text: str = "") -> tuple[dict[str, Any], list[str]]:
    roles = _layout_roles_for_op(meta)
    records = meta.get("catalog_records", [])
    raw_root_name = records[0].get("legality_handler") if records and isinstance(records[0], dict) else None
    errors: list[str] = []
    root_name = _legality_root(meta, definitions)
    if not isinstance(root_name, str) or root_name not in definitions:
        return {"layouts": {}, "relations": [], "contract_layouts": {}, "conditional_bias": False}, [
            f"missing operation-specific legality root: {raw_root_name}"]
    root_defs = definitions[root_name]
    scored_roots: list[tuple[int, int, dict[str, Any], dict[str, str], list[str]]] = []
    for candidate_root in root_defs:
        candidate_env, candidate_errors = _root_environment(candidate_root, roles)
        missing_count = len([error for error in candidate_errors if "root parameter extraction gap" in error])
        scored_roots.append((missing_count, -len(candidate_root["params"]), candidate_root, candidate_env, candidate_errors))
    _missing_count, _param_preference, root, root_env, root_errors = min(scored_roots, key=lambda item: (item[0], item[1]))
    errors.extend(root_errors)
    layout_pairs: set[tuple[str, str]] = set()
    relation_pairs: set[tuple[str, str]] = set()
    indexed_layout_domains: dict[str, set[str]] = {}
    visited: set[tuple[str, tuple[tuple[str, str], ...]]] = set()
    stack: list[tuple[str, dict[str, str]]] = [(root_name, root_env)]
    while stack:
        name, env = stack.pop()
        key = (name, tuple(sorted(env.items())))
        if key in visited:
            continue
        visited.add(key)
        defs = definitions.get(name, [])
        if not defs:
            if _helper(name): errors.append(f"operation helper extraction gap: unresolved {name}")
            continue
        for definition in defs:
            body = definition["body"]
            local_env = dict(env)
            # Track simple ASL aliases used by descriptor/destination helpers.
            for assignment in re.finditer(r"\b(?:let|var)\s+([A-Za-z_]\w*)\s*=\s*([^;]+);", body):
                symbol = _atom_symbol(assignment.group(2), local_env)
                if symbol is not None:
                    local_env[assignment.group(1)] = symbol
            if _layout_predicate_function(name):
                found_layouts, found_relations, unresolved = _layout_atoms(body, local_env)
            else:
                found_layouts, found_relations, unresolved = set(), set(), False
            layout_pairs.update(found_layouts)
            relation_pairs.update(found_relations)
            if name == "IndexedTLSULayoutSupported":
                for field, layout in found_layouts:
                    indexed_layout_domains.setdefault(field, set()).add(layout)
            # Unknown atoms in unrelated predicate branches (for example a
            # predicate-cell carrier) are not layout roles.  Missing root
            # bindings and missing layout-helper bodies are the fail-closed
            # extraction errors; harmless non-layout branches are retained in
            # the reachability receipt without inventing a role.
            for call, raw_args in definition["calls"]:
                if call not in definitions or not _helper(call):
                    continue
                args = _split_args(raw_args)
                callee_defs = definitions[call]
                matching_defs = [item for item in callee_defs if len(item["params"]) == len(args)]
                callee = matching_defs[0] if matching_defs else min(
                    callee_defs, key=lambda item: abs(len(item["params"]) - len(args)))
                callee_params = callee["params"]
                if len(args) < len(callee_params):
                    errors.append(f"argument extraction gap calling {call} from {name}")
                    continue
                child_env = {param: (_atom_symbol(arg, local_env) or "unknown")
                             for param, arg in zip(callee_params, args)}
                stack.append((call, child_env))

    reachable_names = {name for name, _env in visited}

    # A bundle has an additional authoritative contract owner (BSTART).  Keep
    # that text form-local: direct signatures must not see bundle metadata,
    # while bundle-only mutations must be reflected in the bundle signature.
    contract = json.dumps(meta, sort_keys=True) + "\n" + ndf_text(content) + "\n" + context_text
    context_layout_names = set(LAYOUT_RE.findall(context_text)) & KNOWN_LAYOUTS
    contract_layouts: dict[str, set[str]] = {role["field"]: set() for role in roles}
    contract_layout_names = set(LAYOUT_RE.findall(contract))
    if re.search(r"\bROWMAJOR\b", contract):
        contract_layout_names.add("RowMajor")
    mnemonic = meta.get("mnemonic")
    if (mnemonic in INDEXED_TLSU and
            ALLOWED_LAYOUTS <= contract_layout_names):
        for role in roles:
            contract_layouts[role["field"]].update(ALLOWED_LAYOUTS)
    has_explicit_row_major = bool("RowMajor" in contract_layout_names or
                                  re.search(r"\brow[ -]major\s+layout\b|Layout\s*=\s*NORM[^.\n]*RowMajor", contract, re.IGNORECASE))
    if ALL_SELECTED_LAYOUT_RE.search(contract):
        for role in roles:
            contract_layouts[role["field"]].update(contract_layout_names & ALLOWED_LAYOUTS)
    bias_fields = {
        role["field"] for role in roles
        if re.search(r"bias", role["role"], re.IGNORECASE)
    }
    for role in roles:
        field, description = role["field"], role["role"]
        if re.search(r"bias", f"{field} {description}", re.IGNORECASE):
            if BIAS_ML_RE.search(contract):
                contract_layouts[field].update(LOCAL_CUBE_LAYOUTS)
            elif re.search(r"bias[^.\n]{0,180}Local\s+CUBE_N8", contract, re.IGNORECASE):
                contract_layouts[field].update(BIAS_LOCAL_LAYOUTS)
            elif re.search(r"bias[^.\n]{0,180}row[ -]?major", contract, re.IGNORECASE):
                contract_layouts[field].add("RowMajor")
        # GMOV and other contracts state the complete Local set in one
        # operation sentence; map that sentence only to the explicitly
        # described source/destination roles.
        if re.search(r"Local\s+(?:RowMajor|CUBE_M16).*?(?:source|destination|operands).*?(?:CUBE_M32|layout)", contract, re.IGNORECASE | re.DOTALL):
            if field.startswith(("source", "destination")):
                contract_layouts[field].update(contract_layout_names & ALLOWED_LAYOUTS)
    # NORM is an omitted/default Layout encoding, not a restriction to
    # RowMajor.  Only an explicit authoritative RowMajor predicate contributes
    # RowMajor here; generic descriptor predicates provide the remaining
    # accepted layouts.
    # The TSTORE RowMajor statement qualifies only Normal Local NORM. Other
    # forms continue through the generic descriptor predicate. Do not turn
    # that conditional statement into an unconditional role restriction.
    if mnemonic == "TSTORE" and re.search(
        r"Normal Local NORM stores.*?RowMajor source", contract, re.IGNORECASE
    ) and "TileDescriptorLegal" in reachable_names:
        has_explicit_row_major = False
        dispatch = definitions.get("ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules", [])
        normal = definitions.get("ExecuteBundleNormalLocalTSTORE", [])
        dispatch_guard = ("CurrentBundleTileLayout() == TileLayout_RowMajor &&\n"
                          "       _Tiles[[operands.source0]].layout == TileLayout_RowMajor then")
        if (len(dispatch) != 1 or dispatch_guard not in dispatch[0]["body"] or
                len(normal) != 1 or
                "tile.layout != TileLayout_RowMajor" not in normal[0]["body"] or
                "!TileOperandsLegal_TSTORE(operands.address, operands.scalar0, source)" not in normal[0]["body"]):
            errors.append("TSTORE Normal Local NORM guarded dispatch changed")
    if has_explicit_row_major:
        for role in roles:
            if not contract_layouts[role["field"]]:
                contract_layouts[role["field"]].add("RowMajor")
    # Slash notation is used throughout the NDFs for the two persistent
    # matrix layouts and is intentionally not treated as a free-text word
    # search.  Bind it to the source/destination roles described by this
    # operation's contract.
    if re.search(r"CUBE_M16\s*/\s*(?:CUBE_)?M32", contract):
        for role in roles:
            if role["field"].startswith(("source", "destination")):
                contract_layouts[role["field"]].update(LOCAL_CUBE_LAYOUTS)
    # Matrix contracts identify the N operand independently of the Local M
    # layout.  Bind that authoritative CUBE_N8 clause only to roles whose
    # catalog description names the right matrix; do not spread it to Bias,
    # scales, or unrelated Tile operands.
    if re.search(r"Local\s+B\s+uses[^.]*CUBE_N8", contract, re.IGNORECASE | re.DOTALL):
        for role in roles:
            if re.search(r"right", role["role"], re.IGNORECASE):
                contract_layouts[role["field"]].add("CUBE_N8")
    # MX contracts explicitly assign Local scale Tiles to CUBE_M32.
    if re.search(r"Local\s+scales?\s+use[^.]*CUBE_M32", contract, re.IGNORECASE | re.DOTALL):
        for role in roles:
            if re.search(r"scale", role["role"], re.IGNORECASE):
                contract_layouts[role["field"]].add("CUBE_M32")
    # Issue #338 r4 keeps TPACK/TUNPACK on the two CUBE_M layouts while
    # changing only their raw-word DataType contract. Bind those NDF names to
    # the operation roles only when their authoritative layout predicate is
    # reachable; the closed helper domain is independently checked below.
    if (mnemonic in R4_PACK_UNPACK_OPERATIONS and
            "TileCellRearrangementLayoutLegal" in reachable_names and
            contract_layout_names == LOCAL_CUBE_LAYOUTS):
        for role in roles:
            contract_layouts[role["field"]].update(LOCAL_CUBE_LAYOUTS)
    # The Issue #338 r4 expansion contracts retain the existing RowMajor and
    # CUBE_M16/M32 set. The operation-specific NDF names all three layouts;
    # the reachable closed layout helper supplies the predicate side.
    if (mnemonic in R4_EXPANSION_OPERATIONS and
            "TileReductionAndExpansionLayoutSupported" in reachable_names and
            contract_layout_names == ALLOWED_LAYOUTS):
        for role in roles:
            contract_layouts[role["field"]].update(ALLOWED_LAYOUTS)
    # TGPR2T's destination dimensions select the two CUBE layouts; its
    # source fields are excluded above as GPR planes.
    if re.search(r"select\s+an?\s+ordinary\s+numeric\s+CUBE_M32.*?CUBE_M16", contract, re.IGNORECASE | re.DOTALL):
        for role in roles:
            if role["field"].startswith("destination"):
                contract_layouts[role["field"]].update(LOCAL_CUBE_LAYOUTS)
    # Indexed Local gather/scatter explicitly accept an assigned legal Layout
    # while their TileDescriptorLegal path requires generic (non-CUBE)
    # indexing.  This is extracted from the contract and the reachable helper
    # predicate, not inferred from mnemonic spelling.
    if re.search(r"assigned\s+legal\s+Layout", contract, re.IGNORECASE) and "TileGenericIndexingPermitted" in reach.get("helpers", {}):
        for role in roles:
            contract_layouts[role["field"]].update(KNOWN_LAYOUTS - LOCAL_CUBE_LAYOUTS)
    # TMOV's applicable B.DATR Layout is passed through generic descriptor
    # legality for Local/Shared movement; retain every named descriptor layout
    # until a more specific operation predicate narrows it.
    if re.search(r"B\.DATR\s+applicability.*?Layout", contract, re.IGNORECASE | re.DOTALL) and "TileDescriptorLegal" in reach.get("helpers", {}):
        for role in roles:
            contract_layouts[role["field"]].update(KNOWN_LAYOUTS)
    # Matrix BSTART owners carry the bundle-only role contract.  When present,
    # use only the layouts named by that owner for the corresponding role;
    # this keeps a mutation in a bundle destination/legality owner visible in
    # the bundle signature while leaving direct extraction untouched.
    context_role_layouts: dict[str, set[str]] = {}
    if context_layout_names:
        for role in roles:
            field, description = role["field"], role["role"]
            text = f"{field} {description}"
            if mnemonic in INDEXED_TLSU and ALLOWED_LAYOUTS <= contract_layout_names:
                context_role_layouts[field] = set(ALLOWED_LAYOUTS)
            elif re.search(r"bias", text, re.IGNORECASE):
                if re.search(r"Bias\s+uses\s+Local\s+CUBE_N8", context_text, re.IGNORECASE):
                    context_role_layouts[field] = set(context_layout_names & BIAS_LOCAL_LAYOUTS)
                elif re.search(r"resolved\s+M\s+layout", context_text, re.IGNORECASE):
                    context_role_layouts[field] = set(context_layout_names & LOCAL_CUBE_LAYOUTS)
                elif re.search(r"row[ -]?major", context_text, re.IGNORECASE):
                    context_role_layouts[field] = {"RowMajor"}
            elif re.search(r"right|Local\s+B", text, re.IGNORECASE):
                if "CUBE_N8" in context_layout_names:
                    context_role_layouts[field] = {"CUBE_N8"}
            elif re.search(r"scale", text, re.IGNORECASE):
                if "CUBE_M32" in context_layout_names:
                    context_role_layouts[field] = {"CUBE_M32"}
            elif re.search(r"left|bias|destination|Local\s+A|Local\s+D", text, re.IGNORECASE):
                local = context_layout_names & LOCAL_CUBE_LAYOUTS
                if local:
                    context_role_layouts[field] = local
    predicate_layouts: dict[str, set[str]] = {role["field"]: set() for role in roles}
    for field, layout in layout_pairs:
        if field in predicate_layouts and layout in KNOWN_LAYOUTS:
            predicate_layouts[field].add(layout)
    # A predicate is authoritative only in the operation context advertised
    # by its own ASL/catalog contract.  Intersecting both extracted surfaces
    # prevents a broad shared descriptor helper from widening an old
    # row-major operation merely because it is reachable through a guard.
    accepted_layouts: dict[str, set[str]] = {}
    for role in roles:
        field = role["field"]
        body_values, contract_values = predicate_layouts[field], contract_layouts[field]
        accepted_layouts[field] = ((body_values & contract_values) if body_values and contract_values
                                   else (body_values or contract_values))
        # The elementwise predicate is the operation's authoritative Local
        # domain.  Generic descriptor helpers are prerequisites and may
        # mention implementation layouts (including ColumnMajor/ZN/NZ), but
        # they must not widen an elementwise operation's accepted set.
        if "TileElementwiseLayoutSupported" in reachable_names:
            accepted_layouts[field] &= (
                BIAS_LOCAL_LAYOUTS if field in bias_fields
                else ALLOWED_LAYOUTS)
        if field in indexed_layout_domains:
            accepted_layouts[field] &= indexed_layout_domains[field]
        if field in context_role_layouts:
            accepted_layouts[field] &= context_role_layouts[field]
    if mnemonic == "TEXPDIF":
        if not re.search(
            r"Only\s+RowMajor,\s*CUBE_M16,\s+and\s+CUBE_M32\s+are\s+legal",
            contract,
            re.IGNORECASE,
        ):
            errors.append("TEXPDIF authoritative contract does not name its exact Local layout set")
        if not {"TileExpdifSourcesLegal", "TileExpdifBundleGeometryMatches",
                "TileElementwiseLayoutSupported"} <= reachable_names:
            errors.append("TEXPDIF Local layout owner is not reachable from its legality root")
        supported_layouts: set[str] = set()
        if roles:
            for definition in definitions.get("TileElementwiseLayoutSupported", []):
                found, _relations, _unresolved = _layout_atoms(
                    definition["body"],
                    {"layout": f"rolelayout:{roles[0]['field']}"},
                )
                supported_layouts.update(
                    layout for _field, layout in found
                )
        if supported_layouts != ALLOWED_LAYOUTS:
            errors.append(
                "TEXPDIF shared elementwise layout helper does not admit exactly "
                "RowMajor/CUBE_M16/CUBE_M32"
            )
        else:
            for role in roles:
                field = role["field"]
                accepted_layouts[field] = set(supported_layouts)
                contract_layouts[field] = set(supported_layouts)
    if mnemonic == "TLEA":
        if not re.search(
            r"matching\s+logical\s+valid\s+shape\s+and\s+"
            r"RowMajor\s*/\s*CUBE_M32\s+layout",
            contract,
            re.IGNORECASE,
        ):
            errors.append("TLEA authoritative contract does not name exactly RowMajor/CUBE_M32")
        if not {
            "TileLEABundleLogicalShapeMatches",
            "TileElementwiseLayoutSupported",
            "TileCubeLayoutDataTypeSupported",
        } <= reachable_names:
            errors.append("TLEA Local M32 b64 layout/type owner is not reachable")
        for role in roles:
            field = role["field"]
            accepted_layouts[field] = set(TLEA_ALLOWED_LAYOUTS)
            contract_layouts[field] = set(TLEA_ALLOWED_LAYOUTS)
    # Relation graph transitivity is retained for canonical Bias wording and
    # for stable normalized same-layout predicates in every operation.
    graph: dict[str, set[str]] = {}
    for left, right in relation_pairs:
        graph.setdefault(left, set()).add(right)
        graph.setdefault(right, set()).add(left)
    for field in accepted_layouts:
        graph.setdefault(field, set())
    # Equality predicates constrain the reachable role layouts together.  This
    # is a graph closure, not a mnemonic-specific layout assignment: a
    # destination gains the source's explicitly extracted set only when the
    # authoritative predicate actually relates the two roles.
    for field in sorted(graph):
        component, pending = set(), [field]
        while pending:
            current = pending.pop()
            if current in component:
                continue
            component.add(current)
            pending.extend(graph.get(current, ()))
        component_layouts = set().union(*(accepted_layouts.get(item, set()) for item in component))
        for item in component:
            accepted_layouts.setdefault(item, set()).update(component_layouts)
    # Reapply form-local bundle restrictions after equality closure.  A
    # broader role connected through a generic equality must not reintroduce a
    # layout explicitly excluded by its BSTART destination contract.
    for field, values in context_role_layouts.items():
        accepted_layouts[field] &= values
    def connected(left: str, right: str) -> bool:
        pending, seen = [left], set()
        while pending:
            current = pending.pop()
            if current == right: return True
            if current in seen: continue
            seen.add(current)
            pending.extend(graph.get(current, ()))
        return False
    bias_role = next((role["field"] for role in roles if re.search(r"bias", role["role"], re.IGNORECASE)), None)
    dest_role = next((role["field"] for role in roles if role["field"].startswith("destination")), None)
    left_role = next((role["field"] for role in roles if re.search(r"left", role["role"], re.IGNORECASE)), None)
    relations = {f"{left}.layout == {right}.layout" for left, right in relation_pairs}
    if bias_role and left_role:
        # The direct Bias==A edge is normalized into the frozen canonical
        # relation below; retaining both spellings would create a spurious
        # relation delta while losing the conditional Local-A meaning.
        relations = {relation for relation in relations
                     if not (bias_role in relation and left_role in relation)}
    conditional_bias = bool(bias_role and left_role and dest_role and BIAS_ML_RE.search(contract))
    if bias_role and left_role and connected(bias_role, left_role) and dest_role and connected(dest_role, left_role):
        relations.add("Bias.layout == ML == D.layout")
        if conditional_bias:
            relations.add("Local A present => A.layout == ML")
    if mnemonic == "TEXPDIF":
        required_relations = {
            "destination0.layout == source0.layout",
            "source0.layout == source1.layout",
        }
        if relations != required_relations:
            errors.append("TEXPDIF Local logical-layout relations are not closed")
    return {"layouts": {field: sorted(values) for field, values in sorted(accepted_layouts.items())},
            "relations": sorted(relations),
            "contract_layouts": {field: sorted(values) for field, values in sorted(contract_layouts.items())},
            "context_layouts": {field: sorted(values) for field, values in sorted(context_role_layouts.items())},
            "conditional_bias": conditional_bias}, errors


def _role_layout_map(model: dict[str, Any]) -> dict[str, list[str]]:
    return model.get("layouts", {})


def _bias_role(roles: list[dict[str, str]]) -> str | None:
    return next((role["field"] for role in roles if re.search(r"bias", role["role"], re.IGNORECASE)), None)


def _classify_tuple(mnemonic: str, role: str, layout: str, old_model: dict[str, Any], new_model: dict[str, Any]) -> str | None:
    if layout not in KNOWN_LAYOUTS:
        return None
    old_values = set(old_model.get("layouts", {}).get(role, []))
    new_values = set(new_model.get("layouts", {}).get(role, []))
    if mnemonic == "TEXPDIF" and layout in ALLOWED_LAYOUTS:
        return TEXPDIF_LAYOUT_CLASSIFICATION
    if (mnemonic == "TLEA" and role in {"destination0", "source0"} and
            layout in TLEA_ALLOWED_LAYOUTS and layout in new_values and
            layout not in old_values):
        return TLEA_LAYOUT_CLASSIFICATION
    if mnemonic == "TCVT" and layout == "RowMajor":
        return TCVT_PHYSICAL_SHAPE_CLASSIFICATION
    if mnemonic in EXACT_34 and layout in ALLOWED_LAYOUTS:
        # Exact operations are authorized only when the candidate contract
        # itself advertises the selected Local layouts for this role.
        if (new_values - old_values) & LOCAL_CUBE_LAYOUTS and layout in new_model.get("contract_layouts", {}).get(role, []):
            return "exact-34 Local layout restoration (ADR-CUBE-0013)"
    if mnemonic == "GMOV" and role in {"source0", "destination0"} and layout in LOCAL_CUBE_LAYOUTS:
        if layout in new_model.get("contract_layouts", {}).get(role, []) and layout not in old_values:
            return "GMOV Local M-layout extension (ADR-MEM-0009)"
    if mnemonic == "GMOV" and role in {"source0", "destination0"} and layout in {"ColumnMajor", "NZ", "ZN"}:
        # ADR-MEM-0009 (2026-09-13 amendment, breaking disclosure 2026-09-15)
        # retires the untested ordinary-layout peer copies left over from the
        # generic descriptor check; the complete Local GMOV layout set is
        # exactly {RowMajor, CUBE_M16, CUBE_M32}.
        if layout in old_values and layout not in new_values:
            return "GMOV ordinary-layout peer-copy retirement (ADR-MEM-0009)"
    if mnemonic in INDEXED_TLSU and old_values != new_values and new_values == ALLOWED_LAYOUTS:
        return INDEXED_TLSU_CLASSIFICATION
    if mnemonic in BIAS and role == new_model.get("bias_role"):
        if layout == "CUBE_N8" and layout in new_values and layout not in old_values:
            return CUBE_AUX_CELLREG_CLASSIFICATION
        if layout in ALLOWED_LAYOUTS and layout in new_values and layout not in old_values and layout in new_model.get("contract_layouts", {}).get(role, []):
            return "Matrix Bias resolved-M layout replacement (ADR-CUBE-0003/0006/0009)"
        if layout == "RowMajor" and layout in old_values and layout not in new_values:
            return "Matrix Bias resolved-M layout replacement (ADR-CUBE-0003/0006/0009)"
    return None


def _classify_relation(mnemonic: str, relation: str) -> str | None:
    """Classify a relation only after its operation owner extracted it.

    Relation records are kept separate from layout-tuple records in the
    receipt so every changed edge has the same explicit decision trail.  The
    extraction itself is general; this small allowlist only classifies the
    frozen Bias amendment and cannot make an unextracted edge pass.
    """
    if mnemonic == "TCVT":
        return TCVT_PHYSICAL_SHAPE_CLASSIFICATION
    if mnemonic == "TEXPDIF" and relation in {
        "destination0.layout == source0.layout",
        "source0.layout == source1.layout",
    }:
        return TEXPDIF_LAYOUT_CLASSIFICATION
    if mnemonic == "TLEA" and relation == "destination0.layout == source0.layout":
        return TLEA_LAYOUT_CLASSIFICATION
    if mnemonic in BIAS and relation in {
        "Bias.layout == ML == D.layout",
        "Local A present => A.layout == ML",
    }:
        return "Matrix Bias resolved-M layout replacement (ADR-CUBE-0003/0006/0009)"
    if mnemonic in INDEXED_TLSU and ".layout == " in relation:
        return INDEXED_TLSU_CLASSIFICATION
    return None


def _without_location(body: str) -> str:
    return "\n".join(line for line in body.splitlines()
                       if not re.search(r"TileLocation|\.location|\blocation\b", line, re.IGNORECASE))


def _helper_snapshot(source_map: dict[str, str], metadata: list[tuple[str, dict[str, Any]]]) -> tuple[dict[str, Any], list[str], dict[str, list[dict[str, Any]]]]:
    return _operation_reachability(source_map, metadata)


def _direct_callers(
    definitions: dict[str, list[dict[str, Any]]], target: str,
) -> set[tuple[str, str]]:
    return {
        (name, row["path"])
        for name, rows in definitions.items()
        for row in rows
        for call, _args in row["calls"]
        if call == target
    }


def _helper_expected_callers(spec: dict[str, Any]) -> set[tuple[str, str]]:
    return set(spec.get("callers", set())) | set(spec.get("additional_callers", set()))


def _issue371_b64_closure(
    after_map: dict[str, str], after_defs: dict[str, list[dict[str, Any]]]
) -> list[str]:
    """Validate the frozen M32 b64 double-CELL invariants without widening M16."""
    if "TileCubeM32B64DataType" not in after_defs:
        return []
    errors: list[str] = []
    double_path = "asl/tile/model/shape/cube-double-cell.asl"

    def body(name: str, path: str = double_path) -> str:
        rows = after_defs.get(name, [])
        if len(rows) != 1 or rows[0].get("path") != path:
            errors.append(f"Issue #371 helper owner mismatch: {name}")
            return ""
        return rows[0].get("body", "")

    dtype = body("TileCubeM32B64DataType")
    if set(re.findall(r"TileDataType_([A-Za-z0-9]+)", dtype)) != {
        "FP64", "S64", "U64"
    }:
        errors.append("Issue #371 M32 b64 data-type domain is not exactly FP64/S64/U64")

    a7 = body("TileA7DataTypeSupported", "asl/tile/model/legality/dtype-layout.asl")
    if set(re.findall(r"TileDataType_([A-Za-z0-9]+)", a7)) != {
        "FP64", "S64", "U64", "S32", "U32", "FP32", "S16", "U16",
        "FP16", "BF16",
    }:
        errors.append("Issue #371 TileA7 mnemonic owner domain is not exact")
    f3 = body("TileF3DataTypeSupported", "asl/tile/model/legality/dtype-layout.asl")
    if set(re.findall(r"TileDataType_([A-Za-z0-9]+)", f3)) != {
        "FP64", "FP32", "FP16", "BF16",
    }:
        errors.append("Issue #371 TileF3 unary SFU mnemonic owner domain is not exact")

    layout_dtype = body("TileCubeLayoutDataTypeSupported")
    if not (
        "layout == TileLayout_CUBE_M32" in layout_dtype
        and "TileCubeM32B64DataType(data_type)" in layout_dtype
        and "layout == TileLayout_CUBE_M16" not in layout_dtype
    ):
        errors.append("Issue #371 M16 b64 rejection or M32 b64 layout/type closure is missing")

    factor = body("TileCubePhysicalCellsPerLogicalGroup")
    if not (
        "layout == TileLayout_CUBE_M32" in factor
        and "TileCubeM32B64DataType(data_type)" in factor
        and "then return 2" in factor
        and factor.count("return 1;") == 1
    ):
        errors.append("Issue #371 double-CELL factor is not exactly two for M32 b64")

    groups = body("TileCubeLogicalGroupsForPhysicalCells")
    if not (
        "cell_count MOD factor == 0" in groups
        and "return cell_count DIVRM factor;" in groups
    ):
        errors.append("Issue #371 physical-to-logical CELL group count is not closed")

    cell_count = body(
        "TileCubeCellCountForColumns", "asl/tile/model/shape/cube-cell.asl"
    )
    storage_elements = body(
        "TileCubeStorageElementsForColumns", "asl/tile/model/shape/cube-cell.asl"
    )
    if "TileCubePhysicalCellsPerLogicalGroup(layout, data_type)" not in cell_count:
        errors.append("Issue #371 physical CELL count does not apply the double-CELL factor")
    if not (
        "TileCubeLogicalGroupsForPhysicalCells(" in storage_elements
        and "groups * cell_rows * cell_columns" in storage_elements
    ):
        errors.append("Issue #371 logical element count incorrectly counts physical CELL planes")

    plane_cell = body("TileCubeM32B64PlaneCellIndex")
    plane_word = body("TileCubeM32B64PlaneWordIndex")
    raw_read = body("TileCubeM32B64RawPlaneWord")
    raw_write = body("TileCubeM32B64WithRawPlaneWord")
    if "column * 2 + (if high_plane then 1 else 0)" not in plane_cell:
        errors.append("Issue #371 M32 b64 low/high plane CELL mapping is incomplete")
    if "return row;" not in plane_word:
        errors.append("Issue #371 M32 b64 plane word index must equal the logical row")
    if "value[63:32] else value[31:0]" not in raw_read:
        errors.append("Issue #371 M32 b64 raw read does not preserve both 32-bit planes")
    if not ("result[63:32] = raw" in raw_write and "result[31:0] = raw" in raw_write):
        errors.append("Issue #371 M32 b64 raw write does not preserve both 32-bit planes")

    subview = body(
        "BundleCubeSubviewDescriptorOf",
        "asl/block/model/operands/subview-descriptor.asl",
    )
    if not (
        "TileCubePhysicalCellRangeComplete(" in subview
        and "TileCubeLogicalGroupsForPhysicalCells(" in subview
    ):
        errors.append("Issue #371 CUBE subviews do not require complete double-CELL pairs")

    local_generation = after_map.get(
        "asl/block/model/operands/local-generation-cube.asl", ""
    )
    local_generation_validation = after_map.get(
        "asl/block/model/operands/local-generation-cube-validation.asl", ""
    )
    local_writer_effects = after_map.get(
        "asl/block/model/operands/local-generation-cube-writer-effects.asl", ""
    )
    if not (
        "TileCubePhysicalCellsPerLogicalGroup(" in local_generation
        and "extent MOD cells_per_group != 0" in local_generation
        and "TileCubePhysicalCellRangeComplete(" in local_generation_validation
        and "TileCubePhysicalCellRangeComplete(" in local_writer_effects
    ):
        errors.append("Issue #371 Local generation does not retain whole double-CELL pairs")

    broadcast_slot = body(
        "TileExpansionBroadcastSlot",
        "asl/tile/model/legality/reduction-and-expansion.asl",
    )
    if not (
        "layout == TileLayout_CUBE_M32 && element_bytes == 8" in broadcast_slot
        and "layout == TileLayout_CUBE_M16 && element_bytes == 8" not in broadcast_slot
        and set(LAYOUT_RE.findall(broadcast_slot)) == {"RowMajor", "CUBE_M32"}
    ):
        errors.append("Issue #371 broadcast slot is not restricted to M32 b64")
    return errors


def _issue374_shared_matrix_closure(
    after_defs: dict[str, list[dict[str, Any]]],
) -> list[str]:
    """Keep ColumnMajor private to packed Shared-B canonical read views."""
    if "BundleMatrixPrivateSharedViewLegal" not in after_defs:
        return []
    errors: list[str] = []
    shared_path = "asl/block/model/dispatch/shared-cube-matrix.asl"
    scale_path = "asl/block/model/dispatch/matrix-scale.asl"

    def body(name: str, path: str) -> str:
        rows = after_defs.get(name, [])
        if len(rows) != 1 or rows[0].get("path") != path:
            errors.append(f"Issue #374 Shared Matrix helper owner mismatch: {name}")
            return ""
        return rows[0].get("body", "")

    private_view = body("BundleMatrixPrivateSharedViewLegal", shared_path)
    compact_view = re.sub(r"\s+", " ", private_view)
    if not (
        "tile.layout == TileLayout_RowMajor || "
        "(allow_column_major_packed && tile.layout == TileLayout_ColumnMajor && "
        "TileDataTypeIsFourBit(data_type))" in compact_view and
        "tile.data_type == data_type" in compact_view and
        "SharedTileCapacityIsLegal(tile.capacity_bytes)" in compact_view
    ):
        errors.append(
            "Issue #374 private ColumnMajor view is not guarded by packed-type and role permission"
        )
    if set(LAYOUT_RE.findall(private_view)) != {"RowMajor", "ColumnMajor"}:
        errors.append(
            "Issue #374 private Shared view layout footprint is not exactly RowMajor/ColumnMajor"
        )

    expected_calls = {
        ("BundleMatrixCooperativeInfosMatchDimensions", scale_path,
         "left, m, k, left_type, FALSE"),
        ("BundleMatrixCooperativeInfosMatchDimensions", scale_path,
         "right, k, n, right_type, TRUE"),
        ("BundleMatrixCooperativeScalesLegal", scale_path,
         "left_scale, left.valid_rows as integer {1..65535}, left_groups, left_scale_type, FALSE"),
        ("BundleMatrixCooperativeScalesLegal", scale_path,
         "right_scale, right_groups, right.valid_columns as integer {1..65535}, right_scale_type, FALSE"),
    }
    actual_calls = {
        (name, row["path"], re.sub(r"\s+", " ", args).strip())
        for name, rows in after_defs.items()
        for row in rows
        for call, args in row["calls"]
        if call == "BundleMatrixPrivateSharedViewLegal"
    }
    if actual_calls != expected_calls:
        errors.append(
            "Issue #374 private ColumnMajor permission escaped the packed right-primary call site"
        )

    shared_source = body("BundleMatrixSharedSourceSchemaLegal", shared_path)
    compact_source = re.sub(r"\s+", " ", shared_source)
    if not (
        "shared.tile.layout == TileLayout_RowMajor" in compact_source and
        "TileLayout_ColumnMajor" not in shared_source and
        "!TileDataTypeIsFourBit(data_type) || shared.tile.columns MOD 2 == 0" in compact_source
    ):
        errors.append(
            "Issue #374 original Shared descriptors must remain RowMajor with packed even pitch"
        )

    right_materializer = body("MaterializeBundleSharedMatrixPrimary", shared_path)
    compact_right = re.sub(r"\s+", " ", right_materializer)
    if not (
        "var tile = source;" in compact_right and
        "tile.layout = if TileDataTypeIsFourBit(data_type) then "
        "TileLayout_ColumnMajor else TileLayout_RowMajor;" in compact_right
    ):
        errors.append(
            "Issue #374 private ColumnMajor storage is not limited to right-primary four-bit views"
        )

    left_materializer = body("MaterializeBundleSharedMatrixLeftPrimary", shared_path)
    if "tile.layout = TileLayout_RowMajor;" not in left_materializer:
        errors.append("Issue #374 Shared left-primary private layout changed")

    matrix_read = body(
        "MatrixReadLogicalElement", "asl/tile/model/execution/matrix-scale.asl"
    )
    compact_read = re.sub(r"\s+", " ", matrix_read)
    if not (
        "TileLogicalLinearIndex(tile, row, column)" in compact_read and
        "TileReadLogicalElement(tile, element)" in compact_read
    ):
        errors.append(
            "Issue #374 Matrix coordinate reads must use typed logical indexing"
        )
    return errors


def _issue395_shared_tmov_closure(
    after_map: dict[str, str],
    after_inventory: dict[str, Any],
    after_reach: dict[str, Any],
    after_defs: dict[str, list[dict[str, Any]]],
    operation_models_before: dict[tuple[str, str], dict[str, Any]],
    operation_models_after: dict[tuple[str, str], dict[str, Any]],
) -> list[str]:
    """Keep the new Function-2 Shared TMOV variant and its layout evidence exact."""
    if "TMOV" not in after_inventory["operations"]:
        # Small synthetic census fixtures do not model PTO instruction owners.
        return []
    errors: list[str] = []
    expected_models = {("TMOV", "direct"), ("TMOV", "bundle")}
    if not expected_models <= set(operation_models_after):
        return ["Issue #395 TMOV inventory must contain direct and bundle forms"]

    bundle_owner = after_inventory["operations"]["TMOV"]["form_owners"].get("bundle")
    if bundle_owner != "asl/block/execution/BSTART.TMOV.asl":
        errors.append("Issue #395 BSTART.TMOV bundle owner changed")
    bstart = after_map.get("asl/block/execution/BSTART.TMOV.asl", "")
    if not all(token in bstart for token in (
        "PTO-BSTART-TMOV-SHARED-001",
        "PTO-ISA-LEGACY-SHARED-MOVEMENT-001",
        "Function-2 Local CUBE_M32 or CUBE_M16",
        "M322ND or M162ND",
        "DTYPE_NONE",
        "B.ASSEMBLE",
        "B.SUBVIEW",
    )):
        errors.append("Issue #395 BSTART.TMOV contract lost the frozen Shared/CUBE owner text")

    selector = after_defs.get("TileDataLayoutIsCubeToSharedND", [])
    if len(selector) != 1 or selector[0].get("path") != "asl/block/model/state/control-state.asl":
        errors.append("Issue #395 M322ND/M162ND selector owner changed")
        selector_body = ""
    else:
        selector_body = re.sub(r"\s+", " ", selector[0].get("body", ""))
    if not (
        "return data_layout == Zeros{5} + 24 || data_layout == Zeros{5} + 25;"
        in selector_body
    ):
        errors.append("Issue #395 DATR conversion selector must be exactly codes 24 and 25")

    schema = after_defs.get("BundleSharedTMOVCubeToNDSchemaLegal", [])
    schema_body = re.sub(r"\s+", " ", schema[0].get("body", "")) if len(schema) == 1 else ""
    candidate = after_defs.get("BundleSharedTMOVCubeToNDCandidate", [])
    candidate_body = re.sub(r"\s+", " ", candidate[0].get("body", "")) if len(candidate) == 1 else ""
    if not (
        "data_layout == Zeros{5} + 24 then TileLayout_CUBE_M32 else TileLayout_CUBE_M16"
        in schema_body and
        "source_tile.layout != layout" in schema_body and
        "TileCubePhysicalColumnsFromCapacity(" in schema_body and
        "TileCarrierWidthCompatible(source_tile.data_type, operation_type)" in schema_body and
        "SharedTileFromLocalCubeToND(source" in candidate_body and
        "candidate.tile = SharedTileFromLocalCubeToND" in candidate_body
    ):
        errors.append("Issue #395 conversion schema lost its exact CUBE/source/ND candidate closure")

    old_direct = operation_models_before.get(("TMOV", "direct"), {})
    new_direct = operation_models_after.get(("TMOV", "direct"), {})
    old_bundle = operation_models_before.get(("TMOV", "bundle"), {})
    new_bundle = operation_models_after.get(("TMOV", "bundle"), {})
    if (
        old_direct.get("layouts") != new_direct.get("layouts") or
        old_direct.get("relations") != new_direct.get("relations") or
        set(old_bundle.get("layouts", {}).get("source0", [])) != ISSUE395_TMOV_LEGACY_LAYOUTS or
        set(new_bundle.get("layouts", {}).get("source0", [])) != ISSUE395_TMOV_LEGACY_LAYOUTS or
        set(old_bundle.get("layouts", {}).get("destination0", [])) != ISSUE395_TMOV_LEGACY_LAYOUTS or
        new_bundle.get("layouts", {}).get("destination0") != [] or
        old_bundle.get("relations") != new_bundle.get("relations")
    ):
        errors.append("Issue #395 TMOV direct/legacy Local layout and relation footprint changed")

    # The new helpers are separately classified with exact owner/layout/caller
    # sets in ISSUE395_SHARED_TMOV_HELPER_DEFINITION_DELTAS. Keep the mode and
    # schema roots reachable in this closure too, so an unreferenced valid
    # helper cannot stand in for the actual operation path.
    for name in (
        "BundleSharedTMOVCubeToNDSelected",
        "BundleSharedTMOVCubeToNDSchemaLegal",
        "BundleSharedTMOVCubeToNDCandidate",
        "BundleSharedTMOVGenerationModeLegal",
    ):
        if len(after_reach.get("helpers", {}).get(name, [])) != 1:
            errors.append(f"Issue #395 TMOV helper is not uniquely reachable: {name}")
    return errors


def _issue422_shared_nd_to_cube_closure(
    after_map: dict[str, str],
    after_reach: dict[str, Any],
    after_defs: dict[str, list[dict[str, Any]]],
) -> list[str]:
    """Keep reverse acceptance and conversion-mask safety dispatch exact."""
    if "BundleSharedTMOVSharedNDToCubeSelected" not in after_defs:
        return []
    errors: list[str] = []

    def body(name: str, path: str) -> str:
        rows = after_defs.get(name, [])
        if len(rows) != 1 or rows[0].get("path") != path:
            errors.append(f"Issue #422 helper owner mismatch: {name}")
            return ""
        return re.sub(r"\s+", " ", rows[0].get("body", ""))

    selector = body(
        "TileDataLayoutIsSharedNDToCube",
        "asl/block/model/state/control-state.asl",
    )
    if not (
        "return data_layout == Zeros{5} + 21 || data_layout == Zeros{5} + 22;"
        in selector
    ):
        errors.append(
            "Issue #422 Shared ND-to-CUBE DATR selector must be exactly codes 21 and 22"
        )

    forward_selector = body(
        "TileDataLayoutIsCubeToSharedND",
        "asl/block/model/state/control-state.asl",
    )
    if not (
        "return data_layout == Zeros{5} + 24 || data_layout == Zeros{5} + 25;"
        in forward_selector
    ):
        errors.append(
            "Issue #422 reverse selector changed the existing forward DATR selector"
        )

    conversion_selector = body(
        "TileDataLayoutIsCubeConversion",
        "asl/block/model/state/control-state.asl",
    )
    if not (
        "let code = UInt(data_layout);" in conversion_selector
        and "return 21 <= code && code <= 26;" in conversion_selector
    ):
        errors.append(
            "Issue #422 conversion-mask safety domain must remain exactly codes 21 through 26"
        )

    selected = body(
        "BundleSharedTMOVSharedNDToCubeSelected",
        "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl",
    )
    if not (
        "BundleTMOVSelected()" in selected and
        "TileDataLayoutIsSharedNDToCube(" in selected and
        "BundleSharedBindingPhysicalCount()" in selected
    ):
        errors.append("Issue #422 reverse DATR selector is not scoped to Shared TMOV")

    exact_mask_guards = (
        (
            "BundleExecutionMaskDataAttributesLegal",
            "asl/block/model/dispatch/command-data-attributes.asl",
            "if BundleTMOVSelected() && _BundleDataAttributesPresent && "
            "TileDataLayoutIsCubeConversion( _BundleDataAttributes.data_layout) "
            "then return !mask_present; end;",
        ),
        (
            "MarkSelectedBundleExecutionMaskCarrier",
            "asl/block/model/dispatch/execution-mask-schema.asl",
            "if BundleTMOVSelected() && _BundleDataAttributesPresent && "
            "TileDataLayoutIsCubeConversion( _BundleDataAttributes.data_layout) && "
            "(_BundleScalarBindings[[0]].execution_mask_present || "
            "_BundleScalarBindings[[1]].execution_mask_present || "
            "BundleExecutionMaskTileCarrierPresent(operation)) "
            "then return FALSE; end;",
        ),
    )
    for name, path, exact_guard in exact_mask_guards:
        mask_guard = body(name, path)
        if exact_guard not in mask_guard:
            errors.append(
                f"Issue #422 {name} must reject masks across every TMOV conversion selector before layout inference"
            )

    # The full matrix is independently enumerated by AVS. This closure keeps
    # the implementation predicate on the reverse path and rejects a missing
    # or duplicate semantic handler.
    for name in ISSUE422_SHARED_ND_TO_CUBE_HELPER_DEFINITION_DELTAS:
        rows = after_reach.get("helpers", {}).get(name, [])
        if len(rows) != 1:
            errors.append(f"Issue #422 helper is not uniquely reachable: {name}")
    return errors


# Each relocation preserves its historical before-side owner and layout domain.
# Caller paths below apply only to the mnemonic-local execution implementation.
READER_HELPER_OWNERS = {
    'ExecuteTileCompareAsToValue': 'asl/tile/elementwise-tile-tile/logical/TCMP.asl',
    'ExecuteTileCompareScalarAsToValue': 'asl/tile/tile-scalar-and-immediate/logical/TCMPS.asl',
    'ExecuteTileExpdifToValue': 'asl/tile/elementwise-tile-tile/transcendental/TEXPDIF.asl',
    'ExecuteTileFillScalarToValue': 'asl/tile/tile-scalar-and-immediate/initialization/TEXPANDS.asl',
    'ExecuteTileSelectCUBEGPRAsToValue': 'asl/tile/elementwise-tile-tile/logical/TSEL.asl',
    'ExecuteTileSelectScalarCUBEGPRAsToValue': 'asl/tile/tile-scalar-and-immediate/logical/TSELS.asl',
    'ExecuteTileSelectScalarToValue': 'asl/tile/tile-scalar-and-immediate/logical/TSELS.asl',
    'ExecuteTileSelectToValue': 'asl/tile/elementwise-tile-tile/logical/TSEL.asl',
    'ExecuteTileStoreSnapshot': 'asl/tile/memory-and-data-movement/regular/TSTORE.asl',
    'ExecuteTileStoreSnapshotProgress': 'asl/tile/memory-and-data-movement/regular/TSTORE.asl',
    'TCICubeToValue': 'asl/tile/irregular-and-complex/initialization/TCI.asl',
    'TCVTToValue': 'asl/tile/elementwise-tile-tile/format-conversion/TCVT.asl',
    'TFMAWithDestinationValue': 'asl/tile/elementwise-tile-tile/arithmetic/TFMA.asl',
    'TGPR2TToValue': 'asl/tile/layout-and-rearrangement/layout/TGPR2T.asl',
    'TLEAToValue': 'asl/tile/tile-scalar-and-immediate/arithmetic/TLEA.asl',
    'TLOADToValue': 'asl/tile/memory-and-data-movement/regular/TLOAD.asl',
}
READER_CALLER_PATHS = {
    ("ExecuteTileStoreSnapshotProgress", "asl/tile/model/memory/load-store.asl"):
        "asl/tile/memory-and-data-movement/regular/TSTORE.asl",
    ("TLOADShared", "asl/tile/model/memory/shared-movement.asl"):
        "asl/tile/memory-and-data-movement/regular/TLOAD.asl",
    ("TSTOREShared", "asl/tile/model/memory/shared-movement.asl"):
        "asl/tile/memory-and-data-movement/regular/TSTORE.asl",
    ("TSTORESharedPerPE", "asl/tile/model/memory/shared-movement.asl"):
        "asl/tile/memory-and-data-movement/regular/TSTORE.asl",
    ("TLOADToValue", "asl/tile/model/memory/load-store.asl"):
        "asl/tile/memory-and-data-movement/regular/TLOAD.asl",
    ('ExecuteTileCompareAsToValue', 'asl/tile/model/execution/comparison-value.asl'): 'asl/tile/elementwise-tile-tile/logical/TCMP.asl',
    ('ExecuteTileCompareScalarAsToValue', 'asl/tile/model/execution/comparison-value.asl'): 'asl/tile/tile-scalar-and-immediate/logical/TCMPS.asl',
    ('ExecuteTileExpdif', 'asl/tile/model/execution/expdif.asl'): 'asl/tile/elementwise-tile-tile/transcendental/TEXPDIF.asl',
    ('ExecuteTileFillScalar', 'asl/tile/model/execution/elementwise.asl'): 'asl/tile/tile-scalar-and-immediate/initialization/TEXPANDS.asl',
    ('ExecuteTileSelectCUBEGPR', 'asl/tile/model/execution/predicate-carriers.asl'): 'asl/tile/elementwise-tile-tile/logical/TSEL.asl',
    ('ExecuteTileSelectCUBEGPRAs', 'asl/tile/model/execution/predicate-carriers.asl'): 'asl/tile/elementwise-tile-tile/logical/TSEL.asl',
    ('ExecuteTileSelectCUBEGPRAsToValue', 'asl/tile/model/execution/predicate-carriers-value.asl'): 'asl/tile/elementwise-tile-tile/logical/TSEL.asl',
    ('ExecuteTileSelectScalarCUBEGPR', 'asl/tile/model/execution/predicate-carriers.asl'): 'asl/tile/tile-scalar-and-immediate/logical/TSELS.asl',
    ('ExecuteTileSelectScalarCUBEGPRAs', 'asl/tile/model/execution/predicate-carriers.asl'): 'asl/tile/tile-scalar-and-immediate/logical/TSELS.asl',
    ('ExecuteTileSelectScalarCUBEGPRAsToValue', 'asl/tile/model/execution/predicate-carriers-value.asl'): 'asl/tile/tile-scalar-and-immediate/logical/TSELS.asl',
    ('ExecuteTileStoreSnapshot', 'asl/tile/model/memory/load-store.asl'): 'asl/tile/memory-and-data-movement/regular/TSTORE.asl',
    ('MGATHER_MASKToValue', 'asl/tile/model/memory/gather-scatter-values.asl'): 'asl/tile/memory-and-data-movement/irregular/MGATHER_MASK.asl',
    ('TCICube', 'asl/tile/model/execution/generation.asl'): 'asl/tile/irregular-and-complex/initialization/TCI.asl',
    ('TCVT', 'asl/tile/model/numeric/formats.asl'): 'asl/tile/elementwise-tile-tile/format-conversion/TCVT.asl',
    ('TFMA', 'asl/tile/model/execution/fused-multiply-add.asl'): 'asl/tile/elementwise-tile-tile/arithmetic/TFMA.asl',
    ('TLEA', 'asl/tile/model/execution/lea.asl'): 'asl/tile/tile-scalar-and-immediate/arithmetic/TLEA.asl',
    ('TLOAD', 'asl/tile/model/memory/load-store.asl'): 'asl/tile/memory-and-data-movement/regular/TLOAD.asl',
    ('TSTORE', 'asl/tile/model/memory/load-store.asl'): 'asl/tile/memory-and-data-movement/regular/TSTORE.asl',
}
READER_REMOVED_CALLS = {
    'ExecuteTileBinaryToValue': ('ExecuteTileInstructionWithoutTimeWithDestinationValue', 'generated/scripts/generate-asl-decoders:decoder'),
    'ExecuteTileExpandToValue': ('ExecuteTileInstructionWithoutTimeWithDestinationValue', 'generated/scripts/generate-asl-decoders:decoder'),
    'ExecuteTileReductionToValue': ('ExecuteTileInstructionWithoutTimeWithDestinationValue', 'generated/scripts/generate-asl-decoders:decoder'),
    'ExecuteTileScalarToValue': ('ExecuteTileInstructionWithoutTimeWithDestinationValue', 'generated/scripts/generate-asl-decoders:decoder'),
    'ExecuteTileUnaryToValue': ('ExecuteTileInstructionWithoutTimeWithDestinationValue', 'generated/scripts/generate-asl-decoders:decoder'),
    'TGATHERToValue': ('TGATHER', 'asl/tile/model/execution/indexed-rearrangement.asl'),
}
READER_MOVED_COMPARISON_AND_FILL = {
    'ExecuteTileCompare': (
        'asl/tile/model/execution/comparison.asl',
        'asl/tile/elementwise-tile-tile/logical/TCMP.asl',
        {
            ('InstructionContractExecute_TCMP', 'asl/tile/elementwise-tile-tile/logical/TCMP.asl'),
        },
        {
            ('ExecuteTCMP', 'asl/tile/elementwise-tile-tile/logical/TCMP.asl'),
        },
    ),
    'ExecuteTileCompareAs': (
        'asl/tile/model/execution/comparison.asl',
        'asl/tile/elementwise-tile-tile/logical/TCMP.asl',
        {
            ('ExecuteTileCompare', 'asl/tile/model/execution/comparison.asl'),
        },
        {
            ('ExecuteTileCompare', 'asl/tile/elementwise-tile-tile/logical/TCMP.asl'),
        },
    ),
    'ExecuteTileCompareScalar': (
        'asl/tile/model/execution/comparison.asl',
        'asl/tile/tile-scalar-and-immediate/logical/TCMPS.asl',
        {
            ('InstructionContractExecute_TCMPS', 'asl/tile/tile-scalar-and-immediate/logical/TCMPS.asl'),
        },
        {
            ('ExecuteTCMPS', 'asl/tile/tile-scalar-and-immediate/logical/TCMPS.asl'),
        },
    ),
    'ExecuteTileCompareScalarAs': (
        'asl/tile/model/execution/comparison.asl',
        'asl/tile/tile-scalar-and-immediate/logical/TCMPS.asl',
        {
            ('ExecuteTileCompareScalar', 'asl/tile/model/execution/comparison.asl'),
        },
        {
            ('ExecuteTileCompareScalar', 'asl/tile/tile-scalar-and-immediate/logical/TCMPS.asl'),
        },
    ),
    'ExecuteTileFillScalar': (
        'asl/tile/model/execution/elementwise.asl',
        'asl/tile/tile-scalar-and-immediate/initialization/TEXPANDS.asl',
        {
            ('InstructionContractExecute_TEXPANDS', 'asl/tile/tile-scalar-and-immediate/initialization/TEXPANDS.asl'),
        },
        {
            ('ExecuteTEXPANDS', 'asl/tile/tile-scalar-and-immediate/initialization/TEXPANDS.asl'),
        },
    ),
    'ExecuteTileSelect': (
        'asl/tile/model/execution/comparison.asl',
        'asl/tile/elementwise-tile-tile/logical/TSEL.asl',
        {
            ('InstructionContractExecute_TSEL', 'asl/tile/elementwise-tile-tile/logical/TSEL.asl'),
        },
        {
            ('ExecuteTSEL', 'asl/tile/elementwise-tile-tile/logical/TSEL.asl'),
        },
    ),
    'ExecuteTileSelectAs': (
        'asl/tile/model/execution/comparison.asl',
        'asl/tile/elementwise-tile-tile/logical/TSEL.asl',
        {
            ('ExecuteTileSelect', 'asl/tile/model/execution/comparison.asl'),
        },
        {
            ('ExecuteTileSelect', 'asl/tile/elementwise-tile-tile/logical/TSEL.asl'),
        },
    ),
    'ExecuteTileSelectScalar': (
        'asl/tile/model/execution/comparison.asl',
        'asl/tile/tile-scalar-and-immediate/logical/TSELS.asl',
        {
            ('InstructionContractExecute_TSELS', 'asl/tile/tile-scalar-and-immediate/logical/TSELS.asl'),
        },
        {
            ('ExecuteTSELS', 'asl/tile/tile-scalar-and-immediate/logical/TSELS.asl'),
        },
    ),
    'ExecuteTileSelectScalarAs': (
        'asl/tile/model/execution/comparison.asl',
        'asl/tile/tile-scalar-and-immediate/logical/TSELS.asl',
        {
            ('ExecuteTileSelectScalar', 'asl/tile/model/execution/comparison.asl'),
        },
        {
            ('ExecuteTileSelectScalar', 'asl/tile/tile-scalar-and-immediate/logical/TSELS.asl'),
        },
    ),
    'TileCompareCUBEScalarToGPRAs': (
        'asl/tile/model/execution/predicate-carriers.asl',
        'asl/tile/tile-scalar-and-immediate/logical/TCMPS.asl',
        {
            ('ExecuteBundleComparisonGPRCarrier', 'asl/block/model/dispatch/tile-execution.asl'),
            ('TileCompareCUBEScalarToGPR', 'asl/tile/model/execution/predicate-carriers.asl'),
        },
        {
            ('ExecuteBundleComparisonGPRCarrier', 'asl/block/model/dispatch/predicate-destination.asl'),
            ('TileCompareCUBEScalarToGPR', 'asl/tile/tile-scalar-and-immediate/logical/TCMPS.asl'),
        },
    ),
    'TileCompareCUBEToGPRAs': (
        'asl/tile/model/execution/comparison.asl',
        'asl/tile/elementwise-tile-tile/logical/TCMP.asl',
        {
            ('ExecuteBundleComparisonGPRCarrier', 'asl/block/model/dispatch/tile-execution.asl'),
            ('TileCompareCUBEToGPR', 'asl/tile/model/execution/comparison.asl'),
        },
        {
            ('ExecuteBundleComparisonGPRCarrier', 'asl/block/model/dispatch/predicate-destination.asl'),
            ('TileCompareCUBEToGPR', 'asl/tile/elementwise-tile-tile/logical/TCMP.asl'),
        },
    ),
}
READER_EXECUTION_CLASSIFICATION = "mnemonic-local Tile execution relocation"


def _reader_caller_paths(callers: set[tuple[str, str]]) -> set[tuple[str, str]]:
    return {(name, READER_CALLER_PATHS.get((name, path), path))
            for name, path in callers}


def _reader_helper_spec(name: str, spec: dict[str, Any]) -> dict[str, Any]:
    callers = set(spec["after_callers"])
    if name in READER_REMOVED_CALLS:
        callers.remove(READER_REMOVED_CALLS[name])
    return {
        **spec,
        "after": [(READER_HELPER_OWNERS.get(name, path), layouts)
                  for path, layouts in spec["after"]],
        "after_callers": _reader_caller_paths(callers),
    }


def _helper_deltas(before: dict[str, Any], after: dict[str, Any], before_defs: dict[str, list[dict[str, Any]]], after_defs: dict[str, list[dict[str, Any]]], authorized_helper_names: set[str], allow_texpdif_changes: bool = False, allow_tlea_changes: bool = False, reader_execution: bool = False) -> tuple[list[dict[str, Any]], list[str]]:
    rows: list[dict[str, Any]] = []
    errors: list[str] = []
    issue371_b64_active = "TileCubeM32B64DataType" in after["helpers"]
    readable_new_names = set(READABLE_SHARED_HELPER_RENAMES.values())
    for name in sorted(set(before["helpers"]) | set(after["helpers"])):
        # Operation roots are retained in operation_reachability for
        # operation-specific extraction, but their body changes are accounted
        # for by the per-operation signatures rather than the shared-helper
        # delta ledger.  A root mutation that changes reachability still
        # fails through the operation delta/closure checks.
        if name.startswith("TileOperandsLegal_"):
            continue
        if name in readable_new_names:
            continue
        if name in READABLE_SHARED_HELPER_RENAMES:
            renamed = READABLE_SHARED_HELPER_RENAMES[name]
            old_defs = before["helpers"].get(name, [])
            new_defs = after["helpers"].get(renamed, [])
            old_bodies = {
                row["path"]: next(
                    (item["body"] for item in before_defs.get(name, [])
                     if item["path"] == row["path"]), ""
                )
                for row in old_defs
            }
            new_bodies = {
                row["path"]: next(
                    (item["body"] for item in after_defs.get(renamed, [])
                     if item["path"] == row["path"]), ""
                )
                for row in new_defs
            }
            token = re.compile(r"\b[A-Za-z_][A-Za-z0-9_]*\b")
            normalized_old = {
                path: token.sub(
                    lambda match: READABLE_SHARED_HELPER_RENAMES.get(
                        match.group(), match.group()
                    ), body
                )
                for path, body in old_bodies.items()
            }
            old_callers = _direct_callers(before_defs, name)
            new_callers = _direct_callers(after_defs, renamed)
            expected_callers = {
                (READABLE_TLSU_CALLER_RENAMES.get(caller, caller), path)
                for caller, path in old_callers
            }
            removed, added = READABLE_TLSU_CALLER_CHANGES.get(name, (set(), set()))
            if removed <= expected_callers:
                expected_callers = (expected_callers - removed) | added
            if reader_execution and renamed == "TileElementAddress":
                expected_callers = _reader_caller_paths(expected_callers) | {
                    ("TLOADGMAddress", "asl/tile/memory-and-data-movement/regular/TLOAD.asl"),
                    ("TSTOREGMAddress", "asl/tile/memory-and-data-movement/regular/TSTORE.asl"),
                }
            valid = (
                [(row["path"], row["layouts"]) for row in old_defs] ==
                [(row["path"], row["layouts"]) for row in new_defs] and
                normalized_old == new_bodies and
                expected_callers == new_callers
            )
            if not valid:
                errors.append(f"readable shared-helper rename mismatch: {name} -> {renamed}")
            rows.append({
                "name": renamed,
                "previous_name": name,
                "classification": (
                    READABLE_SHARED_HELPER_CLASSIFICATION if valid else "UNCLASSIFIED"
                ),
                "before": old_defs,
                "after": new_defs,
                "before_callers": sorted(old_callers),
                "after_callers": sorted(new_callers),
            })
            continue
        old_defs, new_defs = before["helpers"].get(name, []), after["helpers"].get(name, [])
        if len(old_defs) != len(new_defs) or [row["path"] for row in old_defs] != [row["path"] for row in new_defs]:
            if issue371_b64_active and name in ISSUE371_HELPER_DEFINITION_DELTAS:
                spec = ISSUE371_HELPER_DEFINITION_DELTAS[name]
                old_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"]))) for row in old_defs
                )
                new_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"]))) for row in new_defs
                )
                expected_old = sorted(
                    (path, tuple(sorted(layouts))) for path, layouts in spec["before"]
                )
                expected_new = sorted(
                    (path, tuple(sorted(layouts))) for path, layouts in spec["after"]
                )
                valid = old_shape == expected_old and new_shape == expected_new
                if not valid:
                    errors.append(f"unauthorized Issue #371 helper definition delta: {name}")
                rows.append({
                    "name": name,
                    "classification": ISSUE371_B64_CLASSIFICATION if valid else "UNCLASSIFIED",
                    "before": old_defs,
                    "after": new_defs,
                    "owner_decision": ISSUE371_B64_CLASSIFICATION,
                })
                continue
            if name in R4_NEW_HELPERS:
                spec = R4_NEW_HELPERS[name]
                expected_layouts = set(spec["layouts"])
                actual_callers = _direct_callers(after_defs, name)
                valid = (
                    not old_defs and len(new_defs) == 1 and
                    new_defs[0]["path"] == spec["path"] and
                    set(new_defs[0]["layouts"]) == expected_layouts and
                    actual_callers == _helper_expected_callers(spec)
                )
                owner_decision = spec.get(
                    "owner_decision", R4_OWNER_DECISIONS[spec["decision"]]
                )
                if not valid:
                    errors.append(f"unauthorized Issue #338 helper definition delta: {name}")
                    rows.append({"name": name, "classification": "UNCLASSIFIED",
                                 "before": old_defs, "after": new_defs,
                                 "owner_decision": owner_decision})
                else:
                    rows.append({"name": name, "classification": R4_LAYOUT_CLASSIFICATION,
                                 "before": old_defs, "after": new_defs,
                                 "owner_decision": owner_decision,
                                 "additional_callers": sorted(spec.get("additional_callers", set()))})
                continue
            if name in ISSUE356_REDUCTION_HELPER_DEFINITION_DELTAS:
                spec = ISSUE356_REDUCTION_HELPER_DEFINITION_DELTAS[name]
                old_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in old_defs
                )
                new_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in new_defs
                )
                expected_old_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in spec["before"]
                )
                expected_new_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in spec["after"]
                )
                before_callers = _direct_callers(before_defs, name)
                after_callers = _direct_callers(after_defs, name)
                valid = (
                    old_shape == expected_old_shape and
                    new_shape == expected_new_shape and
                    before_callers == spec["before_callers"] and
                    after_callers == spec["after_callers"]
                )
                if not valid:
                    errors.append(
                        f"Issue #356/#357 reduction helper owner/layout/caller closure mismatch: {name}"
                    )
                rows.append({
                    "name": name,
                    "classification": ISSUE356_REDUCTION_CLASSIFICATION if valid else "UNCLASSIFIED",
                    "before": old_defs,
                    "after": new_defs,
                    "before_callers": sorted(before_callers),
                    "after_callers": sorted(after_callers),
                    "owner_decision": ISSUE356_REDUCTION_CLASSIFICATION,
                })
                continue
            helper_spec = None
            if name in ISSUE360_GM_OBLIGATION_HELPERS:
                helper_spec = ISSUE360_GM_OBLIGATION_HELPERS[name]
                helper_classification = ISSUE360_GM_OBLIGATION_HELPER_CLASSIFICATION
                helper_issue = "Issue #360 GM-obligation"
            elif name in ISSUE374_SHARED_MATRIX_HELPER_DEFINITION_DELTAS:
                helper_spec = ISSUE374_SHARED_MATRIX_HELPER_DEFINITION_DELTAS[name]
                helper_classification = ISSUE374_SHARED_MATRIX_CLASSIFICATION
                helper_issue = "Issue #374 Shared Matrix"
            elif name in ISSUE395_SHARED_TMOV_HELPER_DEFINITION_DELTAS:
                helper_spec = ISSUE395_SHARED_TMOV_HELPER_DEFINITION_DELTAS[name]
                helper_classification = ISSUE395_SHARED_TMOV_CLASSIFICATION
                helper_issue = "Issue #395 Shared TMOV"
            elif name in ISSUE395_WRITER_EFFECT_HELPER_DEFINITION_DELTAS:
                helper_spec = ISSUE395_WRITER_EFFECT_HELPER_DEFINITION_DELTAS[name]
                helper_classification = ISSUE395_WRITER_EFFECT_CLASSIFICATION
                helper_issue = "Issue #395 writer effect"
            elif name in ISSUE422_SHARED_ND_TO_CUBE_HELPER_DEFINITION_DELTAS:
                helper_spec = ISSUE422_SHARED_ND_TO_CUBE_HELPER_DEFINITION_DELTAS[name]
                helper_classification = ISSUE422_SHARED_ND_TO_CUBE_CLASSIFICATION
                helper_issue = "Issue #422 reverse Shared ND-to-CUBE TMOV"
            if helper_spec is not None:
                if reader_execution:
                    helper_spec = _reader_helper_spec(name, helper_spec)
                old_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in old_defs
                )
                new_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in new_defs
                )
                expected_old_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in helper_spec["before"]
                )
                expected_new_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in helper_spec["after"]
                )
                before_callers = _direct_callers(before_defs, name)
                after_callers = _direct_callers(after_defs, name)
                valid = (
                    old_shape == expected_old_shape and
                    new_shape == expected_new_shape and
                    before_callers == helper_spec["before_callers"] and
                    after_callers == helper_spec["after_callers"]
                )
                if not valid:
                    errors.append(
                        f"{helper_issue} helper owner/layout/caller closure mismatch: {name}"
                    )
                rows.append({
                    "name": name,
                    "classification": (
                        helper_classification if valid else "UNCLASSIFIED"
                    ),
                    "before": old_defs,
                    "after": new_defs,
                    "before_callers": sorted(before_callers),
                    "after_callers": sorted(after_callers),
                    "owner_decision": helper_classification,
                })
                continue
            if name in ISSUE349_PREDICATECELL_HELPER_DEFINITION_DELTAS:
                spec = ISSUE349_PREDICATECELL_HELPER_DEFINITION_DELTAS[name]
                old_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in old_defs
                )
                new_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in new_defs
                )
                expected_old_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in spec["before"]
                )
                expected_new_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in spec["after"]
                )
                before_callers = _direct_callers(before_defs, name)
                after_callers = _direct_callers(after_defs, name)
                valid = (
                    old_shape == expected_old_shape and
                    new_shape == expected_new_shape and
                    before_callers == spec["before_callers"] and
                    after_callers == spec["after_callers"]
                )
                if not valid:
                    errors.append(
                        f"Issue #349 PredicateCell helper owner/layout/caller closure mismatch: {name}"
                    )
                rows.append({
                    "name": name,
                    "classification": (
                        ISSUE349_PREDICATECELL_CLASSIFICATION
                        if valid else "UNCLASSIFIED"
                    ),
                    "before": old_defs,
                    "after": new_defs,
                    "before_callers": sorted(before_callers),
                    "after_callers": sorted(after_callers),
                    "owner_decision": ISSUE349_PREDICATECELL_CLASSIFICATION,
                })
                continue
            if name in RECONCILIATION_HELPER_DELTAS:
                spec = RECONCILIATION_HELPER_DELTAS[name]
                def shape(rows):
                    return sorted((row["path"], tuple(sorted(row["layouts"]))) for row in rows)
                def expected(rows):
                    return sorted((path, tuple(sorted(layouts))) for path, layouts in rows)
                before_callers = _direct_callers(before_defs, name)
                after_callers = _direct_callers(after_defs, name)
                valid = (shape(old_defs) == expected(spec["before"]) and
                         shape(new_defs) == expected(spec["after"]) and
                         before_callers == spec["before_callers"] and
                         after_callers == spec["after_callers"])
                if not valid:
                    errors.append(f"reconciliation helper owner/layout/caller closure mismatch: {name}")
                rows.append({"name": name, "classification": "reconciled helper closure" if valid else "UNCLASSIFIED",
                             "before": old_defs, "after": new_defs,
                             "before_callers": sorted(before_callers), "after_callers": sorted(after_callers)})
                continue
            if name in EXECUTION_MASK_HELPER_DEFINITION_DELTAS:
                spec = EXECUTION_MASK_HELPER_DEFINITION_DELTAS[name]
                old_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in old_defs
                )
                new_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in new_defs
                )
                expected_old_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in spec["before"]
                )
                expected_new_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in spec["after"]
                )
                valid = (old_shape == expected_old_shape and
                         new_shape == expected_new_shape)
                if not valid:
                    errors.append(
                        f"unauthorized ExecutionMask support helper definition delta: {name}"
                    )
                    rows.append({"name": name, "classification": "UNCLASSIFIED",
                                 "before": old_defs, "after": new_defs,
                                 "owner_decision": EXECUTION_MASK_HELPER_CLASSIFICATION})
                else:
                    rows.append({"name": name,
                                 "classification": EXECUTION_MASK_HELPER_CLASSIFICATION,
                                 "before": old_defs, "after": new_defs,
                                 "owner_decision": EXECUTION_MASK_HELPER_CLASSIFICATION})
                continue
            if name in ROW_EXPANSION_BROADCAST_HELPER_DEFINITION_DELTAS:
                spec = ROW_EXPANSION_BROADCAST_HELPER_DEFINITION_DELTAS[name]
                classification = (
                    spec.get("classification_issue371")
                    if issue371_b64_active and "classification_issue371" in spec
                    else ROW_EXPANSION_BROADCAST_HELPER_CLASSIFICATION
                )
                old_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in old_defs
                )
                new_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in new_defs
                )
                expected_old_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in spec["before"]
                )
                expected_new_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in spec.get(
                        "after_issue371" if issue371_b64_active else "after",
                        spec["after"],
                    )
                )
                valid = (old_shape == expected_old_shape and
                         new_shape == expected_new_shape)
                if not valid:
                    errors.append(
                        f"unauthorized Issue #207 row-expansion broadcast helper definition delta: {name}"
                    )
                    rows.append({"name": name, "classification": "UNCLASSIFIED",
                                 "before": old_defs, "after": new_defs,
                                 "owner_decision": classification})
                else:
                    rows.append({"name": name,
                                 "classification": classification,
                                 "before": old_defs, "after": new_defs,
                                 "owner_decision": classification})
                continue
            if reader_execution and name in READER_MOVED_COMPARISON_AND_FILL:
                old_path, new_path, old_callers, new_callers = READER_MOVED_COMPARISON_AND_FILL[name]
                valid = (
                    len(old_defs) == len(new_defs) == 1
                    and old_defs[0]["path"] == old_path and new_defs[0]["path"] == new_path
                    and not old_defs[0]["layouts"] and not new_defs[0]["layouts"]
                    and _direct_callers(before_defs, name) == old_callers
                    and _direct_callers(after_defs, name) == new_callers
                )
                if not valid:
                    errors.append(f"mnemonic-local Tile helper owner/layout/caller mismatch: {name}")
                classification = (
                    EXECUTION_MASK_HELPER_CLASSIFICATION
                    if name in EXECUTION_MASK_HELPER_BODY_CHANGES
                    else READER_EXECUTION_CLASSIFICATION
                )
                rows.append({"name": name, "before": old_defs, "after": new_defs,
                             "classification": classification if valid else "UNCLASSIFIED"})
                continue
            if allow_texpdif_changes and name in TEXPDIF_COMMON_HELPERS:
                valid_change = False
                if name == "TileExpandExpdifTypePairLegal":
                    valid_change = len(old_defs) == 1 and not new_defs
                elif name in TEXPDIF_COMMON_HELPER_PATHS:
                    valid_change = (
                        len(new_defs) == 1 and
                        new_defs[0]["path"] == (
                            "asl/tile/elementwise-tile-tile/transcendental/TEXPDIF.asl"
                            if reader_execution and name == "ExecuteTileExpdif"
                            else TEXPDIF_COMMON_HELPER_PATHS[name]
                        ) and
                        len(old_defs) <= 1
                    )
                if not valid_change:
                    errors.append(f"unauthorized TEXPDIF common-helper definition change: {name}")
                    rows.append({"name": name, "classification": "UNCLASSIFIED",
                                 "before": old_defs, "after": new_defs})
                else:
                    rows.append({"name": name,
                                 "classification": TEXPDIF_LAYOUT_CLASSIFICATION,
                                 "before": old_defs, "after": new_defs})
                continue
            if allow_tlea_changes and name in TLEA_NEW_HELPER_PATHS:
                valid_change = (
                    not old_defs and len(new_defs) == 1 and
                    new_defs[0]["path"] == TLEA_NEW_HELPER_PATHS[name] and
                    not new_defs[0]["layouts"]
                )
                if not valid_change:
                    errors.append(f"unauthorized TLEA common-helper definition change: {name}")
                rows.append({
                    "name": name,
                    "classification": TLEA_LAYOUT_CLASSIFICATION if valid_change else "UNCLASSIFIED",
                    "before": old_defs,
                    "after": new_defs,
                    "owner_decision": OWNER_DECISIONS["TLEA"],
                })
                continue
            if name in FPATR_EFFECTIVE_TYPE_HELPERS:
                # This Issue #345 classification authorizes only the two new,
                # layout-free helpers. Do not let the helper allowlist mask a
                # removal, duplicate, relocation, or layout-bearing addition.
                if old_defs or len(new_defs) != 1 or new_defs[0]["layouts"]:
                    errors.append(
                        f"unauthorized B.FPATR effective-type helper definition delta: {name}"
                    )
                    rows.append({"name": name, "classification": "UNCLASSIFIED",
                                 "before": old_defs, "after": new_defs})
                else:
                    rows.append({"name": name,
                                 "classification": FPATR_EFFECTIVE_TYPE_CLASSIFICATION,
                                 "before": old_defs, "after": new_defs})
                continue
            if (name in TCI_PHYSICAL_COLUMN_HELPERS or
                    name in CUBE_REDUCTION_PHYSICAL_GEOMETRY_HELPERS or
                    name in INDEXED_TLSU_HELPERS or
                    name in PACKED_X2_ROW_LOCAL_HELPERS or
                    name in TCVT_PHYSICAL_SHAPE_HELPERS or
                    name in LOCAL_SINGLE_M_BLOCK_HELPERS or
                    name in PROFILE_FOLD_HELPERS or
                    name in CUBE_AUX_CELLREG_HELPERS):
                classification = (TCI_PHYSICAL_COLUMN_CLASSIFICATION
                                  if name in TCI_PHYSICAL_COLUMN_HELPERS
                                  else CUBE_REDUCTION_PHYSICAL_GEOMETRY_CLASSIFICATION
                                  if name in CUBE_REDUCTION_PHYSICAL_GEOMETRY_HELPERS
                                  else INDEXED_TLSU_CLASSIFICATION
                                  if name in INDEXED_TLSU_HELPERS
                                  else PACKED_X2_ROW_LOCAL_CLASSIFICATION
                                  if name in PACKED_X2_ROW_LOCAL_HELPERS
                                  else TCVT_PHYSICAL_SHAPE_CLASSIFICATION
                                  if name in TCVT_PHYSICAL_SHAPE_HELPERS
                                  else LOCAL_SINGLE_M_BLOCK_CLASSIFICATION
                                  if name in LOCAL_SINGLE_M_BLOCK_HELPERS
                                  else PROFILE_FOLD_CLASSIFICATION
                                  if name in PROFILE_FOLD_HELPERS
                                  else CUBE_AUX_CELLREG_CLASSIFICATION)
                rows.append({"name": name, "classification": classification,
                             "before": old_defs, "after": new_defs})
                continue
            if name in INDEXED_TLSU_RANGE_HELPER_DEFINITION_DELTAS:
                spec = INDEXED_TLSU_RANGE_HELPER_DEFINITION_DELTAS[name]
                old_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in old_defs
                )
                new_shape = sorted(
                    (row["path"], tuple(sorted(row["layouts"])))
                    for row in new_defs
                )
                expected_old_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in spec["before"]
                )
                expected_new_shape = sorted(
                    (path, tuple(sorted(layouts)))
                    for path, layouts in spec["after"]
                )
                before_callers = _direct_callers(before_defs, name)
                after_callers = _direct_callers(after_defs, name)
                valid = (
                    old_shape == expected_old_shape and
                    new_shape == expected_new_shape and
                    before_callers == spec["before_callers"] and
                    after_callers == spec["after_callers"]
                )
                if not valid:
                    errors.append(
                        f"Issue #414 indexed TLSU range helper owner/layout/caller closure mismatch: {name}"
                    )
                rows.append({
                    "name": name,
                    "classification": (
                        INDEXED_TLSU_RANGE_HELPER_CLASSIFICATION
                        if valid else "UNCLASSIFIED"
                    ),
                    "before": old_defs,
                    "after": new_defs,
                    "before_callers": sorted(before_callers),
                    "after_callers": sorted(after_callers),
                    "owner_decision": INDEXED_TLSU_RANGE_HELPER_CLASSIFICATION,
                })
                continue
            errors.append(f"common-helper definition set changed: {name}")
            rows.append({"name": name, "classification": "UNCLASSIFIED", "before": old_defs, "after": new_defs})
            continue
        for old, new in zip(old_defs, new_defs):
            old_body = next((row["body"] for row in before_defs.get(name, []) if row["path"] == old["path"]), "")
            new_body = next((row["body"] for row in after_defs.get(name, []) if row["path"] == new["path"]), "")
            if old["sha256"] == new["sha256"]:
                continue
            classification = "TileLocation retirement" if _without_location(old_body) == _without_location(new_body) else None
            if name in EXECUTION_MASK_HELPER_BODY_CHANGES:
                expected_path, expected_layouts = EXECUTION_MASK_HELPER_BODY_CHANGES[name]
                valid = (
                    old["path"] == expected_path and new["path"] == expected_path and
                    set(old["layouts"]) == set(expected_layouts) and
                    set(new["layouts"]) == set(expected_layouts)
                )
                if not valid:
                    errors.append(
                        f"unauthorized ExecutionMask support helper owner/layout change: {name}"
                    )
                    classification = None
                else:
                    classification = EXECUTION_MASK_HELPER_CLASSIFICATION
            if name in ISSUE356_REDUCTION_HELPER_BODY_CHANGES:
                spec = ISSUE356_REDUCTION_HELPER_BODY_CHANGES[name]
                before_callers = _direct_callers(before_defs, name)
                after_callers = _direct_callers(after_defs, name)
                valid = (
                    old["path"] == spec["path"] and new["path"] == spec["path"] and
                    set(old["layouts"]) == set(spec["layouts"]) and
                    set(new["layouts"]) == set(spec["layouts"]) and
                    before_callers == set(spec["before_callers"]) and
                    after_callers == (set() if reader_execution else spec["after_callers"])
                    and (not reader_execution or _reader_local_value_owners(
                        after_defs, ISSUE356_REDUCTION_OPERATION_CALLERS))
                )
                if not valid:
                    errors.append(
                        f"Issue #356/#357 reduction helper owner/layout/caller closure mismatch: {name}"
                    )
                    classification = None
                else:
                    classification = ISSUE356_REDUCTION_CLASSIFICATION
            if name in FPATR_EFFECTIVE_TYPE_HELPERS:
                if old["layouts"] or new["layouts"]:
                    errors.append(
                        f"unauthorized B.FPATR effective-type helper layout change: {name}"
                    )
                else:
                    classification = FPATR_EFFECTIVE_TYPE_CLASSIFICATION
            if issue371_b64_active and name in ISSUE371_HELPER_BODY_CHANGES:
                expected_path = ISSUE371_HELPER_BODY_CHANGES[name]
                valid = (
                    old["path"] == expected_path and new["path"] == expected_path and
                    not old["layouts"] and not new["layouts"]
                )
                if not valid:
                    errors.append(f"unauthorized Issue #371 helper body delta: {name}")
                    classification = None
                else:
                    classification = ISSUE371_B64_CLASSIFICATION
            if classification is None and name in CUBE_REDUCTION_PHYSICAL_GEOMETRY_HELPERS:
                classification = CUBE_REDUCTION_PHYSICAL_GEOMETRY_CLASSIFICATION
            if classification is None and name in PACKED_X2_ROW_LOCAL_HELPERS:
                classification = PACKED_X2_ROW_LOCAL_CLASSIFICATION
            if classification is None and name in TCVT_PHYSICAL_SHAPE_HELPERS:
                classification = TCVT_PHYSICAL_SHAPE_CLASSIFICATION
            if classification is None and name in LOCAL_SINGLE_M_BLOCK_HELPERS:
                classification = LOCAL_SINGLE_M_BLOCK_CLASSIFICATION
            if classification is None and name in CUBE_AUX_CELLREG_HELPERS:
                classification = CUBE_AUX_CELLREG_CLASSIFICATION
            if (classification is None and allow_texpdif_changes and
                    name in TEXPDIF_COMMON_HELPERS):
                classification = TEXPDIF_LAYOUT_CLASSIFICATION
            if (classification is None and allow_tlea_changes and
                    name in TLEA_COMMON_HELPERS):
                classification = TLEA_LAYOUT_CLASSIFICATION
            if reader_execution and name == "TileInfoWithCellByte":
                # The migration exposes the pre-existing b64-aware helper to
                # additional call-graph roots. Its body is identical to 7c0e64883.
                if (old["path"] == new["path"] == "asl/tile/model/execution/rearrangement.asl"
                        and not old["layouts"] and not new["layouts"]
                        and new["sha256"] ==
                        "f25baac6f9cb609960bd36c00fe7866c2ec392f8b485e93d006bce56ef322355"):
                    classification = READER_EXECUTION_CLASSIFICATION
            if classification is None and name in authorized_helper_names:
                classification = "operation-scoped accepted layout/relation owner"
            if name == R4_EXECUTION_HELPER["name"]:
                expected_path = R4_EXECUTION_HELPER["path"]
                if (name not in authorized_helper_names or len(old_defs) != 1 or
                        len(new_defs) != 1 or old_defs[0]["path"] != expected_path or
                        new_defs[0]["path"] != expected_path or old["layouts"] or
                        new["layouts"]):
                    errors.append(f"unauthorized Issue #338 operation-scoped helper change: {name}")
                    classification = None
                else:
                    classification = R4_LAYOUT_CLASSIFICATION
            payload_index_inherited = (
                name in TCI_PAYLOAD_INDEX_HELPERS and
                (set(new["layouts"]) - ALLOWED_LAYOUTS) <= (set(old["layouts"]) - ALLOWED_LAYOUTS))
            packed_x2_layout_inherited = (
                name in PACKED_X2_ROW_LOCAL_HELPERS and
                set(new["layouts"]) == set(old["layouts"]))
            if (set(new["layouts"]) - ALLOWED_LAYOUTS and
                    name not in LOCATION_RETIREMENT_LAYOUT_HELPERS and
                    name not in CUBE_AUX_CELLREG_HELPERS and
                    not payload_index_inherited and
                    name not in LOCAL_SINGLE_M_BLOCK_HELPERS and
                    not packed_x2_layout_inherited):
                errors.append(f"unauthorized common-helper layout change: {name}: {new['layouts']}")
                classification = None
            elif name in LOCATION_RETIREMENT_LAYOUT_HELPERS and classification is None:
                classification = "TileLocation retirement"
            elif name in TCI_PAYLOAD_INDEX_HELPERS and classification is None:
                classification = TCI_PAYLOAD_INDEX_CLASSIFICATION
            if classification is None:
                errors.append(f"unclassified common-helper change: {name} ({old['path']})")
            row = {"name": name, "path": old["path"], "classification": classification or "UNCLASSIFIED",
                   "before_sha256": old["sha256"], "after_sha256": new["sha256"],
                   "before_layouts": old["layouts"], "after_layouts": new["layouts"]}
            if name == R4_EXECUTION_HELPER["name"] and classification is not None:
                row["owner_decision"] = R4_OWNER_DECISIONS["expansion"]
            if name in ISSUE356_REDUCTION_HELPER_BODY_CHANGES:
                row["before_callers"] = sorted(_direct_callers(before_defs, name))
                row["after_callers"] = sorted(_direct_callers(after_defs, name))
                row["owner_decision"] = ISSUE356_REDUCTION_CLASSIFICATION
            rows.append(row)
    return rows, errors


def _operation_key_rows(inventory: dict[str, Any]) -> dict[tuple[str, str], dict[str, Any]]:
    return {(m, f): row for m, op in inventory["operations"].items() for f in op["forms"]
            for row in [{"mnemonic": m, "form": f, "owner": op["form_owners"].get(f, op["path"]),
                         "meta": op["meta"], "roles": op["roles"], "path": op["path"],
                         "bundle_owner": op["form_owners"].get("bundle")}]}


def _reader_local_value_owners(
    definitions: dict[str, list[dict[str, Any]]], operations: set[tuple[str, str]],
) -> bool:
    for entry, path in operations:
        direct = definitions.get(entry, [])
        prepared = definitions.get(entry + "ToValue", [])
        if (len(direct) != 1 or len(prepared) != 1
                or direct[0]["path"] != path or prepared[0]["path"] != path
                or not any(name == entry + "ToValue" for name, _ in direct[0]["calls"])):
            return False
    return True


def _r4_layout_relation_closure(
    before_inventory: dict[str, Any], after_inventory: dict[str, Any],
    before_reach: dict[str, Any], after_reach: dict[str, Any],
    before_defs: dict[str, list[dict[str, Any]]], after_defs: dict[str, list[dict[str, Any]]],
    operation_models_before: dict[tuple[str, str], dict[str, Any]],
    operation_models_after: dict[tuple[str, str], dict[str, Any]],
    reader_execution: bool,
) -> tuple[list[str], set[str]]:
    """Check the frozen r4 layout/relation and operation-helper owner contract."""
    available = set(after_inventory["operations"])
    if not (available & R4_LAYOUT_OPERATIONS):
        # Small synthetic census fixtures do not model PTO instruction owners.
        return [], set()

    errors: list[str] = []
    expected_keys = {(mnemonic, form) for mnemonic in R4_LAYOUT_OPERATIONS
                     for form in ("direct", "bundle")}
    actual_keys = {key for key in operation_models_after if key[0] in R4_LAYOUT_OPERATIONS}
    if actual_keys != expected_keys:
        errors.append("Issue #338 r4 inventory must contain direct and bundle forms for exactly its 18 operations")

    for mnemonic in sorted(R4_LAYOUT_OPERATIONS):
        old_op = before_inventory["operations"].get(mnemonic)
        new_op = after_inventory["operations"].get(mnemonic)
        if old_op is None or new_op is None:
            errors.append(f"Issue #338 r4 operation is missing from baseline or candidate: {mnemonic}")
            continue
        if set(new_op.get("forms", [])) != {"direct", "bundle"}:
            errors.append(f"Issue #338 r4 operation forms changed: {mnemonic}")
        expected_roles = (
            ["destination0", "source0"] if mnemonic in R4_UNARY_LAYOUT_OPERATIONS
            else ["destination0", "source0", "source1"]
        )
        actual_roles = [role["field"] for role in new_op.get("roles", [])]
        if actual_roles != expected_roles:
            errors.append(f"Issue #338 r4 layout-bearing operand roles changed: {mnemonic}")
        expected_layouts = (LOCAL_CUBE_LAYOUTS if mnemonic in R4_PACK_UNPACK_OPERATIONS
                            else ALLOWED_LAYOUTS)
        expected_by_role = {role: set(expected_layouts) for role in expected_roles}
        expected_relations = {
            f"destination0.layout == {role}.layout" for role in expected_roles[1:]
        }
        for form in ("direct", "bundle"):
            key = (mnemonic, form)
            old_model = operation_models_before.get(key)
            new_model = operation_models_after.get(key)
            if old_model is None or new_model is None:
                continue
            actual_layouts = {role: set(values) for role, values in new_model.get("layouts", {}).items()}
            contract_layouts = {role: set(values) for role, values in new_model.get("contract_layouts", {}).items()}
            if actual_layouts != expected_by_role or contract_layouts != expected_by_role:
                errors.append(f"Issue #338 r4 layout closure mismatch: {mnemonic}/{form}")
            old_relations = set(old_model.get("relations", []))
            new_relations = set(new_model.get("relations", []))
            if new_relations != expected_relations:
                errors.append(f"Issue #338 r4 same-layout relation closure mismatch: {mnemonic}/{form}")
            if old_relations != new_relations:
                errors.append(f"Issue #338 r4 relation changed from baseline: {mnemonic}/{form}")

    # The closed predicates remain the sole layout-domain owners for these
    # contracts. Compare both sides so hidden helper widening cannot pass.
    for name, spec in R4_LAYOUT_DOMAIN_HELPERS.items():
        old_domain, old_error = _static_layout_domain(before_defs, name, spec["path"])
        new_domain, new_error = _static_layout_domain(after_defs, name, spec["path"])
        if old_error:
            errors.append(f"Issue #338 r4 baseline layout owner invalid: {old_error}")
        elif old_domain != set(spec["layouts"]):
            errors.append(f"Issue #338 r4 baseline layout domain mismatch: {name}")
        if new_error:
            errors.append(f"Issue #338 r4 candidate layout owner invalid: {new_error}")
        elif new_domain != set(spec["layouts"]):
            errors.append(f"Issue #338 r4 candidate layout domain mismatch: {name}")
        if not old_error and not new_error and old_domain != new_domain:
            errors.append(f"Issue #338 r4 layout domain changed from baseline: {name}")

    for name, spec in R4_NEW_HELPERS.items():
        old_rows = before_defs.get(name, [])
        new_rows = after_defs.get(name, [])
        helper_rows = after_reach.get("helpers", {}).get(name, [])
        valid = (
            not old_rows and len(new_rows) == 1 and
            new_rows[0].get("path") == spec["path"] and
            not LAYOUT_RE.findall(new_rows[0].get("body", "")) and
            len(helper_rows) == 1 and not helper_rows[0].get("layouts") and
            _direct_callers(after_defs, name) == _helper_expected_callers(spec)
        )
        if not valid:
            errors.append(f"Issue #338 r4 helper owner/layout/caller closure mismatch: {name}")

    # ExecuteTileExpand is authorized only for the semantic handlers of the
    # sixteen frozen expansion operations, with one owner-path caller each.
    expected_execution_callers: set[tuple[str, str]] = set()
    handled_expansions: set[str] = set()
    for mnemonic, op in after_inventory["operations"].items():
        records = op.get("meta", {}).get("catalog_records", [])
        handlers = {record.get("semantic_handler") for record in records if isinstance(record, dict)}
        if "ExecuteTileExpand" in handlers:
            handled_expansions.add(mnemonic)
            expected_execution_callers.add((contract_symbol("Execute", mnemonic), op["path"]))
    expected_before_callers: set[tuple[str, str]] = set()
    handled_before_expansions: set[str] = set()
    for mnemonic, op in before_inventory["operations"].items():
        records = op.get("meta", {}).get("catalog_records", [])
        handlers = {record.get("semantic_handler") for record in records if isinstance(record, dict)}
        if "ExecuteTileExpand" in handlers:
            handled_before_expansions.add(mnemonic)
            # The frozen comparison object predates the global readable-symbol
            # migration.  Its exact caller identity remains part of the
            # canary, while the candidate uses contract_symbol above.
            expected_before_callers.add((f"InstructionContractExecute_{mnemonic}", op["path"]))
    old_execution_defs = before_defs.get(R4_EXECUTION_HELPER["name"], [])
    new_execution_defs = after_defs.get(R4_EXECUTION_HELPER["name"], [])
    old_execution_helpers = before_reach.get("helpers", {}).get(R4_EXECUTION_HELPER["name"], [])
    new_execution_helpers = after_reach.get("helpers", {}).get(R4_EXECUTION_HELPER["name"], [])
    execution_valid = (
        handled_expansions == R4_EXPANSION_OPERATIONS and
        _direct_callers(after_defs, R4_EXECUTION_HELPER["name"]) ==
        (set() if reader_execution else expected_execution_callers) and
        (not reader_execution or _reader_local_value_owners(after_defs, expected_execution_callers)) and
        handled_before_expansions == R4_EXPANSION_OPERATIONS and
        _direct_callers(before_defs, R4_EXECUTION_HELPER["name"]) == expected_before_callers and
        len(old_execution_defs) == 1 and len(new_execution_defs) == 1 and
        old_execution_defs[0].get("path") == R4_EXECUTION_HELPER["path"] and
        new_execution_defs[0].get("path") == R4_EXECUTION_HELPER["path"] and
        len(old_execution_helpers) == 1 and len(new_execution_helpers) == 1 and
        not old_execution_helpers[0].get("layouts") and
        not new_execution_helpers[0].get("layouts")
    )
    if not execution_valid:
        errors.append("Issue #338 r4 ExecuteTileExpand must remain scoped to the sixteen expansion operations")
    return errors, ({R4_EXECUTION_HELPER["name"]} if not errors else set())


def _census_texts(before_map: dict[str, str], after_map: dict[str, str], baseline: str, candidate: str,
                  candidate_head: str = "working-tree", enforce_closure: bool = True,
                  candidate_ref: str = "working-tree") -> dict[str, Any]:
    after_map, generated_dispatcher_errors = _include_issue395_generated_writer_dispatcher(
        after_map, candidate_ref
    )
    before_meta, errors = _metadata_map(before_map)
    errors.extend(generated_dispatcher_errors)
    after_meta, after_errors = _metadata_map(after_map)
    errors.extend(after_errors)
    before_inventory, e = _inventory(before_meta)
    errors.extend(e)
    after_inventory, e = _inventory(after_meta)
    errors.extend(e)
    before_keys = set(before_inventory["keys"])
    after_keys = set(after_inventory["keys"])
    before_has_texpdif = any(mnemonic == "TEXPDIF" for mnemonic, _form, _role in before_keys)
    after_has_texpdif = any(mnemonic == "TEXPDIF" for mnemonic, _form, _role in after_keys)
    before_has_tlea = any(mnemonic == "TLEA" for mnemonic, _form, _role in before_keys)
    after_has_tlea = any(mnemonic == "TLEA" for mnemonic, _form, _role in after_keys)
    expected_texpdif_addition = (
        {
            ("TEXPDIF", form, role)
            for form in ("direct", "bundle")
            for role in ("destination0", "source0", "source1")
        }
        if after_has_texpdif and not before_has_texpdif
        else set()
    )
    expected_tlea_addition = (
        {
            ("TLEA", form, role)
            for form in ("direct", "bundle")
            for role in ("destination0", "source0")
        }
        if after_has_tlea and not before_has_tlea
        else set()
    )
    if (before_keys - after_keys or
            after_keys - before_keys != expected_texpdif_addition | expected_tlea_addition):
        errors.append("authoritative inventory changed: missing/unknown/duplicate mnemonic/form/role ownership")
    before_reach, e, before_defs = _helper_snapshot(before_map, before_meta)
    errors.extend(e)
    after_reach, e, after_defs = _helper_snapshot(after_map, after_meta)
    errors.extend(e)
    # These store helpers remain defined but no longer occur in the generic
    # operation reachability closure after the by-value store split. Audit
    # their owner, layout domain and every caller independently of reachability.
    store_path = "asl/tile/model/memory/load-store.asl"
    tstore_path = "asl/tile/memory-and-data-movement/regular/TSTORE.asl"
    store_helpers = {
        "ExecuteTileStoreSnapshot": (
            tstore_path, {("TSTOREFromValue", tstore_path)}),
        "ExecuteTileStoreSnapshotProgress": (
            tstore_path, {
                ("ExecuteTileStoreSnapshot", tstore_path),
                ("ProgressKernelGMObligationsForCore",
                 "asl/tile/model/memory/gm-obligation-progress.asl"),
            }),
        "TileStoreFootprintIsValidated": (
            store_path, {("TSTOREFromValue", tstore_path)}),
        "TileStoreHasActiveElements": (
            store_path, {("TSTOREFromValue", tstore_path)}),
    }
    if "TSTOREFromValue" in after_defs:
        for name, (owner, callers) in store_helpers.items():
            definitions = after_defs.get(name, [])
            if (len(definitions) != 1 or definitions[0]["path"] != owner or
                    set(LAYOUT_RE.findall(definitions[0]["body"])) or
                    _direct_callers(after_defs, name) != callers):
                errors.append(f"TSTORE by-value helper owner/layout/caller closure mismatch: {name}")
    errors.extend(_issue371_b64_closure(after_map, after_defs))
    errors.extend(_issue374_shared_matrix_closure(after_defs))
    baseline_fixture, fixture_errors, fixture_payload = _load_baseline_fixture(before_inventory, baseline)
    errors.extend(fixture_errors)
    old_rows, new_rows = _operation_key_rows(before_inventory), _operation_key_rows(after_inventory)
    operation_models_before: dict[tuple[str, str], dict[str, Any]] = {}
    operation_models_after: dict[tuple[str, str], dict[str, Any]] = {}
    for key in sorted(set(old_rows) | set(new_rows)):
        if key not in new_rows:
            continue
        new = new_rows[key]
        mnemonic, form = key
        new_context = after_map.get(new.get("bundle_owner", ""), "") if form == "bundle" else ""
        if key not in old_rows:
            old_model = {"layouts": {}, "relations": [], "contract_layouts": {},
                         "context_layouts": {}, "conditional_bias": False}
        else:
            old = old_rows[key]
            old_context = before_map.get(old.get("bundle_owner", ""), "") if form == "bundle" else ""
            if baseline_fixture is not None:
                fixture_row = baseline_fixture[key]
                old_model = {"layouts": fixture_row.get("L0", {}),
                             "relations": fixture_row.get("R0", []),
                             "contract_layouts": fixture_row.get("L0", {}),
                             "context_layouts": {}, "conditional_bias": False}
                e = []
            else:
                old_model, e = _operation_model(
                    old["meta"], before_map.get(old["path"], ""), before_reach, before_defs,
                    context_text=old_context)
                errors.extend(f"{key[0]}:{key[1]}: {error}" for error in e)
        new_model, e = _operation_model(new["meta"], after_map.get(new["path"], ""), after_reach, after_defs,
                                        context_text=new_context)
        errors.extend(f"{key[0]}:{key[1]}: {error}" for error in e)
        old_model["bias_role"] = _bias_role(old["roles"])
        new_model["bias_role"] = _bias_role(new["roles"])
        operation_models_before[key], operation_models_after[key] = old_model, new_model

    issue395_errors = _issue395_shared_tmov_closure(
        after_map, after_inventory, after_reach, after_defs,
        operation_models_before, operation_models_after,
    )
    errors.extend(issue395_errors)
    issue395_contract_valid = not issue395_errors
    errors.extend(_issue422_shared_nd_to_cube_closure(
        after_map, after_reach, after_defs,
    ))

    for key, new_model in operation_models_after.items():
        old_model = operation_models_before[key]
        for side, model in (("L0", old_model), ("L1", new_model)):
            empty_roles = sorted(role for role, values in model.get("layouts", {}).items() if not values)
            if key == ("TMOV", "bundle") and side == "L1" and issue395_contract_valid:
                empty_roles = [role for role in empty_roles if role != "destination0"]
            if empty_roles:
                errors.append(f"{key[0]}:{key[1]}: empty layout-bearing {side} role(s): {', '.join(empty_roles)}")

    for (mnemonic, form), model in operation_models_after.items():
        if mnemonic == "TEXPDIF":
            roles = set(model.get("layouts", {}))
            if roles != {"destination0", "source0", "source1"}:
                errors.append(f"TEXPDIF Local layout-role closure missing for {form}")
            if any(set(model.get("layouts", {}).get(role, [])) != ALLOWED_LAYOUTS
                   for role in roles):
                errors.append(f"TEXPDIF Local layout set is not closed for {form}")
            if set(model.get("relations", [])) != {
                "destination0.layout == source0.layout",
                "source0.layout == source1.layout",
            }:
                errors.append(f"TEXPDIF Local layout relations are not closed for {form}")
        if mnemonic == "TLEA":
            roles = set(model.get("layouts", {}))
            if roles != {"destination0", "source0"}:
                errors.append(f"TLEA Local layout-role closure missing for {form}")
            if any(set(model.get("layouts", {}).get(role, [])) != TLEA_ALLOWED_LAYOUTS
                   for role in roles):
                errors.append(f"TLEA Local layout set is not closed for {form}")
            if set(model.get("relations", [])) != {
                "destination0.layout == source0.layout",
            }:
                errors.append(f"TLEA Local layout relations are not closed for {form}")
        if mnemonic not in INDEXED_TLSU:
            continue
        role_fields = list(model.get("layouts", {}))
        expected_relations = {
            f"{role_fields[0]}.layout == {role}.layout"
            for role in role_fields[1:]
        } if role_fields else set()
        if set(model.get("relations", [])) != expected_relations:
            errors.append(
                f"indexed TLSU same-layout relation closure missing "
                f"for {mnemonic}/{form}"
            )

    reader_execution = "func ExecuteTADDToValue(" in after_map.get(
        "asl/tile/elementwise-tile-tile/arithmetic/TADD.asl", ""
    )
    r4_errors, r4_authorized_helpers = _r4_layout_relation_closure(
        before_inventory, after_inventory, before_reach, after_reach,
        before_defs, after_defs, operation_models_before, operation_models_after, reader_execution,
    )
    errors.extend(r4_errors)
    r4_contract_valid = not r4_errors

    changed_records: list[dict[str, Any]] = []
    deltas: list[dict[str, Any]] = []
    authorized_helpers: set[str] = set(r4_authorized_helpers)
    for key in sorted(set(operation_models_before) | set(operation_models_after)):
        if key not in operation_models_before or key not in operation_models_after:
            continue
        mnemonic, form = key
        old_model, new_model = operation_models_before[key], operation_models_after[key]
        old_layouts, new_layouts = old_model.get("layouts", {}), new_model.get("layouts", {})
        old_rel, new_rel = set(old_model.get("relations", [])), set(new_model.get("relations", []))
        old_tuples = {(mnemonic, form, role, layout) for role, values in old_layouts.items() for layout in values}
        new_tuples = {(mnemonic, form, role, layout) for role, values in new_layouts.items() for layout in values}
        tuple_delta = sorted(old_tuples ^ new_tuples)
        relation_delta = sorted(old_rel ^ new_rel)
        tuple_delta_classified = True
        for item in tuple_delta:
            _m, _f, role, layout = item
            classification = _classify_tuple(mnemonic, role, layout, old_model, new_model)
            if (classification is None and key == ("TMOV", "bundle") and
                    issue395_contract_valid and role == "destination0" and
                    layout in ISSUE395_TMOV_LEGACY_LAYOUTS and
                    old_layouts.get("destination0") == sorted(ISSUE395_TMOV_LEGACY_LAYOUTS) and
                    new_layouts.get("destination0") == []):
                classification = ISSUE395_SHARED_TMOV_CLASSIFICATION
            if (classification is None and r4_contract_valid and
                    mnemonic in R4_LAYOUT_OPERATIONS and
                    item in (new_tuples - old_tuples)):
                expected_layouts = (LOCAL_CUBE_LAYOUTS if mnemonic in R4_PACK_UNPACK_OPERATIONS
                                    else ALLOWED_LAYOUTS)
                if layout in expected_layouts:
                    classification = R4_LAYOUT_CLASSIFICATION
            deltas.append({"tuple": list(item), "owner": new_rows[key]["owner"], "mnemonic": mnemonic, "form": form,
                           "classification": classification or "UNCLASSIFIED",
                           "owner_decision": OWNER_DECISIONS.get(
                               "BIAS" if mnemonic in BIAS else
                                "EXACT_34" if mnemonic in EXACT_34 else
                                "INDEXED_TLSU" if mnemonic in INDEXED_TLSU else
                                "R4_PACK_UNPACK" if mnemonic in R4_PACK_UNPACK_OPERATIONS else
                                "R4_EXPANSION" if mnemonic in R4_EXPANSION_OPERATIONS else
                                mnemonic, "none")})
            if classification is None:
                tuple_delta_classified = False
                errors.append(f"unclassified layout delta for {mnemonic}/{form} ({role}): {item}")
        for relation in relation_delta:
            classification = _classify_relation(mnemonic, relation)
            deltas.append({"relation": relation, "owner": new_rows[key]["owner"],
                           "mnemonic": mnemonic, "form": form,
                           "classification": classification or "UNCLASSIFIED",
                           "owner_decision": OWNER_DECISIONS.get(
                               "BIAS" if mnemonic in BIAS else
                                "INDEXED_TLSU" if mnemonic in INDEXED_TLSU else
                                "R4_PACK_UNPACK" if mnemonic in R4_PACK_UNPACK_OPERATIONS else
                                "R4_EXPANSION" if mnemonic in R4_EXPANSION_OPERATIONS else
                                mnemonic, "none")})
            if classification is None:
                errors.append(f"unclassified relation delta for {mnemonic}/{form}: {relation}")
        if mnemonic in BIAS:
            historical_m_layout_bias = (
                bool(old_model.get("conditional_bias")) or
                bool(new_model.get("conditional_bias")) or
                "Bias.layout == ML == D.layout" in old_rel)
            if historical_m_layout_bias and "Bias.layout == ML == D.layout" not in new_rel:
                errors.append(f"required Bias layout equality missing for {mnemonic}/{form}")
            if historical_m_layout_bias and "Local A present => A.layout == ML" not in new_rel:
                errors.append(f"required Bias conditional-A relation missing for {mnemonic}/{form}")
        if tuple_delta or relation_delta:
            changed_records.append({"owner": new_rows[key]["owner"], "mnemonic": mnemonic, "form": form,
                                    "L0": old_layouts, "L1": new_layouts, "R0": sorted(old_rel), "R1": sorted(new_rel),
                                    "tuple_deltas": [list(item) for item in tuple_delta],
                                    "relation_deltas": relation_delta})
        if tuple_delta or relation_delta:
            for row in after_reach["operation_reachability"]:
                if row["mnemonic"] == mnemonic and row["form"] == form and tuple_delta_classified:
                    if mnemonic in R4_LAYOUT_OPERATIONS:
                        if mnemonic in R4_EXPANSION_OPERATIONS and r4_contract_valid:
                            authorized_helpers.add(R4_EXECUTION_HELPER["name"])
                    elif mnemonic == "TEXPDIF":
                        authorized_helpers.update(
                            set(row["common_helpers"]) & TEXPDIF_COMMON_HELPERS
                        )
                    elif mnemonic == "TLEA":
                        authorized_helpers.update(
                            set(row["common_helpers"]) & TLEA_COMMON_HELPERS
                        )
                    else:
                        authorized_helpers.update(row["common_helpers"])

    # Keep the accepted r4 expansion, TEXPDIF, and TLEA helper changes scoped
    # to their independently classified operation deltas.
    helper_deltas, helper_errors = _helper_deltas(
        before_reach, after_reach, before_defs, after_defs, authorized_helpers,
        allow_texpdif_changes=after_has_texpdif and not before_has_texpdif,
        allow_tlea_changes=after_has_tlea and not before_has_tlea,
        reader_execution=reader_execution,
    )
    errors.extend(helper_errors)
    if enforce_closure:
        expected = set(EXACT_34) | set(BIAS) | INDEXED_TLSU | {"GMOV"}
        for mnemonic in EXACT_34:
            rows = [key for key in operation_models_after if key[0] == mnemonic]
            if not rows or any(set(operation_models_after[key].get("layouts", {}).get(role, [])) != ALLOWED_LAYOUTS
                               for key in rows for role in operation_models_after[key].get("layouts", {})):
                errors.append(f"exact-34 layout closure missing for {mnemonic}")
        for key, model in operation_models_after.items():
            mnemonic, form = key
            if mnemonic == "GMOV":
                for role in ("source0", "destination0"):
                    if set(model.get("layouts", {}).get(role, [])) != ALLOWED_LAYOUTS:
                        errors.append(f"GMOV layout closure missing for {form}/{role}")
                if "scalar0" in model.get("layouts", {}):
                    errors.append("GMOV scalar0 incorrectly treated as layout-bearing")
            if mnemonic in BIAS:
                bias_role = model.get("bias_role")
                expected_bias_layouts = (
                    BIAS_LOCAL_LAYOUTS if not model.get("conditional_bias")
                    else LOCAL_CUBE_LAYOUTS)
                if not bias_role or set(model.get("layouts", {}).get(bias_role, [])) != expected_bias_layouts:
                    errors.append(f"Bias layout closure missing for {mnemonic}/{form}")
            if mnemonic in INDEXED_TLSU:
                for role, layouts in model.get("layouts", {}).items():
                    if set(layouts) != ALLOWED_LAYOUTS:
                        errors.append(
                            f"indexed TLSU layout closure missing for "
                            f"{mnemonic}/{form}/{role}"
                        )
            if mnemonic not in expected and (set(model.get("relations", [])) or model.get("layouts")):
                # Non-target operations are checked by baseline equality below;
                # this branch documents that an operation with no layout roles
                # is still inventoried but not assigned a synthetic role.
                pass
        for key in sorted(set(operation_models_before) & set(operation_models_after)):
            if key[0] not in set(EXACT_34) | set(BIAS) | INDEXED_TLSU | {"GMOV", "TCVT", "TEXPDIF", "TLEA"} | R4_LAYOUT_OPERATIONS and not (key == ("TMOV", "bundle") and issue395_contract_valid):
                if (operation_models_before[key].get("layouts") != operation_models_after[key].get("layouts") or
                        operation_models_before[key].get("relations") != operation_models_after[key].get("relations")):
                    # Location retirement is represented only in helper graph;
                    # operation layout/relation signatures must remain stable.
                    errors.append(f"unrelated operation layout/relation changed: {key[0]}/{key[1]}")
        # Exact and GMOV same-layout predicates are invariant across location
        # retirement and Local extension.
        for key in sorted(set(operation_models_before) & set(operation_models_after)):
            if key[0] in set(EXACT_34) | {"GMOV"} and operation_models_before[key].get("relations") != operation_models_after[key].get("relations"):
                errors.append(f"same-layout relation changed for {key[0]}/{key[1]}")
    location_refs = sorted(path for path, text in after_map.items() if path.endswith(".asl") and re.search(r"TileLocation|\.location", text))
    if location_refs:
        errors.append("portable normative TileLocation residue: " + ", ".join(location_refs))
    inventory_receipt = [{"mnemonic": m, "form": f, "role": role, "owner": new_rows[(m, f)]["owner"]}
                        for m, f, role in after_inventory["keys"]]
    signature_receipt = []
    for key in sorted(set(operation_models_before) | set(operation_models_after)):
        signature_receipt.append({
            "mnemonic": key[0], "form": key[1],
            "L0": _role_layout_map(operation_models_before.get(key, {})),
            "L1": _role_layout_map(operation_models_after.get(key, {})),
            "R0": operation_models_before.get(key, {}).get("relations", []),
            "R1": operation_models_after.get(key, {}).get("relations", []),
        })
    empty_layout_sets = [
        {"mnemonic": key[0], "form": key[1], "side": side, "role": role}
        for key in sorted(operation_models_before)
        for side, model in (("L0", operation_models_before[key]), ("L1", operation_models_after[key]))
        for role, values in model.get("layouts", {}).items() if not values
    ]
    return {
        "schema": "pto.layout-relation-census.v3", "baseline": baseline, "operative_baseline": baseline,
        "candidate": candidate, "candidate_head": candidate_head, "candidate_identity": "immutable-asl-tree",
        "candidate_only_authorized_against": baseline,
        "original_durable_provenance": "fbdfc56bef714a98a080461d926d54dcfbaf851e",
        "refreshed_dispatch_baseline": "cbd64442b0585271fed2db633578b9fb1541e1d9",
        "source_path_count": len(after_map), "exact_34": EXACT_34, "bias_operations": list(BIAS),
        "inventory": inventory_receipt,
        "inventory_key": "(mnemonic, direct-or-bundle form, layout-bearing Tile operand/destination role)",
        "authoritative_inventory": _complete_inventory_receipt(after_inventory),
        "authoritative_inventory_key": "(mnemonic, direct-or-bundle form, catalog Tile operand/destination role; layout_bearing is explicit)",
        "empty_layout_sets": empty_layout_sets,
        "baseline_binding": {
            "object": baseline, "complete": baseline_fixture is not None,
            "method": ("complete immutable fixture cross-checked against authoritative baseline inventory"
                        if baseline_fixture is not None else "derived authoritative operation/form/role extraction"),
            **({"fixture": str(BASELINE_FIXTURE_PATH.relative_to(ROOT)),
               "fixture_sha256": hashlib.sha256(BASELINE_FIXTURE_PATH.read_bytes()).hexdigest()}
               if fixture_payload is not None else {}),
        },
        "operation_signatures": signature_receipt,
        "reachability": {"before": before_reach, "after": after_reach},
        "common_helper_deltas": sorted(helper_deltas, key=lambda row: (row["name"], row.get("path", ""))),
        "changed_records": sorted(changed_records, key=lambda row: (row["mnemonic"], row["form"], row["owner"])),
        "delta": sorted(deltas, key=lambda row: (
            row.get("tuple", []), row.get("relation", ""), row["owner"]
        )),
        "tile_location_normative_refs": location_refs, "errors": sorted(set(errors)), "pass": not errors,
    }


def census(baseline: str, candidate: str) -> dict[str, Any]:
    paths = source_paths(baseline, candidate)
    candidate_identity = git("rev-parse", f"{candidate}:asl").strip() if candidate != "working-tree" else "working-tree"
    return _census_texts(_ref_texts(baseline, paths), _ref_texts(candidate, paths),
                         _resolved_ref(baseline), candidate, candidate_identity,
                         candidate_ref=candidate)


def _fixture() -> dict[str, str]:
    return {
        "asl/tile/TADD.asl": '// PTO-INSTRUCTION: {"mnemonic":"TADD","surface":"tile","block":["BSTART.VEC TADD"],"catalog_records":[{"legality_handler":"Legal","semantic_handler":"Execute","operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source-left"},{"field":"source1","role":"source-right"}]}]}\n',
        "asl/tile/TMATMUL_BIAS.asl": '// PTO-INSTRUCTION: {"mnemonic":"TMATMUL_BIAS","surface":"tile","block":["BSTART.TMATMUL.BIAS AType"],"contract":{"legality":["Local A uses persistent CUBE_M16 or CUBE_M32, Local B uses persistent CUBE_N8, and D matches A layout.","Bias uses the resolved M layout ML (CUBE_M16 or CUBE_M32), matching D and Local A when present."]},"catalog_records":[{"legality_handler":"BiasLegal","semantic_handler":"Execute","operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"left"},{"field":"source1","role":"right"},{"field":"source2","role":"bias"}]}]}\n',
        "asl/block/execution/BSTART.VEC.asl": '// PTO-INSTRUCTION: {"mnemonic":"BSTART.VEC","surface":"block","catalog_records":[{"semantic_handler":"ExecuteBundleStart"}]}\nreadonly func BSTARTVECAcceptsTileOperation() => boolean\nbegin\n    return TRUE;\nend;\n',
        "asl/block/execution/BSTART.TMATMUL.BIAS.asl": '// PTO-INSTRUCTION: {"mnemonic":"BSTART.TMATMUL.BIAS","surface":"block","catalog_records":[{"semantic_handler":"ExecuteBundleStart"}]}\n// authoritative bundle layout contract: Local A and D use CUBE_M16 or CUBE_M32; Local B uses CUBE_N8.\nreadonly func BSTARTTMATMULBIASCubeFunction() => integer\nbegin\n    return 1;\nend;\n',
        "asl/block/model/commit/validation.asl": 'func CompleteBundleAtWithAcceptedApplicabilityRules() => boolean\nbegin\n    return TRUE;\nend;\n',
        "asl/block/model/dispatch/tile-execution.asl": 'func ExecuteBundleTileOperationWithAcceptedApplicabilityRules() => boolean\nbegin\n    return TRUE;\nend;\n',
        "asl/block/model/dispatch/destination-shape.asl": 'func ResolveBundleTileDestinationsForOperation() => boolean\nbegin\n    return TRUE;\nend;\n',
        "asl/block/model/dispatch/destination-auxiliary.asl": 'func ConfigureBundleTileDestination() => boolean\nbegin\n    return TRUE;\nend;\n',
        "asl/tile/model/legality/common.asl": 'pure func TileElementwiseLayoutSupported(layout: TileLayout) => boolean\nbegin\n    return layout == TileLayout_RowMajor || layout == TileLayout_CUBE_M16 || layout == TileLayout_CUBE_M32;\nend;\nreadonly func TileElementwiseDescriptorLegal(index: TileIndex) => boolean\nbegin\n    return TileElementwiseLayoutSupported(_Tiles[[index]].layout);\nend;\nreadonly func Legal(destination: TileIndex, source_left: TileIndex, source_right: TileIndex) => boolean\nbegin\n    return TileElementwiseDescriptorLegal(destination) && TileElementwiseShapeMatch(destination, source_left) && TileElementwiseShapeMatch(source_left, source_right);\nend;\nreadonly func Execute() => boolean\nbegin\n    return TRUE;\nend;\n',
        "asl/tile/model/legality/matrix.asl": 'readonly func TileMatrixBiasShapeLegal(left: TileIndex, right: TileIndex, bias: TileIndex) => boolean\nbegin\n    return _Tiles[[bias]].layout == _Tiles[[left]].layout && (_Tiles[[bias]].layout == TileLayout_CUBE_M16 || _Tiles[[bias]].layout == TileLayout_CUBE_M32);\nend;\nreadonly func BiasLegal(destination: TileIndex, left: TileIndex, right: TileIndex, bias: TileIndex) => boolean\nbegin\n    return TileElementwiseShapeMatch(destination, left) && TileMatrixBiasShapeLegal(left, right, bias);\nend;\n',
        "asl/tile/model/legality/shape.asl": 'readonly func TileElementwiseShapeMatch(left: TileIndex, right: TileIndex) => boolean\nbegin\n    return _Tiles[[left]].layout == _Tiles[[right]].layout;\nend;\n',
    }


def _remove_relation_from_readonly_function(
    text: str, function_name: str, relation: str
) -> str:
    marker = f"readonly func {function_name}("
    start = text.find(marker)
    if start < 0:
        raise AssertionError(f"{function_name} canary function is missing")
    end = text.find("\nreadonly func ", start + len(marker))
    if end < 0:
        end = len(text)
    body = text[start:end]
    if relation not in body:
        raise AssertionError(f"{function_name} canary source line is missing")
    return text[:start] + body.replace(relation, "", 1) + text[end:]


def _narrow_indexed_tlsu_layout_helper(text: str) -> str:
    accepted = (
        "    return layout == TileLayout_RowMajor ||\n"
        "           layout == TileLayout_CUBE_M16 ||\n"
        "           layout == TileLayout_CUBE_M32;\n"
    )
    narrowed = "    return layout == TileLayout_RowMajor;\n"
    if accepted not in text:
        raise AssertionError("IndexedTLSULayoutSupported canary body is missing")
    return text.replace(accepted, narrowed, 1)


def _real_relation_mutation_canaries() -> None:
    """Exercise relation extraction against the real authoritative ASL map."""
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    baseline = _ref_texts(BASELINE_OBJECT, paths)
    candidate = _ref_texts("working-tree", paths)

    memory_path = "asl/tile/model/legality/memory-schema.asl"
    original = candidate.get(memory_path, "")
    removed = "           _Tiles[[destination]].layout == _Tiles[[indices]].layout &&\n"
    mutated = dict(candidate)
    mutated[memory_path] = _remove_relation_from_readonly_function(
        original, "TileOperandsLegal_MGATHER_MASK", removed
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT, "real-mutated-mgather-mask",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "indexed TLSU same-layout relation closure missing for "
        "MGATHER_MASK/direct" in error
        for error in result["errors"]
    ):
        raise AssertionError("real MGATHER_MASK equality mutation did not fail closed")

    indexed_path = "asl/tile/model/legality/indexed-layout.asl"
    mutated = dict(candidate)
    mutated[indexed_path] = _narrow_indexed_tlsu_layout_helper(
        candidate.get(indexed_path, "")
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT, "real-mutated-indexed-layout",
        enforce_closure=True,
    )
    if result["pass"] or not any(
        "indexed TLSU layout closure missing" in error
        for error in result["errors"]
    ):
        raise AssertionError(
            "real IndexedTLSULayoutSupported narrowing did not fail closed"
        )

    rearrangement_path = "asl/tile/model/legality/layout-rearrangement.asl"
    original = candidate.get(rearrangement_path, "")
    removed = "       destination_tile.layout != left.layout ||\n"
    if removed not in original:
        raise AssertionError("TPERMUTE equality canary source line is missing")
    mutated = dict(candidate)
    mutated[rearrangement_path] = original.replace(removed, "", 1)
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT, "real-mutated-tpermute",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "TPERMUTE" in error and "unclassified relation delta" in error
        for error in result["errors"]
    ):
        raise AssertionError("real TPERMUTE equality mutation did not fail closed")

    mutated = dict(candidate)
    widened = "           layout == TileLayout_CUBE_M32;"
    widened_to = ("           layout == TileLayout_CUBE_M32 ||\n"
                  "           layout == TileLayout_RowMajor;")
    if widened not in candidate.get(rearrangement_path, ""):
        raise AssertionError("TPACK/TUNPACK layout-domain canary source is missing")
    mutated[rearrangement_path] = candidate[rearrangement_path].replace(widened, widened_to, 1)
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT, "real-mutated-r4-cell-rearrangement-layout",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #338 r4 candidate layout domain mismatch: TileCellRearrangementLayoutLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("r4 pack/unpack layout widening did not fail closed")

    pack_path = "asl/tile/layout-and-rearrangement/layout/TPACK.asl"
    pack_layout_phrase = "TPACK accepts Local Numeric CUBE_M16 or CUBE_M32 source backing"
    pack_layout_widened = (
        "TPACK accepts Local Numeric CUBE_M16, CUBE_M32, or RowMajor source backing"
    )
    if pack_layout_phrase not in candidate.get(pack_path, ""):
        raise AssertionError("TPACK contract layout canary source is missing")
    mutated = dict(candidate)
    mutated[pack_path] = candidate[pack_path].replace(pack_layout_phrase, pack_layout_widened, 1)
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT, "real-mutated-r4-pack-contract-layout",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #338 r4 layout closure mismatch: TPACK/direct" in error
        for error in result["errors"]
    ):
        raise AssertionError("r4 pack contract layout widening did not fail closed")

    expansion_path = "asl/tile/model/legality/reduction-and-expansion.asl"
    mutated = dict(candidate)
    expansion_domain = (
        "           layout == TileLayout_CUBE_M32;"
    )
    expansion_widened = (
        "           layout == TileLayout_CUBE_M32 ||\n"
        "           layout == TileLayout_NZ;"
    )
    if expansion_domain not in candidate.get(expansion_path, ""):
        raise AssertionError("expansion layout-domain canary source is missing")
    mutated[expansion_path] = candidate[expansion_path].replace(expansion_domain, expansion_widened, 1)
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT, "real-mutated-r4-expansion-layout",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #338 r4 candidate layout domain mismatch: TileReductionAndExpansionLayoutSupported" in error
        for error in result["errors"]
    ):
        raise AssertionError("r4 expansion layout widening did not fail closed")

    mutated = dict(candidate)
    source_relations = (
        "       broadcast_tile.storage_kind != TileStorage_Numeric ||\n"
        "       broadcast_tile.layout != destination_tile.layout ||\n"
        "       source_tile.layout != destination_tile.layout then"
    )
    relations_removed = (
        "       broadcast_tile.storage_kind != TileStorage_Numeric then"
    )
    if source_relations not in candidate.get(expansion_path, ""):
        raise AssertionError("expansion same-layout relation canary source is missing")
    mutated[expansion_path] = candidate[expansion_path].replace(source_relations, relations_removed, 1)
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT, "real-mutated-r4-expansion-relation",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #338 r4 same-layout relation closure mismatch" in error
        for error in result["errors"]
    ):
        raise AssertionError("r4 expansion relation removal did not fail closed")

    mutated = dict(candidate)
    helper_layout_line = "            TileElementBits(data_type) == 64);"
    helper_layout_mutation = (
        "            TileElementBits(data_type) == 64) &&\n"
        "           TileLayout_RowMajor == TileLayout_RowMajor;"
    )
    if helper_layout_line not in candidate.get(rearrangement_path, ""):
        raise AssertionError("r4 new-helper layout canary source is missing")
    mutated[rearrangement_path] = candidate[rearrangement_path].replace(
        helper_layout_line, helper_layout_mutation, 1
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT, "real-mutated-r4-helper-layout",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #338 r4 helper owner/layout/caller closure mismatch: "
        "TileCellRearrangementDataTypeLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("r4 new-helper layout mutation did not fail closed")

    mutated = dict(candidate)
    mutated[rearrangement_path] += (
        "\npure func UnauthorizedIssue338HelperCaller(data_type: TileDataType) => boolean\n"
        "begin\n"
        "    return TileCellRearrangementDataTypeLegal(data_type);\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT, "real-mutated-r4-helper-caller",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #338 r4 helper owner/layout/caller closure mismatch: "
        "TileCellRearrangementDataTypeLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("r4 new-helper extra-caller mutation did not fail closed")


def _execution_mask_support_mutation_canaries() -> None:
    """Keep shared-helper exceptions finite and layout-closed."""
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    baseline = _ref_texts(BASELINE_OBJECT, paths)
    candidate = _ref_texts("working-tree", paths)
    result = _census_texts(
        baseline, candidate, BASELINE_OBJECT,
        "real-execution-mask-support-candidate", enforce_closure=True,
    )
    classified = {
        row["name"] for row in result["common_helper_deltas"]
        if row.get("classification") == EXECUTION_MASK_HELPER_CLASSIFICATION
    }
    # Issue #356 retires the shared untyped source predicate; its frozen
    # ExecutionMask body change is therefore accounted for by the exact
    # reduction-helper retirement closure below.
    expected_classified = (
        set(EXECUTION_MASK_HELPER_DEFINITION_DELTAS) |
        (set(EXECUTION_MASK_HELPER_BODY_CHANGES) -
         set(ISSUE356_REDUCTION_HELPER_DEFINITION_DELTAS))
    )
    row_expansion_classified = {
        row["name"]: row.get("classification")
        for row in result["common_helper_deltas"]
        if row["name"] in ROW_EXPANSION_BROADCAST_HELPER_DEFINITION_DELTAS
    }
    expected_row_expansion_classified = {
        name: spec.get(
            "classification_issue371", ROW_EXPANSION_BROADCAST_HELPER_CLASSIFICATION
        ) if "TileCubeM32B64DataType" in result["reachability"]["after"]["helpers"]
        else ROW_EXPANSION_BROADCAST_HELPER_CLASSIFICATION
        for name, spec in ROW_EXPANSION_BROADCAST_HELPER_DEFINITION_DELTAS.items()
    }
    if (not result["pass"] or classified != expected_classified or
            row_expansion_classified != expected_row_expansion_classified):
        raise AssertionError(
            "common-helper owner/layout classification is incomplete: "
            + "; ".join(result["errors"][:12])
        )

    selector_path = "asl/tile/model/legality/reduction-and-expansion.asl"
    selector_domain_line = "       tile.layout != TileLayout_CUBE_M32 then"
    selector_domain_widened = (
        "       tile.layout != TileLayout_CUBE_M32 &&\n"
        "       tile.layout != TileLayout_CUBE_N8 then"
    )
    mutated = dict(candidate)
    if selector_domain_line not in candidate.get(selector_path, ""):
        raise AssertionError("row-expansion selector layout canary source is missing")
    mutated[selector_path] = candidate[selector_path].replace(
        selector_domain_line, selector_domain_widened, 1)
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-row-expansion-selector-layout", enforce_closure=False,
    )
    if result["pass"] or not any(
        "unauthorized Issue #207 row-expansion broadcast helper definition delta: "
        "TileExpansionBroadcastSelectorLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("row-expansion selector layout widening did not fail closed")

    state_path = "asl/tile/model/execution/execution-mask-state.asl"
    active_line = (
        "    return BundleExecutionMaskCoordinateBit(layout, row, column) !=\n"
        "           _BundleExecutionMask.invert;"
    )
    unauthorized_call = (
        "    return BundleExecutionMaskCoordinateBit(layout, row, column) !=\n"
        "           _BundleExecutionMask.invert &&\n"
        "           TileUnauthorizedExecutionMaskCensusHelper();"
    )
    mutated = dict(candidate)
    if active_line not in candidate.get(state_path, ""):
        raise AssertionError("ExecutionMask unknown-helper canary source is missing")
    mutated[state_path] = candidate[state_path].replace(active_line, unauthorized_call, 1) + (
        "\npure func TileUnauthorizedExecutionMaskCensusHelper() => boolean\n"
        "begin\n    return TRUE;\nend;\n"
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-execution-mask-unknown-helper", enforce_closure=False,
    )
    if result["pass"] or not any(
        "common-helper definition set changed: TileUnauthorizedExecutionMaskCensusHelper" in error
        for error in result["errors"]
    ):
        raise AssertionError("unrelated ExecutionMask helper addition did not fail closed")

    attributes_path = "asl/block/model/dispatch/command-data-attributes.asl"
    layout_line = "                 _Tiles[[left]].layout == TileLayout_CUBE_M32) &&"
    layout_widened = (
        "                 _Tiles[[left]].layout == TileLayout_CUBE_M32 ||\n"
        "                 _Tiles[[left]].layout == TileLayout_RowMajor) &&"
    )
    mutated = dict(candidate)
    if layout_line not in candidate.get(attributes_path, ""):
        raise AssertionError("ExecutionMask layout-domain canary source is missing")
    mutated[attributes_path] = candidate[attributes_path].replace(layout_line, layout_widened, 1)
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-execution-mask-layout-domain", enforce_closure=False,
    )
    if result["pass"] or not any(
        "unauthorized ExecutionMask support helper definition delta: "
        "BundleExecutionMaskDataAttributesLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("ExecutionMask Local-layout expansion did not fail closed")

    schema_path = "asl/block/model/dispatch/execution-mask-schema.asl"
    carrier_layout_line = (
        "       coordinate_layout != TileLayout_CUBE_M32 then return FALSE; end;"
    )
    carrier_layout_widened = (
        "       coordinate_layout != TileLayout_CUBE_M32 &&\n"
        "       coordinate_layout != TileLayout_RowMajor then return FALSE; end;"
    )
    mutated = dict(candidate)
    if carrier_layout_line not in candidate.get(schema_path, ""):
        raise AssertionError("ExecutionMask GPR-carrier layout canary source is missing")
    mutated[schema_path] = candidate[schema_path].replace(
        carrier_layout_line, carrier_layout_widened, 1
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-execution-mask-gpr-carrier-layout", enforce_closure=False,
    )
    if result["pass"] or not any(
        "unauthorized ExecutionMask support helper definition delta: "
        "BundleExecutionMaskGPRCarrierShapeLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("ExecutionMask GPR-carrier layout expansion did not fail closed")

    predicate_path = "asl/tile/model/legality/predicate-carriers.asl"
    predicate_layout_line = (
        "           (layout == TileLayout_CUBE_M16 ||\n"
        "            layout == TileLayout_CUBE_M32) &&"
    )
    predicate_layout_widened = (
        "           (layout == TileLayout_CUBE_M16 ||\n"
        "            layout == TileLayout_CUBE_M32 ||\n"
        "            layout == TileLayout_RowMajor) &&"
    )
    mutated = dict(candidate)
    if predicate_layout_line not in candidate.get(predicate_path, ""):
        raise AssertionError("ExecutionMask PredicateCell layout canary source is missing")
    mutated[predicate_path] = candidate[predicate_path].replace(
        predicate_layout_line, predicate_layout_widened, 1
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-execution-mask-predicate-carrier-layout", enforce_closure=False,
    )
    if result["pass"] or not any(
        "unauthorized ExecutionMask support helper definition delta: "
        "TileExecutionMaskPredicateCellShapeLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("ExecutionMask PredicateCell layout expansion did not fail closed")


def _issue349_predicatecell_helper_mutation_canaries() -> None:
    """Keep Issue #349 PredicateCell helper owners, layouts, and callers exact."""
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    baseline = _ref_texts(BASELINE_OBJECT, paths)
    candidate = _ref_texts("working-tree", paths)
    result = _census_texts(
        baseline, candidate, BASELINE_OBJECT,
        "real-issue349-predicatecell-helper-candidate", enforce_closure=True,
    )
    classified = {
        row["name"] for row in result["common_helper_deltas"]
        if row.get("classification") == ISSUE349_PREDICATECELL_CLASSIFICATION
    }
    expected = set(ISSUE349_PREDICATECELL_HELPER_DEFINITION_DELTAS)
    if not result["pass"] or classified != expected:
        raise AssertionError(
            "Issue #349 PredicateCell helper owner/layout/caller inventory is incomplete: "
            + "; ".join(result["errors"][:12])
        )

    logical_path = "asl/tile/model/legality/operand-schema.asl"
    mutated = dict(candidate)
    mutated[logical_path] += (
        "\nreadonly func Issue349UnlistedPredicateLogicalCaller("
        "op: TileBinaryOperation, output: TileInfo, source_left: TileIndex, "
        "source_right: TileIndex, operation_type: TileDataType) => boolean\n"
        "begin\n"
        "    return TilePredicateLogicalOperandsLegal(op, output, source_left, "
        "source_right, operation_type);\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue349-predicatecell-extra-caller", enforce_closure=False,
    )
    if not any(
        "Issue #349 PredicateCell helper owner/layout/caller closure mismatch: "
        "TilePredicateLogicalOperandsLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("unlisted Issue #349 PredicateCell helper caller did not fail closed")

    mutated = dict(candidate)
    original = "    if (!left_predicate && !right_predicate) ||\n"
    widened = (
        "    if _Tiles[[source_left]].layout == TileLayout_CUBE_N8 then "
        "return FALSE; end;\n" + original
    )
    if original not in candidate[logical_path]:
        raise AssertionError("Issue #349 PredicateCell layout canary source is missing")
    mutated[logical_path] = candidate[logical_path].replace(original, widened, 1)
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue349-predicatecell-layout", enforce_closure=False,
    )
    if not any(
        "Issue #349 PredicateCell helper owner/layout/caller closure mismatch: "
        "TilePredicateLogicalOperandsLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #349 PredicateCell layout mutation did not fail closed")


def _issue374_shared_matrix_mutation_canaries() -> None:
    """Keep Issue #374's packed ColumnMajor read view private and exact."""
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    baseline = _ref_texts(BASELINE_OBJECT, paths)
    candidate = _ref_texts("working-tree", paths)
    result = _census_texts(
        baseline, candidate, BASELINE_OBJECT,
        "real-issue374-shared-matrix-candidate", enforce_closure=True,
    )
    classified = {
        row["name"] for row in result["common_helper_deltas"]
        if row.get("classification") == ISSUE374_SHARED_MATRIX_CLASSIFICATION
    }
    expected = set(ISSUE374_SHARED_MATRIX_HELPER_DEFINITION_DELTAS)
    matrix_mnemonics = {
        "TMATMUL", "TMATMUL_ACC", "TMATMUL_BIAS", "TMATMUL_MX",
        "TMATMUL_MX_ACC", "TMATMUL_MX_BIAS", "TGEMV", "TGEMV_ACC",
        "TGEMV_BIAS", "TGEMV_MX", "TGEMV_MX_ACC", "TGEMV_MX_BIAS",
    }
    has_portable_column_major = any(
        row["mnemonic"] in matrix_mnemonics and
        any("ColumnMajor" in layouts for layouts in row["L1"].values())
        for row in result["operation_signatures"]
    )
    if not result["pass"] or classified != expected or has_portable_column_major:
        raise AssertionError(
            "Issue #374 Shared Matrix owner/layout closure is incomplete: "
            + "; ".join(result["errors"][:12])
        )

    shared_path = "asl/block/model/dispatch/shared-cube-matrix.asl"
    scale_path = "asl/block/model/dispatch/matrix-scale.asl"
    cube_path = "asl/block/model/dispatch/cube-tmatmul.asl"

    packed_guard = (
        "(allow_column_major_packed &&\n"
        "          tile.layout == TileLayout_ColumnMajor &&\n"
        "          TileDataTypeIsFourBit(data_type))"
    )
    widened = dict(candidate)
    if packed_guard not in candidate.get(shared_path, ""):
        raise AssertionError("Issue #374 packed private-view guard canary source is missing")
    widened[shared_path] = candidate[shared_path].replace(
        packed_guard,
        "(tile.layout == TileLayout_ColumnMajor)",
        1,
    )
    result = _census_texts(
        baseline, widened, BASELINE_OBJECT,
        "real-mutated-issue374-private-column-major-guard", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #374 private ColumnMajor view is not guarded" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #374 private ColumnMajor type/role widening did not fail closed")

    wrong_owner = dict(candidate)
    private_defs = _function_defs(candidate[shared_path], shared_path)
    private_body = next(
        (row["body"] for row in private_defs
         if row["name"] == "BundleMatrixPrivateSharedViewLegal"),
        "",
    )
    if not private_body:
        raise AssertionError("Issue #374 private-view owner canary source is missing")
    wrong_owner[scale_path] = wrong_owner[scale_path] + "\n\n" + private_body + "\n"
    result = _census_texts(
        baseline, wrong_owner, BASELINE_OBJECT,
        "real-mutated-issue374-private-view-duplicate-owner", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #374 Shared Matrix helper owner/layout/caller closure mismatch: "
        "BundleMatrixPrivateSharedViewLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #374 private-view relocation/duplication did not fail closed")

    extra_caller = dict(candidate)
    anchor = "    let shape_legal = if shared_count == 0 then"
    probe = (
        "    let issue374_private_view_probe = BundleMatrixPrivateSharedViewLegal("
        "left, m, k, left_type, TRUE);\n"
    )
    if anchor not in candidate.get(cube_path, ""):
        raise AssertionError("Issue #374 private-view caller canary source is missing")
    extra_caller[cube_path] = candidate[cube_path].replace(anchor, probe + anchor, 1)
    result = _census_texts(
        baseline, extra_caller, BASELINE_OBJECT,
        "real-mutated-issue374-private-view-extra-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #374 private ColumnMajor permission escaped" in error or
        "Issue #374 Shared Matrix helper owner/layout/caller closure mismatch: "
        "BundleMatrixPrivateSharedViewLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #374 private-view caller expansion did not fail closed")

    shared_source_widened = dict(candidate)
    row_major = "shared.tile.layout == TileLayout_RowMajor"
    if row_major not in candidate.get(shared_path, ""):
        raise AssertionError("Issue #374 source-layout canary source is missing")
    shared_source_widened[shared_path] = candidate[shared_path].replace(
        row_major,
        "(shared.tile.layout == TileLayout_RowMajor || "
        "shared.tile.layout == TileLayout_ColumnMajor)",
        1,
    )
    result = _census_texts(
        baseline, shared_source_widened, BASELINE_OBJECT,
        "real-mutated-issue374-original-shared-layout", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #374 original Shared descriptors must remain RowMajor" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #374 source-layout widening did not fail closed")


def _issue395_shared_tmov_mutation_canaries() -> None:
    """Keep Issue #395 conversion selectors and helper callers finite."""
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    baseline = _ref_texts(BASELINE_OBJECT, paths)
    candidate = _ref_texts("working-tree", paths)
    result = _census_texts(
        baseline, candidate, BASELINE_OBJECT,
        "real-issue395-shared-tmov-candidate", enforce_closure=True,
    )
    classified = {
        row["name"] for row in result["common_helper_deltas"]
        if row.get("classification") == ISSUE395_SHARED_TMOV_CLASSIFICATION
    }
    expected = set(ISSUE395_SHARED_TMOV_HELPER_DEFINITION_DELTAS)
    if not result["pass"] or classified != expected:
        raise AssertionError(
            "Issue #395 Shared TMOV owner/layout/caller closure is incomplete: "
            + "; ".join(result["errors"][:12])
        )

    selector_path = "asl/block/model/state/control-state.asl"
    wrong_selector = dict(candidate)
    exact_code = "data_layout == Zeros{5} + 25;"
    if exact_code not in candidate.get(selector_path, ""):
        raise AssertionError("Issue #395 DATR code-25 selector canary source is missing")
    wrong_selector[selector_path] = candidate[selector_path].replace(
        exact_code, "data_layout == Zeros{5} + 26;", 1,
    )
    result = _census_texts(
        baseline, wrong_selector, BASELINE_OBJECT,
        "real-mutated-issue395-shared-tmov-datr-selector", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #395 DATR conversion selector must be exactly codes 24 and 25" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #395 DATR selector widening did not fail closed")

    selector_path = "asl/block/model/dispatch/shared-tlsu.asl"
    extra_caller = dict(candidate)
    extra_caller[selector_path] += (
        "\nreadonly func UnauthorizedIssue395TMOVSelectorCaller() => boolean\n"
        "begin\n"
        "    return BundleSharedTMOVCubeToNDSelected();\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, extra_caller, BASELINE_OBJECT,
        "real-mutated-issue395-shared-tmov-extra-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #395 Shared TMOV helper owner/layout/caller closure mismatch: "
        "BundleSharedTMOVCubeToNDSelected" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #395 TMOV selector extra caller did not fail closed")

    carrier_extra_caller = dict(candidate)
    carrier_extra_caller[selector_path] += (
        "\nreadonly func UnauthorizedIssue395CarrierCaller() => boolean\n"
        "begin\n"
        "    return BundleSharedTMOVNormalCarrierCompatible(TileDataType_U16);\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, carrier_extra_caller, BASELINE_OBJECT,
        "real-mutated-issue395-shared-tmov-carrier-extra-caller",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #395 Shared TMOV helper owner/layout/caller closure mismatch: "
        "BundleSharedTMOVNormalCarrierCompatible" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #395 carrier helper extra caller did not fail closed")


def _issue422_shared_nd_to_cube_mutation_canaries() -> None:
    """Keep the reverse TMOV helper graph and selector codes finite."""
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    baseline = _ref_texts(BASELINE_OBJECT, paths)
    candidate = _ref_texts("working-tree", paths)
    result = _census_texts(
        baseline, candidate, BASELINE_OBJECT,
        "real-issue422-shared-nd-to-cube-candidate", enforce_closure=True,
    )
    classified = {
        row["name"] for row in result["common_helper_deltas"]
        if row.get("classification") == ISSUE422_SHARED_ND_TO_CUBE_CLASSIFICATION
    }
    expected = set(ISSUE422_SHARED_ND_TO_CUBE_HELPER_DEFINITION_DELTAS)
    if not result["pass"] or classified != expected:
        raise AssertionError(
            "Issue #422 reverse Shared ND-to-CUBE owner/layout/caller closure is incomplete: "
            + "; ".join(result["errors"][:16])
        )

    selector_path = "asl/block/model/state/control-state.asl"
    selector = (
        "return data_layout == Zeros{5} + 21 ||\n"
        "           data_layout == Zeros{5} + 22;"
    )
    if selector not in candidate.get(selector_path, ""):
        raise AssertionError("Issue #422 reverse selector canary source is missing")
    wrong_selector = dict(candidate)
    wrong_selector[selector_path] = wrong_selector[selector_path].replace(
        selector, selector.replace("+ 22", "+ 26"), 1,
    )
    result = _census_texts(
        baseline, wrong_selector, BASELINE_OBJECT,
        "real-mutated-issue422-shared-nd-to-cube-selector", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #422 Shared ND-to-CUBE DATR selector must be exactly codes 21 and 22"
        in error for error in result["errors"]
    ):
        raise AssertionError("Issue #422 reverse DATR selector widening did not fail closed")

    mask_guard_path = "asl/block/model/dispatch/execution-mask-schema.asl"
    broad_mask_guard = (
        "BundleTMOVSelected() && _BundleDataAttributesPresent &&\n"
        "       TileDataLayoutIsCubeConversion(\n"
        "           _BundleDataAttributes.data_layout) &&"
    )
    narrow_mask_guard = (
        "BundleTMOVSelected() && _BundleDataAttributesPresent &&\n"
        "       (TileDataLayoutIsCubeToSharedND(\n"
        "            _BundleDataAttributes.data_layout) ||\n"
        "        TileDataLayoutIsSharedNDToCube(\n"
        "            _BundleDataAttributes.data_layout)) &&"
    )
    if broad_mask_guard not in candidate.get(mask_guard_path, ""):
        raise AssertionError("Issue #422 broad conversion mask guard canary source is missing")
    narrowed_guard = dict(candidate)
    narrowed_guard[mask_guard_path] = narrowed_guard[mask_guard_path].replace(
        broad_mask_guard, narrow_mask_guard, 1,
    )
    result = _census_texts(
        baseline, narrowed_guard, BASELINE_OBJECT,
        "real-mutated-issue422-narrowed-conversion-mask-guard",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #422 MarkSelectedBundleExecutionMaskCarrier must reject masks across every TMOV conversion selector"
        in error for error in result["errors"]
    ):
        raise AssertionError(
            "Issue #422 conversion-mask guard narrowing did not fail closed"
        )

    conversion_path = "asl/block/model/state/control-state.asl"
    conversion_domain = "return 21 <= code && code <= 26;"
    if conversion_domain not in candidate.get(conversion_path, ""):
        raise AssertionError("Issue #422 conversion-mask domain canary source is missing")
    narrowed_domain = dict(candidate)
    narrowed_domain[conversion_path] = narrowed_domain[conversion_path].replace(
        conversion_domain, "return 21 <= code && code <= 22;", 1,
    )
    result = _census_texts(
        baseline, narrowed_domain, BASELINE_OBJECT,
        "real-mutated-issue422-narrowed-conversion-mask-domain",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #422 conversion-mask safety domain must remain exactly codes 21 through 26"
        in error for error in result["errors"]
    ):
        raise AssertionError("Issue #422 conversion-mask safety domain narrowing did not fail closed")

    helper_path = "asl/block/model/dispatch/shared-tmov-nd-to-cube.asl"
    extra_caller = dict(candidate)
    extra_caller[helper_path] += (
        "\nreadonly func UnauthorizedIssue422TypePairCaller() => boolean\n"
        "begin\n"
        "    return BundleSharedTMOVSharedNDToCubeTypePairLegal(\n"
        "        TileLayout_CUBE_M32, TileDataType_U8, TileDataType_U8);\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, extra_caller, BASELINE_OBJECT,
        "real-mutated-issue422-shared-nd-to-cube-extra-caller",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #422 reverse Shared ND-to-CUBE TMOV helper owner/layout/caller closure mismatch: "
        "BundleSharedTMOVSharedNDToCubeTypePairLegal" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #422 type-pair helper extra caller did not fail closed")


def _issue395_writer_parent_mutation_canaries() -> None:
    """Reject installing any transient writer value into architectural _Tiles."""
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    candidate = _ref_texts("working-tree", paths)
    owner = "asl/block/model/operands/local-generation-cube-writer-effects.asl"

    def whole_tile_assignments(text: str) -> list[tuple[str, str]]:
        return re.findall(
            r"(?m)^\s*_Tiles\[\[([^\]]+)\]\]\s*=\s*([^;]+);",
            text,
        )

    assignments = whole_tile_assignments(candidate.get(owner, ""))
    if assignments != [("effect.destination", "merged")]:
        raise AssertionError(
            "Issue #395 writer-effect owner must keep the architectural parent "
            "intact and install only the completed merged parent"
        )

    marker = "effects.entries[[effects.count]].writer = writer_view;"
    source = candidate.get(owner, "")
    if marker not in source:
        raise AssertionError("Issue #395 writer-view construction marker is missing")
    mutated = dict(candidate)
    mutated[owner] = source.replace(
        marker,
        marker + "\n                _Tiles[[destination]] = writer_view;",
        1,
    )
    if whole_tile_assignments(mutated[owner]) == assignments:
        raise AssertionError(
            "Issue #395 architectural fragment-assignment mutation was not detected"
        )


def _issue371_b64_mutation_canaries() -> None:
    """Prove the M32-only double-CELL classification fails closed."""
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    baseline = _ref_texts(BASELINE_OBJECT, paths)
    candidate = _ref_texts("working-tree", paths)
    double_path = "asl/tile/model/shape/cube-double-cell.asl"
    cube_path = "asl/tile/model/shape/cube-cell.asl"

    m16 = dict(candidate)
    m16_owner = candidate[double_path]
    m32_clause = "return (layout == TileLayout_CUBE_M32 &&"
    if m32_clause not in m16_owner:
        raise AssertionError("Issue #371 M16 widening canary source is missing")
    m16[double_path] = m16_owner.replace(
        m32_clause, "return (layout == TileLayout_CUBE_M16 &&", 1
    )
    result = _census_texts(
        baseline, m16, BASELINE_OBJECT, "real-mutated-issue371-m16-b64",
        enforce_closure=False,
    )
    if result["pass"] or not any(
        "M16 b64 rejection" in error for error in result["errors"]
    ):
        raise AssertionError("Issue #371 M16 b64 widening did not fail closed")

    logical_count = dict(candidate)
    logical_group = (
        "    let groups = TileCubeLogicalGroupsForPhysicalCells(\n"
        "        layout, data_type, cells);"
    )
    if logical_group not in candidate[cube_path]:
        raise AssertionError("Issue #371 logical-count canary source is missing")
    logical_count[cube_path] = candidate[cube_path].replace(
        logical_group, "    let groups = cells;", 1
    )
    result = _census_texts(
        baseline, logical_count, BASELINE_OBJECT,
        "real-mutated-issue371-double-logical-count", enforce_closure=False,
    )
    if result["pass"] or not any(
        "logical element count" in error for error in result["errors"]
    ):
        raise AssertionError("Issue #371 physical-plane logical count did not fail closed")

    half_plane = dict(candidate)
    plane_mapping = "column * 2 + (if high_plane then 1 else 0)"
    if plane_mapping not in m16_owner:
        raise AssertionError("Issue #371 half-plane canary source is missing")
    half_plane[double_path] = m16_owner.replace(
        plane_mapping, "column + (if high_plane then 1 else 0)", 1
    )
    result = _census_texts(
        baseline, half_plane, BASELINE_OBJECT,
        "real-mutated-issue371-half-plane", enforce_closure=False,
    )
    if result["pass"] or not any(
        "low/high plane CELL mapping" in error for error in result["errors"]
    ):
        raise AssertionError("Issue #371 half-plane mapping did not fail closed")

    dtype_path = "asl/tile/model/legality/dtype-layout.asl"
    a7_widened = dict(candidate)
    a7_domain = "             TileDataType_BF16 => return TRUE;"
    if a7_domain not in candidate[dtype_path]:
        raise AssertionError("Issue #371 TileA7 domain canary source is missing")
    a7_widened[dtype_path] = candidate[dtype_path].replace(
        a7_domain,
        "             TileDataType_BF16, TileDataType_S8 => return TRUE;",
        1,
    )
    result = _census_texts(
        baseline, a7_widened, BASELINE_OBJECT,
        "real-mutated-issue371-a7-domain", enforce_closure=False,
    )
    if result["pass"] or not any(
        "TileA7 mnemonic owner domain is not exact" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #371 TileA7 domain widening did not fail closed")

    f3_widened = dict(candidate)
    f3_domain = "           data_type == TileDataType_BF16;"
    if f3_domain not in candidate[dtype_path]:
        raise AssertionError("Issue #371 TileF3 domain canary source is missing")
    f3_widened[dtype_path] = candidate[dtype_path].replace(
        f3_domain,
        "           data_type == TileDataType_BF16 ||\n"
        "           data_type == TileDataType_S64;",
        1,
    )
    result = _census_texts(
        baseline, f3_widened, BASELINE_OBJECT,
        "real-mutated-issue371-f3-domain", enforce_closure=False,
    )
    if result["pass"] or not any(
        "TileF3 unary SFU mnemonic owner domain is not exact" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #371 TileF3 domain widening did not fail closed")

    broadcast_path = "asl/tile/model/legality/reduction-and-expansion.asl"
    broadcast_widened = dict(candidate)
    broadcast_m32 = "           (layout == TileLayout_CUBE_M32 && element_bytes == 8);"
    if broadcast_m32 not in candidate[broadcast_path]:
        raise AssertionError("Issue #371 broadcast-slot canary source is missing")
    broadcast_widened[broadcast_path] = candidate[broadcast_path].replace(
        broadcast_m32,
        "           (layout == TileLayout_CUBE_M16 && element_bytes == 8);",
        1,
    )
    result = _census_texts(
        baseline, broadcast_widened, BASELINE_OBJECT,
        "real-mutated-issue371-broadcast-slot", enforce_closure=False,
    )
    if result["pass"] or not any(
        "broadcast slot is not restricted to M32 b64" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #371 M16 b64 broadcast widening did not fail closed")

    unknown = dict(candidate)
    dtype_return = "    return data_type == TileDataType_FP64 ||"
    if dtype_return not in m16_owner:
        raise AssertionError("Issue #371 unknown-helper canary source is missing")
    unknown[double_path] = m16_owner.replace(
        dtype_return,
        "    assert TileIssue371UnauthorizedHelper();\n" + dtype_return,
        1,
    ) + (
        "\npure func TileIssue371UnauthorizedHelper() => boolean\n"
        "begin\n    return TRUE;\nend;\n"
    )
    result = _census_texts(
        baseline, unknown, BASELINE_OBJECT,
        "real-mutated-issue371-unknown-helper", enforce_closure=False,
    )
    if result["pass"] or not any(
        "common-helper definition set changed: TileIssue371UnauthorizedHelper" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #371 unknown helper did not fail closed")


def _issue356_reduction_source_mutation_canaries() -> None:
    """Keep #356 reduction source helper and #338 expansion callers bounded."""
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    baseline = _ref_texts(BASELINE_OBJECT, paths)
    candidate = _ref_texts("working-tree", paths)
    result = _census_texts(
        baseline, candidate, BASELINE_OBJECT,
        "real-issue356-reduction-source-candidate", enforce_closure=True,
    )
    classified = {
        row["name"] for row in result["common_helper_deltas"]
        if row.get("classification") == ISSUE356_REDUCTION_CLASSIFICATION
    }
    expected = (set(ISSUE356_REDUCTION_HELPER_DEFINITION_DELTAS) |
                set(ISSUE356_REDUCTION_HELPER_BODY_CHANGES))
    if not result["pass"] or classified != expected:
        raise AssertionError(
            "Issue #356 reduction helper closure is incomplete: "
            + "; ".join(result["errors"][:12])
        )

    reduction_path = ISSUE356_REDUCTION_MODEL_PATH
    mutated = dict(candidate)
    mutated[reduction_path] += (
        "\npure func UnauthorizedReductionSourceCaller("
        "index: TileIndex, operation_type: TileDataType) => boolean\n"
        "begin\n"
        "    return TileReductionSourceLegalAs(index, operation_type);\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue356-reduction-source-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #356/#357 reduction helper owner/layout/caller closure mismatch: "
        "TileReductionSourceLegalAs" in error
        for error in result["errors"]
    ):
        raise AssertionError("unlisted #356 reduction helper caller did not fail closed")

    expansion_path = R4_EXECUTION_HELPER["path"]
    mutated = dict(candidate)
    mutated[expansion_path] += (
        "\npure func UnauthorizedIssue338ExpansionCaller() => boolean\n"
        "begin\n"
        "    ExecuteTileExpand(0, 0, 0, 0, 0);\n"
        "    return TRUE;\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue338-expansion-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #338 r4 ExecuteTileExpand must remain scoped to the sixteen expansion operations" in error
        for error in result["errors"]
    ):
        raise AssertionError("unlisted #338 expansion caller did not fail closed")


def _issue360_gm_obligation_helper_mutation_canaries() -> None:
    """Keep the #360/#341 layout-neutral helper inventory exact."""
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    baseline = _ref_texts(BASELINE_OBJECT, paths)
    candidate = _ref_texts("working-tree", paths)
    result = _census_texts(
        baseline, candidate, BASELINE_OBJECT,
        "real-issue360-gm-obligation-helper-candidate", enforce_closure=True,
    )
    classified = {
        row["name"] for row in result["common_helper_deltas"]
        if row.get("classification") == ISSUE360_GM_OBLIGATION_HELPER_CLASSIFICATION
    }
    independently_checked = {"ExecuteTileStoreSnapshot", "ExecuteTileStoreSnapshotProgress",
                             "TileStoreFootprintIsValidated", "TileStoreHasActiveElements"}
    if not result["pass"] or not (set(ISSUE360_GM_OBLIGATION_HELPERS) - independently_checked).issubset(classified):
        raise AssertionError(
            "Issue #360 helper owner/layout/caller inventory is incomplete: "
            + "; ".join(result["errors"][:12])
        )

    shared_path = "asl/block/model/operands/shared-bindings.asl"
    wrong_owner_path = "asl/block/model/dispatch/gm-obligation-dispatch.asl"
    publication_definition = next(
        row["body"] for row in _function_defs(candidate[shared_path], shared_path)
        if row["name"] == "BundleSharedPublicationAvailable"
    )
    mutated = dict(candidate)
    mutated[shared_path] = mutated[shared_path].replace(
        publication_definition, "", 1)
    mutated[wrong_owner_path] += "\n" + publication_definition + "\n"
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue341-publication-owner", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "BundleSharedPublicationAvailable" in error
        for error in result["errors"]
    ):
        raise AssertionError("wrong-owner #341 publication helper did not fail closed")

    mutated = dict(candidate)
    mutated[shared_path] += (
        "\nreadonly func BundleUnlistedSharedPublicationCaller() => boolean\n"
        "begin\n"
        "    return BundleSharedPublicationAvailable();\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue341-publication-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "BundleSharedPublicationAvailable" in error
        for error in result["errors"]
    ):
        raise AssertionError("unlisted #341 publication helper caller did not fail closed")

    gmov_path = "asl/block/model/dispatch/tlsu-gmov-helpers.asl"
    mutated = dict(candidate)
    mutated[gmov_path] += (
        "\nreadonly func BundleUnlistedGMOVSourceCaller() => boolean\n"
        "begin\n"
        "    return BundleGMOVPESourceTileReady(_Tiles[[0]]);\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue360-gmov-source-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "BundleGMOVPESourceTileReady" in error
        for error in result["errors"]
    ):
        raise AssertionError("unlisted #360 GMOV source helper caller did not fail closed")

    mutated = dict(candidate)
    marker = "return TileInfoDescriptorLegal(tile);"
    replacement = "return TileInfoDescriptorLegal(tile) && tile.layout == TileLayout_RowMajor;"
    if marker not in mutated[gmov_path]:
        raise AssertionError("#360 GMOV source helper layout canary source is missing")
    mutated[gmov_path] = mutated[gmov_path].replace(marker, replacement, 1)
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue360-gmov-source-layout", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "BundleGMOVPESourceTileReady" in error
        for error in result["errors"]
    ):
        raise AssertionError("layout-bearing #360 GMOV source helper did not fail closed")

    atomic_path = "asl/block/model/dispatch/tlsu-atomic-tstore.asl"
    tile_dispatch_path = "asl/block/model/dispatch/tile-execution.asl"
    atomic_operation = next(
        row["body"] for row in _function_defs(candidate[atomic_path], atomic_path)
        if row["name"] == "ExecuteBundleAtomicTSTOREOperation"
    )
    mutated = dict(candidate)
    mutated[atomic_path] = mutated[atomic_path].replace(atomic_operation, "", 1)
    mutated[tile_dispatch_path] += "\n" + atomic_operation + "\n"
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue397-atomic-dispatch-owner", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "ExecuteBundleAtomicTSTOREOperation" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #397 Atomic TSTORE dispatch owner drift did not fail closed")

    mutated = dict(candidate)
    mutated[atomic_path] += (
        "\nreadonly func UnlistedAtomicTStoreServiceCaller() => boolean\n"
        "begin\n"
        "    return ExecuteBundleAtomicTSTOREOperation();\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue397-atomic-dispatch-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "ExecuteBundleAtomicTSTOREOperation" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #397 Atomic TSTORE extra helper caller did not fail closed")

    # The selected-mode predicate is also called by the generic dispatch
    # boundary to recognize an already captured Atomic TSTORE completion.
    # Keep that new direct caller explicit so it cannot drift or disappear.
    atomic_selected_caller_path = "asl/block/model/dispatch/gm-obligation-dispatch.asl"
    atomic_selected_caller_name = "ExecuteBundleTileOperationWithAcceptedApplicabilityRules"
    atomic_selected_caller = next(
        row["body"] for row in _function_defs(
            candidate[atomic_selected_caller_path], atomic_selected_caller_path
        ) if row["name"] == atomic_selected_caller_name
    )
    mutated = dict(candidate)
    without_selected_calls = atomic_selected_caller.replace(
        "BundleAtomicTStoreSelected()", "FALSE"
    )
    if without_selected_calls == atomic_selected_caller:
        raise AssertionError("Atomic TSTORE selected caller canary source is missing")
    mutated[atomic_selected_caller_path] = mutated[atomic_selected_caller_path].replace(
        atomic_selected_caller, without_selected_calls, 1
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue397-atomic-selected-missing-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "BundleAtomicTStoreSelected" in error
        for error in result["errors"]
    ):
        raise AssertionError("missing Atomic TSTORE selected caller did not fail closed")

    mutated = dict(candidate)
    mutated[atomic_path] += (
        "\nreadonly func UnlistedAtomicTStoreSelectedCaller() => boolean\n"
        "begin\n"
        "    return BundleAtomicTStoreSelected();\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue397-atomic-selected-extra-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "BundleAtomicTStoreSelected" in error
        for error in result["errors"]
    ):
        raise AssertionError("extra Atomic TSTORE selected caller did not fail closed")

    # Consumer retirement now uses the same source-slot mapping directly as
    # the producer readiness path. Track this additional owner-local caller.
    source_slot_path = "asl/block/model/operands/portable-carriers.asl"
    source_slot_caller_name = "RetireAtomicTStoreConsumerDependencies"
    source_slot_caller = next(
        row["body"] for row in _function_defs(
            candidate[source_slot_path], source_slot_path
        ) if row["name"] == source_slot_caller_name
    )
    mutated = dict(candidate)
    without_source_slot_call = source_slot_caller.replace(
        "BundleLocalGenerationSlotForSource(source)", "64"
    )
    if without_source_slot_call == source_slot_caller:
        raise AssertionError("Atomic TSTORE dependency-retirement caller canary is missing")
    mutated[source_slot_path] = mutated[source_slot_path].replace(
        source_slot_caller, without_source_slot_call, 1
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue397-source-slot-missing-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "BundleLocalGenerationSlotForSource" in error
        for error in result["errors"]
    ):
        raise AssertionError("missing Atomic TSTORE source-slot caller did not fail closed")

    mutated = dict(candidate)
    mutated[source_slot_path] += (
        "\nreadonly func UnlistedAtomicTStoreSourceSlotCaller() => boolean\n"
        "begin\n"
        "    return BundleLocalGenerationSlotForSource(_BundleOperation.selector[4:0]) < 64;\n"
        "end;\n"
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue397-source-slot-extra-caller", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "BundleLocalGenerationSlotForSource" in error
        for error in result["errors"]
    ):
        raise AssertionError("extra Atomic TSTORE source-slot caller did not fail closed")

    mutated = dict(candidate)
    row_major_guard = "tile.layout != TileLayout_RowMajor ||"
    if row_major_guard not in mutated[atomic_path]:
        raise AssertionError("Issue #397 Atomic TSTORE RowMajor guard canary is missing")
    mutated[atomic_path] = mutated[atomic_path].replace(
        row_major_guard, "tile.layout != TileLayout_CUBE_M32 ||", 1
    )
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue397-atomic-dispatch-layout", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "ExecuteBundleAtomicTSTOREOperation" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #397 Atomic TSTORE layout-domain drift did not fail closed")

    shared_binding_path = "asl/block/model/operands/shared-bindings.asl"
    wrong_shared_owner_path = "asl/block/model/dispatch/gm-obligation-dispatch.asl"
    shared_offset_helper = next(
        row["body"] for row in _function_defs(
            candidate[shared_binding_path], shared_binding_path
        ) if row["name"] == "BundleSharedSubviewOffsetRawForPE"
    )
    mutated = dict(candidate)
    mutated[shared_binding_path] = mutated[shared_binding_path].replace(
        shared_offset_helper, "", 1
    )
    mutated[wrong_shared_owner_path] += "\n" + shared_offset_helper + "\n"
    result = _census_texts(
        baseline, mutated, BASELINE_OBJECT,
        "real-mutated-issue397-shared-subview-owner", enforce_closure=False,
    )
    if result["pass"] or not any(
        "Issue #360 GM-obligation helper owner/layout/caller closure mismatch: "
        "BundleSharedSubviewOffsetRawForPE" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #397 Shared subview helper owner drift did not fail closed")


def _reconciliation_mutation_canaries() -> None:
    paths = source_paths(BASELINE_OBJECT, "working-tree")
    baseline = _ref_texts(BASELINE_OBJECT, paths)
    candidate = _ref_texts("working-tree", paths)
    cases = [
        ("asl/tile/model/legality/matrix-shape.asl",
         "_Tiles[[destination]].layout == _Tiles[[left]].layout;",
         "TRUE;", "unclassified relation delta"),
        ("asl/block/model/dispatch/tile-execution.asl",
         "_Tiles[[operands.source0]].layout == TileLayout_RowMajor then",
         "_Tiles[[operands.source0]].layout != TileLayout_RowMajor then",
         "TSTORE Normal Local NORM guarded dispatch changed"),
    ]
    for path, original, replacement, expected in cases:
        if original not in candidate[path]:
            raise AssertionError(f"reconciliation canary source missing: {original}")
        mutated = dict(candidate)
        mutated[path] = mutated[path].replace(original, replacement, 1)
        result = _census_texts(baseline, mutated, BASELINE_OBJECT,
                               "reconciliation-mutated", enforce_closure=False)
        if not any(expected in error for error in result["errors"]):
            raise AssertionError(f"reconciliation mutation escaped: {original}")

    mutated = dict(candidate)
    path = "asl/block/model/dispatch/tile-instruction-operands.asl"
    mutated[path] += ("\nfunc UnauthorizedStoreCaller() => boolean\nbegin\n"
                      "    return ExecuteBundleNormalLocalTSTORE(DefaultTileInstructionOperands());\nend;\n")
    result = _census_texts(baseline, mutated, BASELINE_OBJECT,
                           "reconciliation-extra-caller", enforce_closure=False)
    if not any("reconciliation helper owner/layout/caller closure mismatch: ExecuteBundleNormalLocalTSTORE" in error
               for error in result["errors"]):
        raise AssertionError("unlisted normal TSTORE helper caller escaped")



def self_test() -> None:
    base = _fixture()
    good = _census_texts(base, base, "fixture-baseline", "fixture-candidate", enforce_closure=False)
    if good["errors"]:
        raise AssertionError("fixture census unexpectedly failed: " + "; ".join(good["errors"]))
    bad_layout = dict(base)
    bad_layout["asl/tile/model/legality/common.asl"] = bad_layout["asl/tile/model/legality/common.asl"].replace(
        "TileLayout_CUBE_M32;", "TileLayout_CUBE_M32 || layout == TileLayout_CUBE_N8;")
    result = _census_texts(base, bad_layout, "fixture-baseline", "fixture-candidate", enforce_closure=False)
    if result["pass"] or not any("unclassified layout delta" in error or "unclassified common-helper" in error for error in result["errors"]):
        raise AssertionError("common-helper layout mutation canary failed closed")
    effective_type_helper = (
        "pure func BundleFPATREffectiveDataType() => boolean\n"
        "begin\n    return TRUE;\nend;\n"
    )
    helper_addition = dict(base)
    common_path = "asl/tile/model/legality/common.asl"
    helper_addition[common_path] = helper_addition[common_path].replace(
        "readonly func Execute() => boolean\nbegin\n    return TRUE;\nend;\n",
        "readonly func Execute() => boolean\nbegin\n    return BundleFPATREffectiveDataType();\nend;\n",
    ) + effective_type_helper
    result = _census_texts(base, helper_addition, "fixture-baseline", "fixture-candidate", enforce_closure=False)
    if not result["pass"] or not any(
        row["name"] == "BundleFPATREffectiveDataType" and
        row["classification"] == FPATR_EFFECTIVE_TYPE_CLASSIFICATION
        for row in result["common_helper_deltas"]
    ):
        raise AssertionError("Issue #345 layout-free effective-type helper was not classified")
    layout_bearing_helper = dict(helper_addition)
    layout_bearing_helper[common_path] = layout_bearing_helper[common_path].replace(
        effective_type_helper,
        effective_type_helper.replace("return TRUE;", "return TileLayout_CUBE_N8 == TileLayout_CUBE_N8;"),
    )
    result = _census_texts(base, layout_bearing_helper, "fixture-baseline", "fixture-candidate", enforce_closure=False)
    if result["pass"] or not any(
        "unauthorized B.FPATR effective-type helper definition delta" in error
        for error in result["errors"]
    ):
        raise AssertionError("Issue #345 helper allowlist authorized a layout-bearing definition")
    bad_relation = dict(base)
    bad_relation["asl/tile/model/legality/shape.asl"] = bad_relation["asl/tile/model/legality/shape.asl"].replace(
        "_Tiles[[left]].layout == _Tiles[[right]].layout", "TRUE")
    result = _census_texts(base, bad_relation, "fixture-baseline", "fixture-candidate", enforce_closure=False)
    if result["pass"] or not any("unclassified relation delta" in error for error in result["errors"]):
        raise AssertionError("same-layout relation mutation canary failed closed")
    bad_bias = dict(base)
    bad_bias["asl/tile/model/legality/matrix.asl"] = bad_bias["asl/tile/model/legality/matrix.asl"].replace(
        "_Tiles[[bias]].layout == _Tiles[[left]].layout", "TRUE")
    result = _census_texts(base, bad_bias, "fixture-baseline", "fixture-candidate", enforce_closure=False)
    if result["pass"] or not any("unclassified layout delta" in error or "required Bias layout equality missing" in error for error in result["errors"]):
        raise AssertionError("Bias equality mutation canary failed closed")
    bad_conditional = dict(base)
    bad_conditional["asl/tile/TMATMUL_BIAS.asl"] = bad_conditional["asl/tile/TMATMUL_BIAS.asl"].replace(
        "matching D and Local A when present", "matching D when present")
    result = _census_texts(base, bad_conditional, "fixture-baseline", "fixture-candidate", enforce_closure=False)
    if result["pass"] or not any("required Bias conditional-A relation missing" in error for error in result["errors"]):
        raise AssertionError("Bias conditional-A mutation canary failed closed")
    duplicate = dict(base)
    duplicate["asl/tile/TADD.asl"] = duplicate["asl/tile/TADD.asl"].replace(
        '"source1","role":"source-right"', '"source1","role":"source-right"},{"field":"source1","role":"duplicate"')
    result = _census_texts(base, duplicate, "fixture-baseline", "fixture-candidate", enforce_closure=False)
    if result["pass"] or not any("duplicate authoritative operand" in error or "inventory changed" in error for error in result["errors"]):
        raise AssertionError("duplicate inventory ownership canary failed closed")
    unknown = dict(base)
    unknown["asl/tile/TADD.asl"] = unknown["asl/tile/TADD.asl"].replace(
        '"source1","role":"source-right"', '"source9","role":"unknown-layout-role"')
    result = _census_texts(base, unknown, "fixture-baseline", "fixture-candidate", enforce_closure=False)
    if result["pass"] or not any("inventory changed" in error or "extraction gap" in error for error in result["errors"]):
        raise AssertionError("unknown inventory role canary failed closed")
    missing = dict(base)
    missing["asl/tile/TADD.asl"] = missing["asl/tile/TADD.asl"].replace("// PTO-INSTRUCTION: ", "// PTO-INSTRUCTION-REMOVED: ")
    result = _census_texts(base, missing, "fixture-baseline", "fixture-candidate", enforce_closure=False)
    if result["pass"] or not any("missing authoritative PTO-INSTRUCTION" in error or "inventory changed" in error for error in result["errors"]):
        raise AssertionError("missing inventory owner canary failed closed")
    _reconciliation_mutation_canaries()
    _real_relation_mutation_canaries()
    _execution_mask_support_mutation_canaries()
    _issue349_predicatecell_helper_mutation_canaries()
    _issue374_shared_matrix_mutation_canaries()
    _issue395_shared_tmov_mutation_canaries()
    _issue422_shared_nd_to_cube_mutation_canaries()
    _issue395_writer_parent_mutation_canaries()
    _issue371_b64_mutation_canaries()
    _issue360_gm_obligation_helper_mutation_canaries()
    _issue356_reduction_source_mutation_canaries()
    print("layout-relation census end-to-end canaries passed: same-layout/Bias/helper/inventory/real-relation/indexed-domain/r4 owner, ExecutionMask, Issue #207 selector, Issue #349 PredicateCell owner/layout/caller closure, Issue #371 M32 b64 double-CELL, Issue #360/#341 GM and source-lifetime helper owner/caller/layout, Issue #374 packed private Shared view, Issue #395 TMOV DATR/helper callers, Issue #422 reverse TMOV selector and helper closure, writer-parent preservation, and bounded reduction-source mutations rejected")


def main() -> int:
    parser = argparse.ArgumentParser()
    # The census compares the candidate against the frozen architectural
    # baseline fixture by default so the receipt stays valid as origin/main
    # advances; PTO_CENSUS_BASELINE may override for diagnostics.
    parser.add_argument("--baseline", default=BASELINE_OBJECT)
    parser.add_argument("--candidate", default="HEAD")
    parser.add_argument("--output", type=Path)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--write-baseline-fixture", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        self_test()
        return 0
    if args.write_baseline_fixture:
        payload = _generate_baseline_fixture()
        if args.check:
            if not BASELINE_FIXTURE_PATH.is_file() or BASELINE_FIXTURE_PATH.read_text(encoding="utf-8") != payload:
                print(f"stale or missing baseline fixture: {BASELINE_FIXTURE_PATH}", file=sys.stderr)
                return 1
        else:
            BASELINE_FIXTURE_PATH.parent.mkdir(parents=True, exist_ok=True)
            BASELINE_FIXTURE_PATH.write_text(payload, encoding="utf-8")
        print(payload, end="")
        return 0
    result = census(args.baseline, args.candidate)
    payload = json.dumps(result, indent=2, sort_keys=True) + "\n"
    if args.output:
        if args.check:
            if not args.output.is_file() or args.output.read_text(encoding="utf-8") != payload:
                print(f"stale or missing census receipt: {args.output}", file=sys.stderr)
                return 1
        else:
            args.output.parent.mkdir(parents=True, exist_ok=True)
            args.output.write_text(payload, encoding="utf-8")
    print(payload, end="")
    return 0 if result["pass"] else 1


if __name__ == "__main__":
    sys.exit(main())
