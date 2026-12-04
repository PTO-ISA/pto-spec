---
id: PTO-SCALAR-ISB
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// The fixed encoding has no operand.
```

## Operation

```asl
ReservationValid = FALSE;
InstructionCacheEpoch = InstructionCacheEpoch + 1;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/ISB.asl) — accepted fields, placement, effects and catalog form `fence_i_32_a321a2a186b1`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `FenceInstruction`.
- [scalar-decode-isb-canonical-001](../../../tests/asl/scalar/sys/ISB/scalar-decode-isb-canonical-001.asl)
- [scalar-exec-isb-direct-001](../../../tests/asl/scalar/sys/ISB/scalar-exec-isb-direct-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 4 bytes.

The reference has coherent instruction/data storage. Advancing the instruction-cache epoch establishes the modeled visibility point. ISB emits no data-memory event. The legacy `FENCE.I` spelling remains an assembler-input alias.
