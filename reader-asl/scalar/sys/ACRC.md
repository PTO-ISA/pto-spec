---
id: PTO-SCALAR-ACRC
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let request = RST_Type;
```

## Operation

```asl
let source = CurrentACR();
let permitted = (source == 1 && (request == '0000' || request == '0010')) ||
                 (source >= 2 && UInt(request) <= 2);
if !permitted then
    IllegalInstruction();
    return;
end;

let target = if request == '0001' then 1 else 0;
let resume = TPC + 4;
SystemBlockTerminalPending = TRUE;
EnterServiceRequest(target, resume, ZeroExtend{24}(request));
ArchitectureRequestEpoch = ArchitectureRequestEpoch + 1;
ControlRequestOperand[3:0] = request;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/ACRC.asl) — accepted fields, placement, effects and catalog form `acrc_32_a9c0e33f9904`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ScalarOperationApplicable`, `ArchitectureCloseRequest`.
- [access-control.asl](../../../asl/arch/system-registers/access-control.asl) — `ServiceRequestPermitted`, `ServiceRequestTarget`.
- [fault-precision.asl](../../../asl/arch/memory-model/fault-precision.asl) — `RaiseServiceRequest`.
- [Decision history](../../../docs/status/decisions/ADR-GOV-0012-remove-reference-and-target-profile-concept.md) — removal of the opt-in profile referenced by the old Standard/request-1 comment.
- [control-state.asl](../../../asl/block/model/state/control-state.asl) — terminal marker.
- [scalar-decode-acrc-canonical-001](../../../tests/asl/scalar/sys/ACRC/scalar-decode-acrc-canonical-001.asl)
- [scalar-exec-acrc-direct-001](../../../tests/asl/scalar/sys/ACRC/scalar-exec-acrc-direct-001.asl)
- [scalar-fault-acrc-place-001](../../../tests/asl/scalar/sys/ACRC/scalar-fault-acrc-place-001.asl)

Common scalar decode and active SYS-body placement precede the fragment. The trap enters its vector without normal TPC advancement.

The permitted request routes to ACR1 only for request 1 and to ACR0 for requests 0 and 2. ACR0 cannot issue ACRC. The terminal marker is saved with the trapped SYS body. Trap 6 saves the faulting TPC as argument and TPC + 4 as recovery TPC, and vectors without ordinary scalar retirement. Updating the low request nibble preserves the remaining control-operand bits. After recovery the terminal marker restricts the block to BSTOP or the next BSTART. The comment in `ScalarOperationApplicable` about a Standard/request-1 exception has no executable path. The accepted owner, decoded dispatch and placement AVS specify SYS only.
