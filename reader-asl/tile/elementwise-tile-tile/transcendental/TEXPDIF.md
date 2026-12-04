---
id: PTO-TILE-TEXPDIF
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.SFU selects TEPL Mode 0 Function 29 (0x01D).
One terminating Local B.IOT binds two ordered sources and a renamed destination.
The exact type pairs are FP64→FP64, FP32→FP32, FP16→FP16, BF16→BF16, and
FP16/BF16→FP32. Encoded B.DATR DataType zero selects FP64, and DTYPE_NONE
inherits the source type. Source and destination descriptors share logical
geometry and use their own backing types for physical geometry and capacity.
LB0 is required. Omitted LB1 supplies one. Ordinary omitted LB2 uses ValidCol.
Layout defaults to NORM/RowMajor. CUBE_M16 and CUBE_M32 use their type-specific geometry.

```asl
let participate = Bundle.participating;
let n = Bundle.local_source0;
let m = Bundle.local_source1;
let d = Bundle.local_target;
let src_type = DecodeTileType(Bundle.data_type);
let t = if !Bundle.datr_present || Bundle.datr_type == DTYPE_NONE
    then src_type else DecodeTileType(Bundle.datr_type);
let widen = src_type != t;
let rounding = RNE;
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let mask = Bundle.execution_mask;
```

## Operation

```asl
if !participate then return; end;

let left = Tile[n];
let right = Tile[m];
var result = NewLocalTile(d);
var flags = Zeros{5};
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        var value : ElemBits(t);
        if Active(mask, row, col) then
            let raw_left = Elem(left, row, col);
            let raw_right = Elem(right, row, col);
            let x = if widen then ExactWidenToFP32(src_type, raw_left) else raw_left;
            let y = if widen then ExactWidenToFP32(src_type, raw_right) else raw_right;
            let (difference, sub_flags) = FPSub(t, rounding, x, y);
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
- [Mnemonic owner](../../../../asl/tile/elementwise-tile-tile/transcendental/TEXPDIF.asl) — selector, closed forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — participation, readiness and retirement.
- [Tile execution](../../../../asl/block/model/dispatch/tile-execution.asl) — participation boundary, preflight and Local publication.
- [Bundle operand binding](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — resolved operation operands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — target sizing and writer effects.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — prepared-destination legality and value routes.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive destination policy.
- [Dimension rule](../../../../asl/block/model/schema/dimensions.asl) — effective LB values and decoded default geometry.
- [Closed bundle schema](../../../../asl/block/model/dispatch/tile-schema.asl) — SelectedBundleClosedBinarySchemaLegal and SelectedBundleExponentialDifferenceTypes.
- [Value execution](../../../../asl/tile/model/execution/expdif.asl) — ExecuteTileExpdifToValue → TileExpdifValueWithTypesAndFlags.
- [Mixed pipeline AVS](../../../../tests/asl/tile/model/execution/expdif/tile-exec-texpdif-pipeline-001.asl) — independent widen-first values and NX.
- [AVS tile-exec-texpdif-decoded-carriers-001](../../../../tests/asl/tile/elementwise-tile-tile/transcendental/TEXPDIF/tile-exec-texpdif-decoded-carriers-001.asl) — focused source evidence.

Only active coordinates enter exact widening, SUB or EXP. Widening preserves
signed zero and NaN signaling/payload for the subsequent FP32 arithmetic.

**TEXPDIF-MIXED-STATUS.** The mixed profile exactly widens both sources,
subtracts in FP32, and applies FP32 EXP. The active coordinate contributes
the OR of the subtraction and exponential flags. For widened input pairs
0x3c000000/0x33800000 and 0x3f800000/0x3b000000, the subtraction is exact
and the exponential contributes NX.
