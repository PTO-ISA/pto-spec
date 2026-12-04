---
id: PTO-BLOCK-BSTART-VEC
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

The canonical alias resolves an assigned VEC operation. The encoded
carrier is BSTART.TEPL. Bind the raw carrier fields below after checking the
selector is assigned to VEC.

```asl
let mode = Mode;
let selector = Mode :: Function;
let type_code = DataType;
let descriptor = TileElementDescriptor(mode, selector, type_code);
```

## Operation

```asl
let start = TPC;
let next = start + 4;
if next[0] == '1' then InstructionPCFault(next); return; end;
if Block.active then
    if !CommitBlock(start) then return; end;
    if TPC != start then return; end;
end;

OpenBlock(start, TileElement, Fallthrough, next, next, next, TRUE,
    descriptor);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/execution/BSTART.VEC.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated `CommandFormOperandsLegal`
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — `CommandHandler_ExecuteBundleStart`
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — `DecodeBundleOperationDescriptor`
- [start.asl](../../../asl/block/model/dispatch/start.asl) — `ExecuteDecodedBundleStartWithAcceptedApplicabilityRules`
- [validation.asl](../../../asl/block/model/commit/validation.asl) — `CompleteBundleAtWithAcceptedApplicabilityRules`
- [begin.asl](../../../asl/block/model/lifecycle/begin.asl) — `BeginBundleAt`

Selector, engine, type and descriptor checks precede the next-PC alignment check, which precedes predecessor completion. The successful predecessor must select this fetched instruction. The new header is a four-byte fallthrough Tile-element start with no branch-offset or return-offset operand. The selected VEC operation executes at the new block’s completion boundary.
