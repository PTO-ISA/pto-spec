---
id: PTO-TILE-TCOLEXPAND
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.SFU selects TEPL Mode 2 Function 20 (0x054).
The ordinary Local B.IOT binds one broadcast source and
the renamed result. A CUBE predicate GPR ExecutionMask occupies B.IOR.
PredicateCELL occupies the second source of the terminating B.IOT.
B.DATR selects NORM/RowMajor by default, 29 for CUBE_M32, or 31 for CUBE_M16.
Local b64 is allowed in M32 using two CELLs per logical column.
Omitted LB0 and LB1 supply one. RowMajor physical Col defaults to ValidCol.
For CUBE, destination columns follow explicit LB2 or target capacity as applicable.
A distinct equal-width non-packed backing supplies raw carriers for the
selected operation view. COPY has no arithmetic encoding validation.
The broadcast source has matching ValidCol and at least one valid row.
Only logical row zero supplies values.
BSTART selects the source and result operation type from FP64, FP32, TF32, HF32, FP16, BF16, E4M3, E5M2, S64, S32, S16, S8, U64, U32, U16 and U8.
Without ExecutionMask the sources must have fully defined valid regions.
With ExecutionMask, mapped elements need definedness only when consumed
by an active output.

```asl
let participate = Bundle.participating;
let broadcast_source = Bundle.local_source0;
let d = Bundle.local_target;
let t = DecodeTileType(Bundle.data_type);
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let mask = Bundle.execution_mask;
```

## Operation

```asl
if !participate then return; end;

let broadcast = Tile[broadcast_source];
var result = NewLocalTile(d);
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        var value : ElemBits(t);
        if Active(mask, row, col) then
            value = Elem(broadcast, 0, col);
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
- [Mnemonic owner](../../../../asl/tile/reduce-and-expand/column-expansion/TCOLEXPAND.asl) — selector, applicable forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules.
- [Tile completion](../../../../asl/block/model/dispatch/tile-execution.asl) — ordinary Local route and writer-prepared route selection.
- [Bundle operands](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — BundleTileInstructionOperands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — ResolveBundleTileDestinationsForOperationAndWriterEffects.
- [Destination shape](../../../../asl/block/model/dispatch/destination-shape.asl) — resolved physical and logical result geometry.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — generated indexed-destination and writer-prepared value entries.
- [Effective dimensions](../../../../asl/block/model/schema/dimensions.asl) — shared omitted-dimension value.
- [Double-CELL storage](../../../../asl/tile/model/shape/cube-double-cell.asl) — PTO-CUBE-M32-B64-DOUBLE-CELL-001.
- [Closed expansion](../../../../asl/block/model/dispatch/expansion-schema.asl) — COPY, binary, and split-final PredicateCELL bindings.
- [Full-shape source](../../../../asl/block/model/dispatch/comparison-schema.asl) — SelectedBundleComparisonShapeMatches.
- [Broadcast legality](../../../../asl/tile/model/legality/reduction-and-expansion.asl) — TileExpansionBroadcastElementsLegalAs, TileExpansionBroadcastSelectorLegal and TileExpansionBroadcastNonzero.
- [Prepared legality](../../../../asl/tile/model/legality/destination-value.asl) — TileOperandsLegal_ExecuteTileExpandToValue.
- [Value execution](../../../../asl/tile/model/execution/expansion.asl) — ExecuteTileExpandToValue and PTO-TILE-MODEL-EXECUTION-MASK-EXPANSION-001.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive result policy.
- [AVS tile-exec-tcolexpand-copy-001](../../../../tests/asl/tile/reduce-and-expand/column-expansion/TCOLEXPAND/tile-exec-tcolexpand-copy-001.asl) — focused source evidence.
- [AVS tile-exec-mask-expand-001](../../../../tests/asl/tile/model/execution/expansion/tile-exec-mask-expand-001.asl) — focused source evidence.
- [AVS tile-exec-stage4-copy-001](../../../../tests/asl/tile/model/execution/expansion/tile-exec-stage4-copy-001.asl) — focused source evidence.

Shared preflight precedes payload snapshots. The indexed and writer-prepared forms
compute the same logical value before publishing it, with the writer target
resolved by the permitted Local generation binding.
