---
id: PTO-BLOCK-BSTART-STD
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

The matched opcode form supplies `MatchedTransfer` (FALL, DIRECT, COND, CALL, IND or RET). The signed field exists only in FALL, DIRECT, COND and CALL.

```asl
// Each transfer is fixed by the matched opcode form. FALL requires simm17 = 0.
let transfer = MatchedTransfer;
let displacement = if transfer == Direct || transfer == Conditional || transfer == Call
                   then LSL(SignExtend{PTO_XLEN}(simm17), 1) else Zeros{PTO_XLEN};
let descriptor = BlockDescriptor { operation_class = Control };
```

## Operation

```asl
let start = TPC;
let next = start + 4;
var target = next;
if transfer == Indirect then
    if !Block.active || (Block.kind != Standard && Block.kind != Floating) then
        RaiseTrap(Fault_BundleControl, start);
        return;
    end;
    target = BARG.bpcn;
elsif transfer == Return then
    target = ReturnAddress;
elsif transfer != Fallthrough then
    target = start + displacement;
end;
if target[0] == '1' then
    InstructionPCFault(target);
    return;
end;
if Block.active then
    if !CommitBlock(start) then return; end;
    if TPC != start then return; end;
end;

// CALL publishes next to ReturnAddress and GPR[10] inside OpenBlock.
OpenBlock(start, Standard, transfer, target, next, next, transfer != Conditional, descriptor);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/execution/BSTART.STD.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — DecodeBundleOperationDescriptor, CommandDecodedWord
- [descriptor-legality.asl](../../../asl/block/model/dispatch/descriptor-legality.asl) — BundleOperationDescriptorLegal
- [start.asl](../../../asl/block/model/dispatch/start.asl) — ExecuteDecodedBundleStartWithAcceptedApplicabilityRules
- [validation.asl](../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules
- [begin.asl](../../../asl/block/model/lifecycle/begin.asl) — BeginBundleAt
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — command_bundle_kind, command_bundle_operation_class, command_bundle_transfer and command_bundle_selector

Field and descriptor applicability checks precede the target-alignment check and any predecessor completion. An atomic drain can block completion; an incomplete non-Atomic predecessor remains active. A completed predecessor which selects another PC leaves the fetched start uninstalled. OpenBlock clears prior header state, initializes the fresh block and advances to its first header/body instruction. IND snapshots the retiring BARG.BPCN. RET snapshots the retained _ReturnAddress before predecessor completion. It is separate from the GPR array, and generic WriteGPR does not synchronize it.
- [execution-context.asl](../../../asl/arch/programming-model/execution-context.asl) — architectural program-control state and PTO-REQ-STATE-001
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — SetReturnAddress updates GPR 10 and the separate ReturnAddress
