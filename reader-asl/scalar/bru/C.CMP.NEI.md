---
id: PTO-SCALAR-C-CMP-NEI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

```asl
let d = 31;
let n = 24;
let immediate = SignExtend{PTO_XLEN}(simm5);
// Shared Scalar operand checks reject an unavailable T#1 with Fault_IllegalInstruction.
```

## Operation

```asl
let left = Reg5[n];
let condition = left != immediate;

let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/C.CMP.NEI.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `ExecuteCompare`, `ConditionHolds`
- [execution-context.asl](../../../asl/arch/programming-model/execution-context.asl) — `ReadTemporaryQueue`, `TemporaryQueueSourceAvailable`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ScalarImplicitSourceOperandsLegal`, `ReadReg5`, `WriteReg5`
- [addressing.asl](../../../asl/arch/system-registers/addressing.asl#L32) — reset backing value and validity
- [C.SLLI readiness AVS](../../../tests/asl/scalar/alu/C.SLLI/scalar-fault-c-slli-readiness-001.asl) — reference case for a checked implicit T#1 source
- [Canonical AVS witness](../../../tests/asl/scalar/bru/C.CMP.NEI/scalar-decode-c-cmp-nei-canonical-001.asl) and [execution AVS](../../../tests/asl/scalar/bru/C.CMP.NEI/scalar-exec-c-cmp-nei-direct-001.asl)

simm5 is sign-extended to XLEN. The comparison publishes a full XLEN zero or one through Reg5. The implicit source is T#1 and the destination pushes T after that source snapshot.

At the authoring baseline, raw 0x082c on an empty T queue skipped
implicit-source validation, read the zero backing word, pushed 0
and retired.

**Stage 2 architecture decision A.** After the shared bundle-body entry
boundary, check implicit T#1 availability before reading it, as for
C.SLLI and C.SRLI. An unavailable source raises `Fault_IllegalInstruction`
before the compare, T push or sequential retirement. Shared trap entry
preserves any bundle-body entry already performed.

At model commit `16e547753fcc0b1509b7b9619a4291579b969bf6`,
the shared Scalar legality check rejects unavailable implicit T#1 before
BRU dispatch. The decoded AVS verifies the queue, saved TPC, body-entry
state and trap target. The existing ready-source cases pass.
[Focused closure evidence](../../SCALAR_BLOCK_CLOSURE.md#compressed-comparisons)
[Stage 2 decision record](../../STAGE_2_SCALAR_CHAPTERS.md#confirmed-architecture-decision)
