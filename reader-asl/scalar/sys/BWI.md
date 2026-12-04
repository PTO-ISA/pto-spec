---
id: PTO-SCALAR-BWI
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
ControlRequest = ExecutionControl_WaitInterrupt;
ControlRequestOperand = value;
ArchitectureRequestEpoch = ArchitectureRequestEpoch + 1;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/BWI.asl) — accepted fields, placement, effects and catalog form `bwi_32_d9a0905cb31b`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ExecuteControlRequest`.
- [scalar-decode-bwi-canonical-001](../../../tests/asl/scalar/sys/BWI/scalar-decode-bwi-canonical-001.asl)
- [scalar-exec-bwi-direct-001](../../../tests/asl/scalar/sys/BWI/scalar-exec-bwi-direct-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 4 bytes.

Publish the WaitInterrupt handoff and the exact source word, then retire without architectural blocking.
