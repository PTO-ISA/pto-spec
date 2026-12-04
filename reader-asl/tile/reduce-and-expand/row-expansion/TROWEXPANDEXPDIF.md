---
id: PTO-TILE-TROWEXPANDEXPDIF
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.SFU selects TEPL Mode 2 Function 11 (0x04B).
The ordinary Local B.IOT binds the full-shape left source followed by the broadcast source and
the renamed result. A CUBE predicate GPR ExecutionMask occupies B.IOR.
For PredicateCELL, the two arithmetic sources occupy the nonterminating
B.IOT and the mask and result occupy the terminating B.IOT.
B.DATR selects NORM/RowMajor by default, 29 for CUBE_M32, or 31 for CUBE_M16.
Local b64 is allowed in M32 using two CELLs per logical column.
Omitted LB0 and LB1 supply one. RowMajor physical Col defaults to ValidCol.
For CUBE, destination columns follow explicit LB2 or target capacity as applicable.
A distinct equal-width non-packed backing supplies raw carriers for the
selected operation view. The full-shape source matches the result's logical
geometry and the layout-dependent physical source shape.
The broadcast source has matching ValidRow and at least one valid column.
B.DATR.RMode is a byte offset, zero when omitted and always zero in RowMajor.
CUBE preflight follows B.SUBVIEW and checks alignment to the source operation
element size, a bound below 4 bytes for ordinary M32 or 8 for M16 or b64 M32,
and a slot in the first logical CELL group and below broadcast ValidCol.
The exact type pairs are FP64→FP64, FP32→FP32, FP16→FP16, BF16→BF16
and FP16/BF16→FP32. Omitted B.DATR or DTYPE_NONE inherits the source
type. An explicitly encoded B.DATR type zero selects FP64.
Without ExecutionMask the sources must have fully defined valid regions.
With ExecutionMask, mapped elements need definedness only when consumed
by an active output. Only consumed operation-view values need encoding validation.

```asl
let participate = Bundle.participating;
let n = Bundle.local_source0;
let broadcast_source = Bundle.local_source1;
let d = Bundle.local_target;
let src_type = DecodeTileType(Bundle.data_type);
let t = if !Bundle.datr_present || Bundle.datr_type == DTYPE_NONE
    then src_type else DecodeTileType(Bundle.datr_type);
let widen = src_type != t;
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let mask = Bundle.execution_mask;
let byte_offset = if Bundle.datr_present then UInt(Bundle.rmode) else 0;
let element_bytes = TileElementBits(src_type) DIV 8;
let slot = if Bundle.layout == RowMajor then 0 else byte_offset DIV element_bytes;
let rounding = RNE;
```

## Operation

```asl
if !participate then return; end;

let source = Tile[n];
let broadcast = Tile[broadcast_source];
var result = NewLocalTile(d);
var flags = Zeros{5};
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        var value : ElemBits(t);
        if Active(mask, row, col) then
            let x = Elem(source, row, col);
            let y = Elem(broadcast, row, slot);
            let left = if widen then ExactWidenToFP32(src_type, x) else x;
            let right = if widen then ExactWidenToFP32(src_type, y) else y;
            let (difference, sub_flags) = FPSub(t, rounding, left, right);
            let (step, exp_flags) = FPExp(t, rounding, difference, TileSFU);
            value = step;
            flags = flags OR sub_flags OR exp_flags;
        else
            value = Inactive(mask, row, col);
        end;
        result = PutElem(result, row, col, value);
    end;
end;
PublishTileGroup([(d, Pad(result, pad))], flags);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/reduce-and-expand/row-expansion/TROWEXPANDEXPDIF.asl) — selector, applicable forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules.
- [Tile completion](../../../../asl/block/model/dispatch/tile-execution.asl) — ordinary Local route and writer-prepared route selection.
- [Bundle operands](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — BundleTileInstructionOperands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — ResolveBundleTileDestinationsForOperationAndWriterEffects.
- [Destination shape](../../../../asl/block/model/dispatch/destination-shape.asl) — resolved physical and logical result geometry.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — generated indexed-destination and writer-prepared value entries.
- [Effective dimensions](../../../../asl/block/model/schema/dimensions.asl) — shared omitted-dimension value.
- [Double-CELL storage](../../../../asl/tile/model/shape/cube-double-cell.asl) — PTO-CUBE-M32-B64-DOUBLE-CELL-001.
- [Closed expansion](../../../../asl/block/model/dispatch/expansion-schema.asl) — COPY, binary, and split-final PredicateCELL bindings.
- [Full-shape source](../../../../asl/block/model/dispatch/comparison-schema.asl) — SelectedBundleComparisonShapeMatches.
- [Broadcast legality](../../../../asl/tile/model/legality/reduction-and-expansion.asl) — TileExpansionBroadcastElementsLegalAs, TileExpansionBroadcastSelectorLegal and TileExpansionBroadcastNonzero.
- [Prepared legality](../../../../asl/tile/model/legality/destination-value.asl) — TileOperandsLegal_ExecuteTileExpandToValue.
- [Value execution](../../../../asl/tile/model/execution/expansion.asl) — ExecuteTileExpandToValue and PTO-TILE-MODEL-EXECUTION-MASK-EXPANSION-001.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive result policy.
- [Typed numeric step](../../../../asl/tile/model/execution/elementwise.asl) — TileProfileBinaryWithFlags.
- [Floating min/max](../../../../asl/arch/features/minmax.asl) — HardwareNumericFloatingMinMax.
- [Pinned floating arithmetic](../../../../asl/scalar/model/fsu/scalar-fp.asl) — ScalarFPBinaryProfile.
- [EXPDIF numeric sequence](../../../../asl/tile/model/execution/expdif.asl) — TileExpdifValueWithTypesAndFlags.
- [Mixed pipeline AVS](../../../../tests/asl/tile/model/execution/expdif/tile-exec-texpdif-pipeline-001.asl) — independent widen-first values and NX.
- [AVS tile-exec-trowexpandexpdif-compose-001](../../../../tests/asl/tile/reduce-and-expand/row-expansion/TROWEXPANDEXPDIF/tile-exec-trowexpandexpdif-compose-001.asl) — focused source evidence.
- [AVS tile-exec-trowexpandexpdif-stage3-decoded-001](../../../../tests/asl/tile/reduce-and-expand/row-expansion/TROWEXPANDEXPDIF/tile-exec-trowexpandexpdif-stage3-decoded-001.asl) — focused source evidence.
- [AVS tile-exec-mask-expand-001](../../../../tests/asl/tile/model/execution/expansion/tile-exec-mask-expand-001.asl) — focused source evidence.
- [AVS block-exec-expansion-schema-row-byte-offset-positive-001](../../../../tests/asl/block/model/dispatch/expansion-schema/block-exec-expansion-schema-row-byte-offset-positive-001.asl) — focused source evidence.

Shared preflight precedes payload snapshots. The indexed and writer-prepared forms
compute the same logical value before publishing it, with the writer target
resolved by the permitted Local generation binding.

**OMITTED-ROWMAJOR-LB2.** Omitted LB2 derives physical source Col from
ValidCol.

An EXPDIF RowMajor destination also uses the effective LB2 for physical Col.

**MIXED-EXPDIF-STATUS.** The mixed profile exactly widens both sources,
subtracts in FP32, and applies FP32 EXP. The active coordinate contributes
the OR of the subtraction and exponential flags. For widened input pairs
0x3c000000/0x33800000 and 0x3f800000/0x3b000000, the subtraction is exact
and the exponential contributes NX.
