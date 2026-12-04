---
id: PTO-TILE-TREMS
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.SFU selects TEPL Mode 1 Function 4 (0x024).
The operation type is one of FP64, FP32, FP16, BF16, S64, U64, S32, U32, S16, U16.
A terminating Local B.IOT binds one source and a renamed destination.
Optional B.IOR supplies a private absolute GPR per participating PE; omission
selects GPR0. The scalar is broadcast as low element-width raw bits.
Integer zero is checked after scalar normalization and rejects before effects
if any logical coordinate is active. All-inactive execution has no arithmetic effect.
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
let rounding = RNE;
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
                let (step, step_flags) = FPModulo(t, rounding, RTM, x, y);
                value = step;
                flags = flags OR step_flags;
            else
                let a = if signed then SInt(x) else UInt(x);
                let b = if signed then SInt(y) else UInt(y);
                let mag_a = if a < 0 then -a else a;
                let mag_b = if b < 0 then -b else b;
                let mag_q = mag_a DIVRM mag_b;
                let q = if (a < 0) != (b < 0) then -mag_q else mag_q;
                let truncated_remainder = a - q * b;
                let rem = if truncated_remainder != 0 &&
                    (truncated_remainder < 0) != (b < 0)
                    then truncated_remainder + b else truncated_remainder;
                value = Zeros{w} + rem;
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
- [Mnemonic owner](../../../../asl/tile/tile-scalar-and-immediate/arithmetic/TREMS.asl) — selector, closed forms and accepted contract.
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
- [Floating modulo lowering](../../../../asl/tile/model/numeric/reference-conversion.asl) — ReferenceTileFloatingModulo.
- [AVS tile-exec-trems-signed-001](../../../../tests/asl/tile/tile-scalar-and-immediate/arithmetic/TREMS/tile-exec-trems-signed-001.asl) — focused integer evidence.
- [Floating modulo AVS](../../../../tests/asl/tile/tile-scalar-and-immediate/arithmetic/TREMS/tile-exec-trems-floating-profile-002.asl) — both operand forms’ values and flags.

Operand preflight and rename/capacity checks precede result publication. The element loop reads only ExecutionMask-active payloads and copies the resolved zero/merge value otherwise.

The prepared and decoded checks reject an integer zero divisor only when an
ExecutionMask coordinate is active. RowMajor physical Col defaults to
ValidCol when LB2 is omitted. Active operands are validated in the selected
operation type. TREM and TREMS share the floating floor-modulo profile,
including exceptional encodings and numeric flags.
