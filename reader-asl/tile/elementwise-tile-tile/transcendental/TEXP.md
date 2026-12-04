---
id: PTO-TILE-TEXP
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.SFU selects TEPL Mode 0 Function 18 (0x012).
One terminating Local B.IOT binds a persistent floating source and a renamed same-type destination.
The operation admits FP64, FP32, FP16, BF16, TF32, HF32, E4M3 and E5M2.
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
let rounding = RNE;
```

## Operation

The Tile exponential profile evaluates the finite kernel and encodes the
result under RNE. E4M3 finite overflow returns canonical quiet NaN and
contributes OF and NX.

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
            let (step, step_flags) = FPExp(t, rounding, x, TileSFU);
            value = step;
            flags = flags OR step_flags;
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
- [Mnemonic owner](../../../../asl/tile/elementwise-tile-tile/transcendental/TEXP.asl) — selector, closed forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — participation, readiness and retirement.
- [Tile execution](../../../../asl/block/model/dispatch/tile-execution.asl) — participation boundary, preflight and Local publication.
- [Bundle operand binding](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — resolved operation operands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — target sizing and writer effects.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — prepared-destination legality and value routes.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive destination policy.
- [Dimension rule](../../../../asl/block/model/schema/dimensions.asl) — effective LB values and decoded default geometry.
- [SFU operand contract](../../../../asl/tile/model/legality/operand-schema.asl) — TileOperandsLegal_ExecuteTileUnary and TileUnaryUsesSFUElementwiseContract.
- [Value execution](../../../../asl/tile/model/execution/unary.asl) — ExecuteTileUnaryToValue → TileSFUUnarySpecialValue or TileProfileUnary.
- [Finite floating reference](../../../../asl/tile/model/numeric/reference-conversion.asl) — ReferenceTileUnaryFinite.
- [Numeric status](../../../../asl/arch/state/numeric-status.asl) — PTO-NUMERIC-STATUS-STICKY-001.
- [Type-domain predicates](../../../../asl/tile/model/legality/dtype-layout.asl) — TileF3DataTypeSupported and TileFloatingElementwiseDataTypeSupported.
- [AVS tile-exec-texp-fp64-002](../../../../tests/asl/tile/elementwise-tile-tile/transcendental/TEXP/tile-exec-texp-fp64-002.asl) — focused source evidence.
- [Narrow arithmetic AVS](../../../../tests/asl/tile/model/numeric/reference-conversion/tile-exec-narrow-arithmetic-001.asl) — typed result encodings and flags.

Type, layout, active-source encoding and capacity are validated before element value evaluation. The numeric primitive applies the fixed RNE reference and the operation’s zero, infinity, NaN and invalid rules. Only active coordinates contribute flags.

**TEXP-FP-FORMATS.** Architecture decision 2A extends the existing Tile
finite exponential algorithm to TF32, HF32, E4M3 and E5M2. The selected
format encodes the result under RNE, contributing its numeric flags.
[Stage 2 architecture decisions](../../../STAGE_2_TILE_ARITHMETIC_CONVERSION.md#confirmed-architecture-decisions)
