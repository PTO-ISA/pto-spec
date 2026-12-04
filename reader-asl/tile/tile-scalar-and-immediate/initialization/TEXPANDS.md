---
id: PTO-TILE-TEXPANDS
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.VEC selects TEPL Mode 1 Function 27 (0x03B).
One terminating Local B.IOT supplies the renamed numeric destination. The
optional per-PE private B.IOR.RegSrc0 binds a GPR and defaults to GPR0.
The selected type is one of FP64, FP32, TF32, HF32, FP16, BF16, E4M3, E5M2, S64, S32, S16, S8, U64, U32, U16 and U8. The scalar low element-width
encoding supplies the fill value. There is no numeric Tile source.
A Local CUBE ExecutionMask can bind a predicate GPR through B.IOR or a
PredicateCELL source in the destination's B.IOT. It controls ZERO or MERGE.
B.DATR selects NORM/RowMajor by default, 29 for CUBE_M32, or 31 for CUBE_M16.
Local b64 is allowed in M32 using two CELLs per logical column.
Omitted LB0 and LB1 supply one. Omitted RowMajor LB2 supplies ValidCol.
RowMajor Rows follows capacity and physical Col. CUBE derives physical
Rows from layout and uses its capacity-derived or explicit-LB2 geometry.

```asl
let participate = Bundle.participating;
let d = Bundle.local_target;
let n = Bundle.scalar_reg;
let t = DecodeTileType(Bundle.data_type);
let w = TileElementBits(t);
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let mask = Bundle.execution_mask;
```

## Operation

Copy the low element-width scalar bits to active coordinates. A
noncanonical numeric encoding is copied bit-for-bit. The fill leaves
numeric status unchanged.

```asl
if !participate then return; end;

let raw = PEGPR[CurrentPE, n];
let scalar : bits(w) = raw[w-1:0];
var result = NewLocalTile(d);
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        let value = if Active(mask, row, col) then scalar else Inactive(mask, row, col);
        result = PutElem(result, row, col, value);
    end;
end;
PublishTile(d, Pad(result, pad));
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/tile-scalar-and-immediate/initialization/TEXPANDS.asl) — selector, applicable forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules.
- [Tile completion](../../../../asl/block/model/dispatch/tile-execution.asl) — ordinary Local route and writer-prepared route selection.
- [Bundle operands](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — BundleTileInstructionOperands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — ResolveBundleTileDestinationsForOperationAndWriterEffects.
- [Destination shape](../../../../asl/block/model/dispatch/destination-shape.asl) — resolved physical and logical result geometry.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — generated indexed-destination and writer-prepared value entries.
- [Effective dimensions](../../../../asl/block/model/schema/dimensions.asl) — shared omitted-dimension value.
- [Double-CELL storage](../../../../asl/tile/model/shape/cube-double-cell.asl) — PTO-CUBE-M32-B64-DOUBLE-CELL-001.
- [Closed scalar-fill schema](../../../../asl/block/model/dispatch/tile-scalar-schema.asl) — SelectedBundleClosedTEXPANDSSchemaLegal.
- [GPR binding](../../../../asl/block/model/dispatch/scalar-schema.asl) — BundleOperationGPRInputSelector.
- [Indexed scalar-fill legality](../../../../asl/tile/model/legality/reduction-and-expansion.asl) — TileOperandsLegal_ExecuteTileFillScalar.
- [Prepared scalar-fill legality](../../../../asl/tile/model/legality/destination-value.asl) — TileOperandsLegal_ExecuteTileFillScalarToValue.
- [Value execution](../../../../asl/tile/model/execution/elementwise.asl) — ExecuteTileFillScalarToValue.
- [ExecutionMask eligibility](../../../../asl/tile/model/execution/predicate-carriers.asl) — TileOperationExecutionMaskEligible.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive result policy.
- [AVS tile-exec-texpands-bundle-001](../../../../tests/asl/tile/tile-scalar-and-immediate/initialization/TEXPANDS/tile-exec-texpands-bundle-001.asl) — focused source evidence.
- [AVS tile-exec-texpands-lb2-default-001](../../../../tests/asl/tile/tile-scalar-and-immediate/initialization/TEXPANDS/tile-exec-texpands-lb2-default-001.asl) — focused source evidence.
- [AVS block-exec-range-operation-matrix-097](../../../../tests/asl/block/model/operands/subview-descriptor/block-exec-range-operation-matrix-097.asl) — focused source evidence.

Shared preflight precedes payload snapshots. The indexed and writer-prepared forms
compute the same logical value before publishing it, with the writer target
resolved by the permitted Local generation binding.

**TEXPANDS-SCALAR-ENCODING.** Architecture decision 3A treats the
low-width scalar as a raw carrier. The pinned closed schema and both
generated legality routes check descriptor, storage and type, and
the fill writes the low bits to active lanes. A participating TF32 fill
of 0x3f800001 therefore writes that exact encoding. Inactive lanes use
the common mask policy. The owner metadata's scalar-encoding preflight
wording is reconciled as binding and carrier selection. The fill has
no numeric-status update.
[Confirmed architecture decisions](../../../STAGE_2_TILE_REDUCTION_BROADCAST.md#confirmed-architecture-decisions)
