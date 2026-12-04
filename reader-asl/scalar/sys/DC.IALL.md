---
id: PTO-SCALAR-DC-IALL
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let operand = Zeros{PTO_XLEN};
```

## Operation

```asl
DataCacheEpoch = DataCacheEpoch + 1;
RecordMaintenance(Maintenance_DC_IALL, operand);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/DC.IALL.asl) — accepted fields, placement, effects and catalog form `dc_iall_32_3d61563dd077`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `MaintenanceAccessPermitted`, `ExecuteMaintenance` and, for virtual-address TLB forms, `IsCanonicalAddress48`.
- [execution-context.asl](../../../asl/arch/programming-model/execution-context.asl) — `PTO-STATE-ARCH-MAINTENANCE`.
- [scalar-decode-dc-iall-canonical-001](../../../tests/asl/scalar/sys/DC.IALL/scalar-decode-dc-iall-canonical-001.asl)
- [scalar-exec-dc-iall-direct-001](../../../tests/asl/scalar/sys/DC.IALL/scalar-exec-dc-iall-direct-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 4 bytes.

The scope is all data-cache entries. The maintenance record carries a zero XLEN operand. All ACRs can issue this local synchronous hint. The model exposes completion through exactly one epoch increment and the original operation/operand record. This path performs no ordinary load, store, or architectural cache-line data update.
