---
id: PTO-TILE-TSEL
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.VEC selects TEPL Mode 0 Function 26 (0x01A).
The packed Predicate and PredicateCell forms use two ordered B.IOT
bindings. The first binds the predicate and true Tile. The second binds
the false Tile and destination and terminates the stream. The CUBE GPR
form uses one B.IOT for both data sources and the Tile destination, with
B.IOR selecting the one or two predicate words.
The mutually exclusive RowMajor packed Predicate, CUBE PredicateCell, and
CUBE GPR forms share logical geometry. Omitted LB0 and LB1 supply one.
Omitted LB2 uses ValidCol for RowMajor. CUBE_M16/M32 geometry and GPR packing
derive from the admitted layout and operation type, including CUBE_M32
two-CELL-per-column mapping for 64-bit storage. Each numeric backing
type is independently checked for same-type or equal-width non-four-bit
reinterpretation. ExecutionMask participation is independent of the
operation predicate. RowMajor has no ExecutionMask carrier.

```asl
let participate = Bundle.participating;
let gpr_carrier = Predicate.gpr_carrier;
let d = Bundle.local_target;
let t = DecodeTileType(Bundle.data_type);
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let mask = Bundle.execution_mask;
let layout = Bundle.layout;
let w = TileElementBits(t);
let packed_rows = if layout == CUBE_M32 then 32 else 16;
let predicate_source = if gpr_carrier then None else Predicate.source;
let true_source = Predicate.true_source;
let low_reg = if gpr_carrier then Predicate.low_reg else None;
let high_reg = if gpr_carrier && w == 8 then Predicate.high_reg else None;
let false_source = Predicate.false_source;
```

## Operation

```asl
if !participate then return; end;

let when_true = Tile[true_source];
let when_false = Tile[false_source];
let predicate_tile = if gpr_carrier then None else Tile[predicate_source];
let low = if gpr_carrier then PEGPR[CurrentPE, low_reg] else Zeros{64};
let high = if gpr_carrier && w == 8 then PEGPR[CurrentPE, high_reg] else Zeros{64};
var result = NewLocalTile(d);
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        var value : ElemBits(t);
        if Active(mask, row, col) then
            let packed_index = row + col * packed_rows;
            let selected = if gpr_carrier then
                (if packed_index < 64 then low[packed_index]
                    else high[packed_index - 64])
                else PredBit(predicate_tile, row, col);
            value = if selected == '1' then Elem(when_true, row, col)
                else Elem(when_false, row, col);
        else
            value = Inactive(mask, row, col);
        end;
        result = PutElem(result, row, col, value);
    end;
end;
PublishTile(d, Pad(result, pad));
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/elementwise-tile-tile/logical/TSEL.asl) — selector, closed forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — participation, readiness and retirement.
- [Tile execution](../../../../asl/block/model/dispatch/tile-execution.asl) — participation boundary, preflight and Local publication.
- [Bundle operand binding](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — resolved operation operands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — target sizing and writer effects.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — prepared-destination legality and value routes.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive destination policy.
- [Dimension rule](../../../../asl/block/model/schema/dimensions.asl) — effective LB values and decoded default geometry.
- [Closed bundle schema](../../../../asl/block/model/dispatch/comparison-schema.asl) — SelectedBundleClosedTSELSchemaLegal.
- [RowMajor shape preflight](../../../../asl/block/model/dispatch/comparison-schema.asl) — SelectedBundleComparisonShapeMatches.
- [Value execution](../../../../asl/tile/model/execution/comparison-value.asl) — prepared Local Predicate or numeric result path.
- [Predicate carrier dispatch](../../../../asl/block/model/dispatch/predicate-destination.asl) — ResolveBundlePredicateDestination and ExecuteBundleComparisonGPRCarrier.
- [CUBE GPR carrier geometry](../../../../asl/tile/model/legality/predicate-carriers.asl) — TileCubePredicateGPRDataTypeSupported and TileCubePredicateFieldCount.
- [Eight-bit GPR carrier AVS](../../../../tests/asl/tile/model/execution/predicate-carriers/tile-exec-gpr-mask-eight-bit-001.asl) — low and high compare words across U8, S8, E4M3, E5M2.
- [Value execution](../../../../asl/tile/model/execution/predicate-carriers.asl) — TileSelectCUBEGPRAsValue and TileSelectScalarCUBEGPRAsValue.
- [Value execution](../../../../asl/tile/model/execution/predicate-carriers-value.asl) — prepared CUBE GPR selection path.
- [AVS tile-exec-tsel-local64-decoded-cell-001](../../../../tests/asl/tile/elementwise-tile-tile/logical/TSEL/tile-exec-tsel-local64-decoded-cell-001.asl) — focused source evidence.
- [AVS tile-exec-tsel-local64-decoded-gpr-001](../../../../tests/asl/tile/elementwise-tile-tile/logical/TSEL/tile-exec-tsel-local64-decoded-gpr-001.asl) — focused source evidence.
- [AVS tile-fault-tsel-cross-carrier-alias-001](../../../../tests/asl/tile/elementwise-tile-tile/logical/TSEL/tile-fault-tsel-cross-carrier-alias-001.asl) — focused source evidence.

Check the operation predicate descriptor and shape before any effect. Its
PredicateCell basis is independent of the numeric backing and operation types.
Check operation predicate bytes for definedness and canonical values at active
coordinates. The separate ExecutionMask carrier itself must be fully defined
and canonical before capture. Source snapshots preserve aliasing. Active lanes
copy the selected encoding directly without numeric conversion or flags.
