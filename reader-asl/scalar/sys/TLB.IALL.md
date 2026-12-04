---
id: PTO-SCALAR-TLB-IALL
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let operand = Zeros{PTO_XLEN};
```

## Operation

```asl
if CurrentACR() != 0 then
    IllegalInstruction();
    return;
end;

TLBEpoch = TLBEpoch + 1;
RecordMaintenance(Maintenance_TLB_IALL, operand);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/TLB.IALL.asl) — accepted fields, placement, effects and catalog form `tlb_iall_32_0fb421b85c88`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `MaintenanceAccessPermitted`, `ExecuteMaintenance` and, for virtual-address TLB forms, `IsCanonicalAddress48`.
- [execution-context.asl](../../../asl/arch/programming-model/execution-context.asl) — `PTO-STATE-ARCH-MAINTENANCE`.
- [access-control.asl](../../../asl/arch/system-registers/access-control.asl) — `CurrentACR`.
- [fault-precision.asl](../../../asl/arch/memory-model/fault-precision.asl) — `SetFault`.
- [scalar-decode-tlb-iall-canonical-001](../../../tests/asl/scalar/sys/TLB.IALL/scalar-decode-tlb-iall-canonical-001.asl)
- [scalar-exec-tlb-iall-direct-001](../../../tests/asl/scalar/sys/TLB.IALL/scalar-exec-tlb-iall-direct-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 4 bytes.

The scope is all translation entries. The maintenance record carries a zero XLEN operand. The operation is restricted to ACR0. The model exposes completion through exactly one epoch increment and the original operation/operand record. This path performs no ordinary load, store, or architectural cache-line data update.
