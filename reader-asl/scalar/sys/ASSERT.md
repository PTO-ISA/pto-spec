---
id: PTO-SCALAR-ASSERT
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
if value == Zeros{PTO_XLEN} then
    RaiseTrap(Fault_Assert, TPC);
end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/ASSERT.asl) — accepted fields, placement, effects and catalog form `assert_32_f05d67874ae5`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ArchitectureAssert`.
- [fault-precision.asl](../../../asl/arch/memory-model/fault-precision.asl) — `SetFault`, `SetFaultWithCause`.
- [scalar-decode-assert-canonical-001](../../../tests/asl/scalar/sys/ASSERT/scalar-decode-assert-canonical-001.asl)
- [scalar-exec-assert-direct-001](../../../tests/asl/scalar/sys/ASSERT/scalar-exec-assert-direct-001.asl)

Common scalar decode and active SYS-body placement precede the fragment. The nonzero path advances TPC by 4 bytes. The zero path vectors without normal TPC advancement.

A zero source traps with number 52, cause zero and the current TPC as the argument. Any nonzero bit pattern retires normally. Both paths preserve the source selection and do not consume a T/U entry.
