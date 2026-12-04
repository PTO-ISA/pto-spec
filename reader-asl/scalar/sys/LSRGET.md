---
id: PTO-SCALAR-LSRGET
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let id = LSR_ID;
let d = UInt(RegDst);
```

## Operation

```asl
if !BARGWordApplicable(id) then
    RaiseTrap(Fault_BundleControl, TPC);
    return;
end;

let value = BARGWord[id];
Reg5[d] = value;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/LSRGET.asl) — accepted fields, placement, effects and catalog form `lsrget_32_448b17d7c20a`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ScalarOperationApplicable`, `ExecuteLocalStateRegisterGet`.
- [barg.asl](../../../asl/block/model/state/barg.asl) — `CurrentBARGWordApplicable`, `ReadCurrentBARGWord`, `PackCurrentBARGControlWord`.
- [scalar-decode-lsrget-canonical-001](../../../tests/asl/scalar/sys/LSRGET/scalar-decode-lsrget-canonical-001.asl)
- [scalar-exec-lsrget-direct-001](../../../tests/asl/scalar/sys/LSRGET/scalar-exec-lsrget-direct-001.asl)
- [scalar-exec-lsrget-control-001](../../../tests/asl/scalar/sys/LSRGET/scalar-exec-lsrget-control-001.asl)
- [scalar-fault-lsrget-applicable-001](../../../tests/asl/scalar/sys/LSRGET/scalar-fault-lsrget-applicable-001.asl)

Common scalar dispatch requires an active body, including a non-SYS block where the selected word applies. Success advances TPC by 4 bytes.

ID 0 reads BPC. ID 1 reads BPCN only in Standard or Floating bodies. ID 2 reads the packed control word: bits 3:0 hold block kind, bits 6:4 hold transfer and bit 7 holds TAKEN for kinds with BPCN, and bits 8–12 hold atomic, acquire, release, far and dimension-reduction, respectively. Higher bits are zero. IDs 3–4095 and unavailable BPCN raise the block-control trap before destination publication.
