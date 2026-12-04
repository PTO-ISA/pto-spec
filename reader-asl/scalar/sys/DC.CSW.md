---
id: PTO-SCALAR-DC-CSW
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
```

## Operation

```asl
let operand = Reg5[n];

DataCacheEpoch = DataCacheEpoch + 1;
RecordMaintenance(Maintenance_DC_CSW, operand);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/DC.CSW.asl) — accepted fields, placement, effects and catalog form `dc_csw_32_2719115a9246`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `MaintenanceAccessPermitted`, `ExecuteMaintenance` and, for virtual-address TLB forms, `IsCanonicalAddress48`.
- [execution-context.asl](../../../asl/arch/programming-model/execution-context.asl) — `PTO-STATE-ARCH-MAINTENANCE`.
- [scalar-decode-dc-csw-canonical-001](../../../tests/asl/scalar/sys/DC.CSW/scalar-decode-dc-csw-canonical-001.asl)
- [scalar-exec-dc-csw-direct-001](../../../tests/asl/scalar/sys/DC.CSW/scalar-exec-dc-csw-direct-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 4 bytes.

The scope is the supplied clean-by-set/way scope token. All ACRs can issue this local synchronous hint. The model exposes completion through exactly one epoch increment and the original operation/operand record. This path performs no ordinary load, store, or architectural cache-line data update.
