---
id: PTO-SCALAR-EBREAK
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let cause = ZeroExtend{24}(imm4);
```

## Operation

```asl
RaiseTrap(Fault_SoftwareBreakpoint, TPC, cause);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/EBREAK.asl) — accepted fields, placement, effects and catalog form `ebreak_32_4f122d1e6be3`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `SoftwareBreakpoint`.
- [fault-precision.asl](../../../asl/arch/memory-model/fault-precision.asl) — `SetFaultWithCause`.
- [scalar-decode-ebreak-canonical-001](../../../tests/asl/scalar/sys/EBREAK/scalar-decode-ebreak-canonical-001.asl)
- [scalar-exec-ebreak-direct-001](../../../tests/asl/scalar/sys/EBREAK/scalar-exec-ebreak-direct-001.asl)

Common scalar decode and active SYS-body placement precede the fragment. The trap enters its vector without normal TPC advancement.

Trap number 50 captures the zero-extended 4-bit tag as its 24-bit cause and the current TPC as its argument. The saved context retains the faulting instruction, and trap entry transfers to the selected ring and vector.
