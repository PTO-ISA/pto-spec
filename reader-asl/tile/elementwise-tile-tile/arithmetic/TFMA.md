---
id: PTO-TILE-TFMA
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.VEC selects TEPL Mode 0 Function 28 (0x01C).
The first B.IOT supplies multiplicands without a destination or last marker.
The second supplies the addend and the renamed destination and terminates the
operand sequence. DataType is FP64, FP32, FP16, BF16, S64, or U64. The closed
schema requires common physical shape, logical shape, backing type, and layout.
Omitted LB0 and LB1 each supply one. In ordinary geometry omitted LB2 uses ValidCol.
CUBE geometry is descriptor-derived. Layout defaults to NORM/RowMajor.

```asl
let participate = Bundle.participating;
let n = Bundle.local_source0;
let m = Bundle.local_source1;
let a = Bundle.local_source2;
let d = Bundle.local_target;
let t = DecodeTileType(Bundle.data_type);
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let mask = Bundle.execution_mask;
let fp = TileDataTypeIsFloating(t);
let rounding = RNE;
```

## Operation

```asl
if !participate then return; end;

let left = Tile[n];
let right = Tile[m];
let addend = Tile[a];
var result = NewLocalTile(d);
var flags = Zeros{5};
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        var value : ElemBits(t);
        if Active(mask, row, col) then
            let x = Elem(left, row, col);
            let y = Elem(right, row, col);
            let z = Elem(addend, row, col);
            if fp then
                let (step, step_flags) = FPFused(t, rounding, z, x, y, FALSE, FALSE, TileFused);
                value = step;
                flags = flags OR step_flags;
            else
                value = x * y + z;
            end;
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
- [Mnemonic owner](../../../../asl/tile/elementwise-tile-tile/arithmetic/TFMA.asl) — selector, closed forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — participation, readiness and retirement.
- [Tile execution](../../../../asl/block/model/dispatch/tile-execution.asl) — participation boundary, preflight and Local publication.
- [Bundle operand binding](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — resolved operation operands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — target sizing and writer effects.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — prepared-destination legality and value routes.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive destination policy.
- [Dimension rule](../../../../asl/block/model/schema/dimensions.asl) — effective LB values and decoded default geometry.
- [Closed bundle schema](../../../../asl/block/model/dispatch/tile-schema.asl) — SelectedBundleClosedTFMASchemaLegal.
- [Value execution](../../../../asl/tile/model/execution/fused-multiply-add.asl) — TFMAWithDestinationValue → TileFixedFusedMultiplyAddValue.
- [AVS tile-exec-tfma-alias-001](../../../../tests/asl/tile/elementwise-tile-tile/arithmetic/TFMA/tile-exec-tfma-alias-001.asl) — focused source evidence.
- [AVS tile-fault-tfma-capacity-001](../../../../tests/asl/tile/elementwise-tile-tile/arithmetic/TFMA/tile-fault-tfma-capacity-001.asl) — focused source evidence.

Integer arithmetic wraps to the element width. The Tile fused profile handles signaling NaN, zero times infinity and opposite-signed infinite sum before its fused fallback. A single format rounding follows a finite fused computation. All active flags and the padded target publish after the preflight.
