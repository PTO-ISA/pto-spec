---
id: PTO-SCALAR-TLB-IAV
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
if CurrentACR() != 0 then
    IllegalInstruction();
    return;
end;
if operand != SignExtend{PTO_XLEN}(operand[47:0]) then
    RaiseTrap(Fault_DataPage, operand);
    return;
end;

TLBEpoch = TLBEpoch + 1;
RecordMaintenance(Maintenance_TLB_IAV, operand);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/TLB.IAV.asl) — accepted fields, placement, effects and catalog form `tlb_iav_32_95f4937d2917`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `MaintenanceAccessPermitted`, `ExecuteMaintenance` and, for virtual-address TLB forms, `IsCanonicalAddress48`.
- [execution-context.asl](../../../asl/arch/programming-model/execution-context.asl) — `PTO-STATE-ARCH-MAINTENANCE`.
- [access-control.asl](../../../asl/arch/system-registers/access-control.asl) — `CurrentACR`.
- [fault-precision.asl](../../../asl/arch/memory-model/fault-precision.asl) — `SetFault`.
- [scalar-decode-tlb-iav-canonical-001](../../../tests/asl/scalar/sys/TLB.IAV/scalar-decode-tlb-iav-canonical-001.asl)
- [scalar-exec-tlb-iav-direct-001](../../../tests/asl/scalar/sys/TLB.IAV/scalar-exec-tlb-iav-direct-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 4 bytes.

The scope is the supplied canonical 48-bit virtual address with ASID scope. The source selector and its readiness are checked by shared scalar dispatch. The operation applies ACR0 permission before testing the operand value. The model exposes completion through exactly one epoch increment and the original operation/operand record. This path performs no ordinary load, store, or architectural cache-line data update.
