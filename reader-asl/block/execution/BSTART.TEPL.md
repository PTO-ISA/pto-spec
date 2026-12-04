---
id: PTO-BLOCK-BSTART-TEPL
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

Mode and Function identify an assigned VEC or SFU operation. The shared descriptor check rejects unassigned selectors and reserved DataType codes.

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

OpenBlock(start, TileElement, Fallthrough, next, next, next, TRUE, descriptor);
```

The selected Tile operation executes when the new block completes.

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/execution/BSTART.TEPL.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — DecodeBundleOperationDescriptor, CommandDecodedWord
- [descriptor-legality.asl](../../../asl/block/model/dispatch/descriptor-legality.asl) — BundleOperationDescriptorLegal
- [start.asl](../../../asl/block/model/dispatch/start.asl) — ExecuteDecodedBundleStartWithAcceptedApplicabilityRules
- [validation.asl](../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules
- [begin.asl](../../../asl/block/model/lifecycle/begin.asl) — BeginBundleAt
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — command_bundle_kind, command_bundle_operation_class, command_bundle_transfer and command_bundle_selector
- [BSTART.TEPL.asl](../../../asl/block/execution/BSTART.TEPL.asl) — BSTARTTEPLAliasAcceptsOperation and accepted carrier
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — TileTEPLAliasAcceptsOperation and TileEngineOfIndex

Field and descriptor applicability checks precede the target-alignment check and any predecessor completion. An atomic drain can block completion; an incomplete non-Atomic predecessor remains active. A completed predecessor which selects another PC leaves the fetched start uninstalled. OpenBlock clears prior header state, initializes the fresh block and advances to its first header/body instruction. Assigned selectors use one of the VEC and SFU engines. Unassigned selectors and non-concrete DataType codes reject. The specialized operation executes at the new block completion boundary.
