---
id: PTO-SCALAR-BWE
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
```

## Operation

The scalar request retires without blocking. An enabled HSCB worker
records whether its message queue is empty.

```asl
let value = Reg5[n];
ControlRequest = ExecutionControl_WaitEvent;
ControlRequestOperand = value;
ArchitectureRequestEpoch = ArchitectureRequestEpoch + 1;

if HSCBEnabled() && MessageBufferEnabled() then
    WorkerWaiting = !CurrentWorkerHasMessage();
end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/BWE.asl) — accepted fields, placement, effects and catalog form `bwe_32_e5a5240bdf9b`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ExecuteControlRequest`.
- [hscb-dispatch.asl](../../../asl/arch/state/hscb-dispatch.asl) — `PTO-ARCH-HSCB-DISPATCH-001`, `HSCBObserveWaitEvent`.
- [message-buffer.asl](../../../asl/arch/state/message-buffer.asl) — `MessageBufferEnabledForCurrentContext`.
- [message-buffer-send.asl](../../../asl/arch/state/message-buffer-send.asl) — `AdmitMessageBufferPacket`.
- [scalar-decode-bwe-canonical-001](../../../tests/asl/scalar/sys/BWE/scalar-decode-bwe-canonical-001.asl)
- [scalar-exec-bwe-direct-001](../../../tests/asl/scalar/sys/BWE/scalar-exec-bwe-direct-001.asl)
- [arch-state-hscb-wait-event-race-001](../../../tests/asl/arch/state/hscb-dispatch/arch-state-hscb-wait-event-race-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 4 bytes.

Publish the WaitEvent handoff and the exact source word, then retire without architectural blocking. The issuing worker platform bank observes the publication only when the HSCB service and current message bank are enabled. A populated queue keeps the worker eligible. A later admitted packet clears the waiting observation. The observation never blocks BWE or establishes completion of outstanding work.
