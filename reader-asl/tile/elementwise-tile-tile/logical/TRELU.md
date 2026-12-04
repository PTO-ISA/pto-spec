---
id: PTO-TILE-TRELU
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.VEC selects TEPL Mode 0 Function 23 (0x017).
The operation type is one of FP64, FP32, FP16, BF16, S64, U64, S32.
One terminating Local B.IOT supplies Src and the renamed destination.
The closed bundle checks bind the selected Local layout and physical geometry in
the prepared target. NORM or omission selects RowMajor, and layout codes 29
and 31 select CUBE_M32 and CUBE_M16. In ordinary
geometry omitted LB2 uses ValidCol, with omitted LB0 and LB1 each supplying one.
CUBE geometry, where admitted, is descriptor-derived. The selected BSTART type
interprets permitted equal-width non-packed source carriers independently of
their backing types. Explicitly present padding uses the B.DATR encoding.

```asl
let participate = Bundle.participating;
let n = Bundle.local_source0;
let d = Bundle.local_target;
let t = DecodeTileType(Bundle.data_type);
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let mask = Bundle.execution_mask;
let w = TileElementBits(t);
let fp = TileDataTypeIsFloating(t);
let signed = TileDataTypeIsSigned(t);
```

## Operation

```asl
if !participate then return; end;

let source = Tile[n];
var result = NewLocalTile(d);
var flags = Zeros{5};
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        var value : ElemBits(t);
        if Active(mask, row, col) then
            let x = Elem(source, row, col);
            if fp && FPIsNaN(t, x) then
                value = FPCanonicalNaN(t);
                if FPIsSignalingNaN(t, x) then
                    flags = flags OR '00001';
                end;
            elsif (fp || signed) && x[w-1] == '1' then
                value = Zeros{w};
            else
                value = x;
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
- [Mnemonic owner](../../../../asl/tile/elementwise-tile-tile/logical/TRELU.asl) — selector, closed forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — participation, readiness and retirement.
- [Tile execution](../../../../asl/block/model/dispatch/tile-execution.asl) — participation boundary, preflight and Local publication.
- [Bundle operand binding](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — resolved operation operands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — target sizing and writer effects.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — prepared-destination legality and value routes.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive destination policy.
- [Dimension rule](../../../../asl/block/model/schema/dimensions.asl) — effective LB values and decoded default geometry.
- [Closed bundle schema](../../../../asl/block/model/dispatch/tile-schema.asl) — SelectedBundleClosedUnarySchemaLegal.
- [Value execution](../../../../asl/tile/model/execution/unary.asl) — ExecuteTileUnary and ExecuteTileUnaryToValue → TileFixedUnaryValue.
- [AVS tile-exec-trelu-alias-001](../../../../tests/asl/tile/elementwise-tile-tile/logical/TRELU/tile-exec-trelu-alias-001.asl) — focused source evidence.
- [AVS tile-fault-trelu-capacity-001](../../../../tests/asl/tile/elementwise-tile-tile/logical/TRELU/tile-fault-trelu-capacity-001.asl) — focused source evidence.

Complete descriptor, active-payload and capacity checks precede the source snapshot. Inactive coordinates consume the resolved merge/zero value. The payload and padding are computed before publication.
