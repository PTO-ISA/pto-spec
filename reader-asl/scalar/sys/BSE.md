---
id: PTO-SCALAR-BSE
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
```

## Operation

```asl
let control = Reg5[n];
if !MessageBufferEnabled() then
    ControlRequest = ExecutionControl_SendEvent;
    ControlRequestOperand = control;
    ArchitectureRequestEpoch = ArchitectureRequestEpoch + 1;
    return;
end;

if !MessageBufferSendPermitted() then
    return;
end;
let (replayed, receipt) = MessageBufferSendReceipt();
if replayed then
    ReportMessageBufferReplay(receipt, control);
    return;
end;

let destination = control[31:0];
let count = UInt(control[35:32]);
if control[63:36] != Zeros{28} || count > 10 then
    SetMessageBufferTXResult(MessageBufferResult_BadCommand);
    return;
end;

// Successful admission snapshots the first count staged words and
// publishes one packet with a fresh transport identity.
let result = AdmitMessagePacket(control, destination, count);
SetMessageBufferTXResult(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/BSE.asl) — accepted fields, placement, effects and catalog form `bse_32_883b5167edbc`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ExecuteControlRequest`.
- [message-buffer.asl](../../../asl/arch/state/message-buffer.asl) — `MessageBufferEnabledForCurrentContext` and `MessageBufferOperationalAccessPermitted`.
- [message-buffer-send.asl](../../../asl/arch/state/message-buffer-send.asl) — `PTO-ARCH-MSGB-SEND-001`, `ExecuteMessageBufferSend`, `AdmitMessageBufferPacket`, receipt helpers, and `HSCBMatchingDone`.
- [hscb-dispatch.asl](../../../asl/arch/state/hscb-dispatch.asl) — `PTO-ARCH-HSCB-DISPATCH-001`.
- [scalar-decode-bse-canonical-001](../../../tests/asl/scalar/sys/BSE/scalar-decode-bse-canonical-001.asl)
- [scalar-exec-bse-direct-001](../../../tests/asl/scalar/sys/BSE/scalar-exec-bse-direct-001.asl)
- [scalar-state-bse-msgb-reject-and-backpressure-001](../../../tests/asl/scalar/sys/BSE/scalar-state-bse-msgb-reject-and-backpressure-001.asl)
- [arch-bound-hscb-done-reservation-001](../../../tests/asl/arch/state/hscb-dispatch/arch-bound-hscb-done-reservation-001.asl)

Common scalar decode and active SYS-body placement precede the fragment. A published request or a completed MSGB status advances TPC by 4 bytes. A preflight fault or a blocked attempt takes its own exit without normal TPC advancement.

An enabled bank belongs to the current Core/PE/thread/ACR, active kernel invocation and kernel-origin attempt. Shared MSGB preflight rejects atomic/far SYS blocks and parks before effects while older same-PE GM work can fault. The receipt is keyed by the dynamic occurrence (invocation, ACR, execution-domain token and TPC). Exact replay republishes the retained identity with DUPLICATE; changed control reports BAD_COMMAND. New admission validates destination and domain, checks draining, queue space and available receipt/transport/claim identities, and on success commits one staging snapshot, one identity and the receipt. The HSCB endpoint is 0xffffffff. Admission preserves the in-flight dispatch’s reserved receipt and transmit/receive identities for matching DONE, including the drain exception. Status failure allocates no identity and retires the scalar attempt. The transport performs no direct GM payload access or ordering.
