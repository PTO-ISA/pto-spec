---
id: PTO-BLOCK-BSTART-GMOV
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

The matched opcode fixes the operation selector. Shared Decode checks the encoded DataType.

```asl
let type_code = DataType;
let descriptor = BlockDescriptor {
    operation_class = TileMemory, selector = 0x00D, data_type = type_code
};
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

OpenBlock(start, Standard, Fallthrough, next, next, next, TRUE, descriptor);
```

[GMOV](../../tile/memory-and-data-movement/pe-movement/GMOV.md) executes when the new block completes.

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/execution/BSTART.GMOV.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — DecodeBundleOperationDescriptor, CommandDecodedWord
- [descriptor-legality.asl](../../../asl/block/model/dispatch/descriptor-legality.asl) — BundleOperationDescriptorLegal
- [start.asl](../../../asl/block/model/dispatch/start.asl) — ExecuteDecodedBundleStartWithAcceptedApplicabilityRules
- [validation.asl](../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules
- [begin.asl](../../../asl/block/model/lifecycle/begin.asl) — BeginBundleAt
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — command_bundle_kind, command_bundle_operation_class, command_bundle_transfer and command_bundle_selector
- [validation.asl](../../../asl/block/model/commit/validation.asl) — ExecuteBundleTileOperationWithAcceptedApplicabilityRules call
- [GMOV.asl](../../../asl/tile/memory-and-data-movement/pe-movement/GMOV.asl) — deferred operation owner

Field and descriptor applicability checks precede the target-alignment check and any predecessor completion. An atomic drain can block completion; an incomplete non-Atomic predecessor remains active. A completed predecessor which selects another PC leaves the fetched start uninstalled. OpenBlock clears prior header state, initializes the fresh block and advances to its first header/body instruction. Exact carrier DataType codes are 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 18, 19, 20, 24, 25, 26, 27, 28. The generated BARG kind is Standard, distinct from the TileMemory descriptor class. The B.CATR DR check in CompleteBundleAtWithAcceptedApplicabilityRules uses the BARG kind, so DR=1 rejects this block before GMOV effects.
