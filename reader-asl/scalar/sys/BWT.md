---
id: PTO-SCALAR-BWT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
```

## Operation

```asl
let value = Reg5[n];
ControlRequest = ExecutionControl_WaitTimeout;
ControlRequestOperand = value;
ArchitectureRequestEpoch = ArchitectureRequestEpoch + 1;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/BWT.asl) — accepted fields, placement, effects and catalog form `bwt_32_5a0fe4a8e61f`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ExecuteControlRequest`.
- [scalar-decode-bwt-canonical-001](../../../tests/asl/scalar/sys/BWT/scalar-decode-bwt-canonical-001.asl)
- [scalar-exec-bwt-direct-001](../../../tests/asl/scalar/sys/BWT/scalar-exec-bwt-direct-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 4 bytes.

Publish the WaitTimeout handoff and the exact source word, then retire without architectural blocking.
