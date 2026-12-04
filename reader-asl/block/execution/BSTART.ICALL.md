---
id: PTO-BLOCK-BSTART-ICALL
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let return_displacement = LSL(ZeroExtend{PTO_XLEN}(uimm5), 1);
let descriptor = BlockDescriptor { operation_class = Control };
```

## Operation

```asl
let start = TPC;
let next = start + 4;
var target = next;
if !Block.active || (Block.kind != Standard && Block.kind != Floating) then
    RaiseTrap(Fault_BundleControl, start);
    return;
end;
target = BARG.bpcn;
let return_target = start + 2 + return_displacement;
if target[0] == '1' then
    InstructionPCFault(target);
    return;
end;
if Block.active then
    if !CommitBlock(start) then return; end;
    if TPC != start then return; end;
end;

// OpenBlock also publishes return_target to ReturnAddress and GPR[10].
OpenBlock(start, Standard, IndirectCall, target, next, return_target, TRUE, descriptor);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/execution/BSTART.ICALL.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — DecodeBundleOperationDescriptor, CommandDecodedWord
- [descriptor-legality.asl](../../../asl/block/model/dispatch/descriptor-legality.asl) — BundleOperationDescriptorLegal
- [start.asl](../../../asl/block/model/dispatch/start.asl) — ExecuteDecodedBundleStartWithAcceptedApplicabilityRules
- [validation.asl](../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules
- [begin.asl](../../../asl/block/model/lifecycle/begin.asl) — BeginBundleAt
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — command_bundle_kind, command_bundle_operation_class, command_bundle_transfer and command_bundle_selector

Field and descriptor applicability checks precede the target-alignment check and any predecessor completion. An atomic drain can block completion; an incomplete non-Atomic predecessor remains active. A completed predecessor which selects another PC leaves the fetched start uninstalled. OpenBlock clears prior header state, initializes the fresh block and advances to its first header/body instruction. IND availability and the old BPCN snapshot precede commit. The return address is independent of the call target. uimm5 is measured from the embedded halfword at start+2.
