---
id: PTO-BLOCK-BSTART-SYS
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// The FALL form requires simm17 == 0.
let offset = simm17;
if offset != Zeros{17} then IllegalInstruction(); return; end;
let bytes = 4;
let descriptor = BlockDescriptor { operation_class = Control };
```

## Operation

```asl
let start = TPC;
let next = start + bytes;
if next[0] == '1' then
    InstructionPCFault(next);
    return;
end;
if Block.active then
    if !CommitBlock(start) then return; end;
    if TPC != start then return; end;
end;

OpenBlock(start, System, Fallthrough, Zeros{PTO_XLEN}, next, next, FALSE,
    descriptor);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/execution/BSTART.SYS.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — DecodeBundleOperationDescriptor, CommandDecodedWord
- [descriptor-legality.asl](../../../asl/block/model/dispatch/descriptor-legality.asl) — BundleOperationDescriptorLegal
- [start.asl](../../../asl/block/model/dispatch/start.asl) — ExecuteDecodedBundleStartWithAcceptedApplicabilityRules
- [validation.asl](../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules
- [begin.asl](../../../asl/block/model/lifecycle/begin.asl) — BeginBundleAt
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — command_bundle_kind, command_bundle_operation_class, command_bundle_transfer and command_bundle_selector

Field and descriptor applicability checks precede the target-alignment check and any predecessor completion. An atomic drain can block completion; an incomplete non-Atomic predecessor remains active. A completed predecessor which selects another PC leaves the fetched start uninstalled. OpenBlock clears prior header state, initializes the fresh block and advances to its first header/body instruction. BeginBundleAt sets SYS BPCN to zero and TAKEN to false regardless of the common initializer arguments. System retirement uses the sequential continuation. A terminal System request allows only another start or stop through the common command entry.
