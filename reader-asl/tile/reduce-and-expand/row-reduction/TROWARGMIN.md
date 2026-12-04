---
id: PTO-TILE-TROWARGMIN
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.SFU selects TEPL Mode 2 Function 13 (0x04D).
One terminating Local B.IOT binds one persistent numeric source and one newly renamed result.
BSTART selects the source operation type from FP64, FP32, FP16, BF16, S64, S32, S16, S8, U64, U32, U16 and U8.
An equal-width non-packed backing can supply raw carriers without retagging.
Preflight rejects RCPE6M2 backing, ExecutionMask, either empty axis, and an
undefined or operation-encoding-invalid source coordinate. Omitted LB0 and LB1 supply one. Explicit dimensions must be nonzero. RowMajor source Col defaults to ValidCol. Direct CUBE_M16 and CUBE_M32 use capacity-based source columns when LB2 is omitted and the backing-type storage alignment when supplied.
B.DATR selects NORM/RowMajor by default, 29 for CUBE_M32, or 31 for CUBE_M16.
Local b64 is allowed in M32 using two CELLs per logical column.
The result has ValidRow × 1 valid elements. RowMajor physical Col is 1.
CUBE keeps the source physical Col and derives the minimum layout Rows.
The result is U32 and its capacity is checked independently.

```asl
let participate = Bundle.participating;
let n = Bundle.local_source0;
let d = Bundle.local_target;
let t = DecodeTileType(Bundle.data_type);
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let fp = TileDataTypeIsFloating(t);
let signed = TileDataTypeIsSigned(t);
```

## Operation

An all-NaN axis returns index zero. Each typed min/max step still runs
and accumulates its numeric flags.

```asl
if !participate then return; end;

let source = Tile[n];
var result = NewLocalTile(d);
var flags = Zeros{5};
for row = 0 to rows - 1 do
    var accumulator : ElemBits(t) = Elem(source, row, 0);
    var index = 0;
    var all_nan = if fp then FPIsNaN(t, accumulator) else FALSE;
    for col = 1 to cols - 1 do
        let x = Elem(source, row, col);
        var next = accumulator;
        if fp then
            all_nan = all_nan && FPIsNaN(t, x);
            let (step, step_flags) = FPMinimumNumber(t, accumulator, x);
            next = step;
            flags = flags OR step_flags;
        else
            let a = if signed then SInt(accumulator) else UInt(accumulator);
            let b = if signed then SInt(x) else UInt(x);
            next = if b < a then x else accumulator;
        end;
        if next == x && next != accumulator then index = col; end;
        accumulator = next;
    end;
    let selected_index = if all_nan then 0 else index;
    result = PutElem(result, row, 0, Zeros{32} + selected_index);
end;
PublishTileGroup([(d, Pad(result, pad))], flags);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/reduce-and-expand/row-reduction/TROWARGMIN.asl) — selector, applicable forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules.
- [Tile completion](../../../../asl/block/model/dispatch/tile-execution.asl) — ordinary Local route and writer-prepared route selection.
- [Bundle operands](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — BundleTileInstructionOperands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — ResolveBundleTileDestinationsForOperationAndWriterEffects.
- [Destination shape](../../../../asl/block/model/dispatch/destination-shape.asl) — resolved physical and logical result geometry.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — generated indexed-destination and writer-prepared value entries.
- [Effective dimensions](../../../../asl/block/model/schema/dimensions.asl) — shared omitted-dimension value.
- [Double-CELL storage](../../../../asl/tile/model/shape/cube-double-cell.asl) — PTO-CUBE-M32-B64-DOUBLE-CELL-001.
- [Closed reduction](../../../../asl/block/model/dispatch/reduction-schema.asl) — one source, mask rejection and operation-typed legality.
- [Full-shape source](../../../../asl/block/model/dispatch/comparison-schema.asl) — SelectedBundleComparisonShapeMatches.
- [Indexed legality](../../../../asl/tile/model/legality/reduction-and-expansion.asl) — TileReductionSourceLegalAs and TileOperandsLegal_ExecuteTileReduction.
- [Prepared legality](../../../../asl/tile/model/legality/destination-value.asl) — TileOperandsLegal_ExecuteTileReductionToValue.
- [Value execution](../../../../asl/tile/model/execution/reduction.asl) — ExecuteTileReductionToValue and TileReductionStepWithFlags.
- [Typed numeric step](../../../../asl/tile/model/execution/elementwise.asl) — TileProfileBinaryWithFlags.
- [Floating min/max](../../../../asl/arch/features/minmax.asl) — HardwareNumericFloatingMinMax.
- [Pinned floating arithmetic](../../../../asl/scalar/model/fsu/scalar-fp.asl) — ScalarFPBinaryProfile.
- [AVS tile-exec-trowargmin-local64-family-001](../../../../tests/asl/tile/reduce-and-expand/row-reduction/TROWARGMIN/tile-exec-trowargmin-local64-family-001.asl) — focused source evidence.
- [AVS tile-exec-trowargmin-tie-001](../../../../tests/asl/tile/reduce-and-expand/row-reduction/TROWARGMIN/tile-exec-trowargmin-tie-001.asl) — focused source evidence.

Shared preflight precedes payload snapshots. The indexed and writer-prepared forms
compute the same logical value before publishing it, with the writer target
resolved by the permitted Local generation binding.

**OMITTED-ROWMAJOR-LB2.** Omitted LB2 derives physical source Col from
ValidCol.

The axis origin seeds each scan without a numeric step. A later
floating step selects the number over a single NaN, uses the preferred
sign for a zero pair, and contributes NV for signaling NaNs. A length-one
axis produces no per-step flags.

**ARG-ALL-NAN-INDEX.** An all-NaN axis publishes index zero. Each
typed step still contributes its numeric flags. On an axis containing
a number, the scan retains the first equal winner and follows the typed
sign preference for a signed-zero pair.
[All-NaN axis AVS](../../../../tests/asl/tile/model/execution/reduction/tile-exec-arg-reduction-nan-001.asl)
