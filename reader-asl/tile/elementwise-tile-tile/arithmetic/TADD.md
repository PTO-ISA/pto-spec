---
id: PTO-TILE-TADD
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.VEC selects TEPL Mode 0 Function 0 (0x000).
The operation type is one of FP64, FP32, FP16, BF16, TF32, HF32, E4M3, E5M2, S64, S32, S16, S8, U64, U32, U16, U8.
A terminating Local B.IOT binds the two ordered sources and a renamed destination.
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
let m = Bundle.local_source1;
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

The floating sum rounds once to the selected format under RNE.
E4M3 finite overflow returns canonical quiet NaN and contributes OF and NX.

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
            let x = Elem(left, row, col);
            let y = Elem(right, row, col);
            if fp then
                let (step, step_flags) = FPAdd(t, rounding, x, y, TileArithmetic);
                value = step;
                flags = flags OR step_flags;
            else
                value = x + y;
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
- [Mnemonic owner](../../../../asl/tile/elementwise-tile-tile/arithmetic/TADD.asl) — selector, closed forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — participation, readiness and retirement.
- [Tile execution](../../../../asl/block/model/dispatch/tile-execution.asl) — participation boundary, preflight and Local publication.
- [Bundle operand binding](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — resolved operation operands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — target sizing and writer effects.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — prepared-destination legality and value routes.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive destination policy.
- [Dimension rule](../../../../asl/block/model/schema/dimensions.asl) — effective LB values and decoded default geometry.
- [Closed bundle schema](../../../../asl/block/model/dispatch/tile-schema.asl) — SelectedBundleClosedBinarySchemaLegal.
- [Value execution](../../../../asl/tile/model/execution/elementwise.asl) — ExecuteTileBinary or ExecuteTileBinaryToValue → TileProfileBinary → TileProfileBinaryWithFlags.
- [Prepared-value legality](../../../../asl/tile/model/legality/destination-value.asl) — TileOperandsLegal_ExecuteTileBinaryToValue.
- [Numeric status](../../../../asl/arch/state/numeric-status.asl) — PTO-NUMERIC-STATUS-STICKY-001.
- [Floating arithmetic profile](../../../../asl/scalar/model/fsu/scalar-fp.asl) — ScalarFPBinaryProfile domain.
- [AVS tile-exec-tadd-dim-defaults-001](../../../../tests/asl/tile/elementwise-tile-tile/arithmetic/TADD/tile-exec-tadd-dim-defaults-001.asl) — focused source evidence.
- [AVS tile-fault-tadd-missing-lb0-001](../../../../tests/asl/tile/elementwise-tile-tile/arithmetic/TADD/tile-fault-tadd-missing-lb0-001.asl) — focused source evidence.
- [Narrow arithmetic AVS](../../../../tests/asl/tile/model/numeric/reference-conversion/tile-exec-narrow-arithmetic-001.asl) — typed result encodings and flags.

The shared binary execution path accumulates active-element flags and calls `RecordNumericStatusFlags` after the destination value is constructed. A fault before successful publication leaves the prior sticky status unchanged.
Operand preflight and rename/capacity checks precede result publication. The element loop reads only ExecutionMask-active payloads and copies the resolved zero/merge value otherwise.

**TILE-BINARY-STATUS.** The Tile–Tile value wrapper accumulates the flags returned by each active typed element step and ORs the aggregate into the architectural sticky numeric status after successful result construction. Inactive mask coordinates contribute no flags.

**TADD-FP-FORMATS.** Architecture decision 2A supplies
the TF32, HF32, E4M3 and E5M2 arithmetic profile. Compute in the selected
operation type and round the result once under RNE. E4M3 finite overflow
returns canonical quiet NaN with OF and NX.
[Stage 2 architecture decisions](../../../STAGE_2_TILE_ARITHMETIC_CONVERSION.md#confirmed-architecture-decisions)

The file named tile-fault-tadd-missing-lb0-001 binds a source with ValidCol=2. Omitted LB0 supplies one and therefore fails geometry in that fixture; the all-dimensions-omitted one-column success AVS checks the actual omission default.
