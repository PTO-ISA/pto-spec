---
id: PTO-TILE-TMAXS
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.VEC selects TEPL Mode 1 Function 11 (0x02B).
The operation type is one of FP64, FP32, FP16, BF16, S64, S32, S16, S8, U64, U32, U16, U8.
A terminating Local B.IOT binds one source and a renamed destination.
Optional B.IOR supplies a private absolute GPR per participating PE; omission
selects GPR0. The scalar is broadcast as low element-width raw bits.
The closed bundle checks bind the selected Local layout and physical geometry in
the prepared target. NORM or omission selects RowMajor, and layout codes 29
and 31 select CUBE_M32 and CUBE_M16. In ordinary
geometry omitted LB2 uses ValidCol, with omitted LB0 and LB1 each supplying one.
CUBE geometry, where admitted, is descriptor-derived. The selected BSTART type
interprets permitted equal-width non-packed source carriers independently of
their backing types. Explicitly present padding uses the B.DATR encoding.
Masked forms bind the separate ExecutionMask carrier in the accepted stream.

```asl
let participate = Bundle.participating;
let n = Bundle.local_source0;
let scalar_reg = Bundle.scalar_reg;
let d = Bundle.local_target;
let t = DecodeTileType(Bundle.data_type);
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let mask = Bundle.execution_mask;
let fp = TileDataTypeIsFloating(t);
let signed = TileDataTypeIsSigned(t);
let w = TileElementBits(t);
```

## Operation

```asl
if !participate then return; end;

let left = Tile[n];
let y = PEGPR[CurrentPE, scalar_reg][w-1:0];
var result = NewLocalTile(d);
var flags = Zeros{5};
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        var value : ElemBits(t);
        if Active(mask, row, col) then
            let x = Elem(left, row, col);
            if fp then
                let (step, step_flags) = FPMaximumNumber(t, x, y);
                value = step;
                flags = flags OR step_flags;
            else
                let keep_left = if signed then SInt(x) >= SInt(y)
                    else UInt(x) >= UInt(y);
                value = if keep_left then x else y;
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
- [Mnemonic owner](../../../../asl/tile/tile-scalar-and-immediate/arithmetic/TMAXS.asl) — selector, closed forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — participation, readiness and retirement.
- [Tile execution](../../../../asl/block/model/dispatch/tile-execution.asl) — participation boundary, preflight and Local publication.
- [Bundle operand binding](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — resolved operation operands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — target sizing and writer effects.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — prepared-destination legality and value routes.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive destination policy.
- [Dimension rule](../../../../asl/block/model/schema/dimensions.asl) — effective LB values and decoded default geometry.
- [Closed bundle schema](../../../../asl/block/model/dispatch/tile-scalar-schema.asl) — SelectedBundleClosedTileScalarBinarySchemaLegal.
- [RowMajor shape preflight](../../../../asl/block/model/dispatch/comparison-schema.asl) — SelectedBundleComparisonShapeMatches.
- [Value execution](../../../../asl/tile/model/execution/elementwise.asl) — ExecuteTileScalar or ExecuteTileScalarToValue → TileProfileBinaryWithFlags.
- [Prepared-value legality](../../../../asl/tile/model/legality/destination-value.asl) — TileOperandsLegal_ExecuteTileScalarToValue.
- [Numeric status](../../../../asl/arch/state/numeric-status.asl) — PTO-NUMERIC-STATUS-STICKY-001.
- [Value execution](../../../../asl/tile/model/execution/minmax.asl) — TileFloatingMinMaxValue.
- [Floating min/max numeric owner](../../../../asl/arch/features/minmax.asl) — HardwareNumericFloatingMinMax.
- [AVS tile-exec-tmaxs-unsigned-001](../../../../tests/asl/tile/tile-scalar-and-immediate/arithmetic/TMAXS/tile-exec-tmaxs-unsigned-001.asl) — focused source evidence.

Operand preflight and rename/capacity checks precede result publication. The element loop reads only ExecutionMask-active payloads and copies the resolved zero/merge value otherwise.

**Reconciled shared schema rules.** For RowMajor sources, omitted LB2 derives physical `Col` from `ValidCol`. Numeric forms validate active source words under the selected operation type. The backing type supplies storage geometry and width compatibility. The formal schema applies these rules before the operation loop.
