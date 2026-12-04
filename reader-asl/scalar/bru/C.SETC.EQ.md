---
id: PTO-SCALAR-C-SETC-EQ
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// Shared preflight requires an active Conditional body with its condition unset.
let n = UInt(SrcL);
let m = UInt(SrcR);
```

## Operation

```asl
let left = Reg5[n];
let right = Reg5[m];
let condition = left == right;

SetCommitCondition(condition);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/C.SETC.EQ.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `ExecuteSetCommit`, `ConditionHolds`
- [SYS semantics](../../../asl/scalar/model/sys/semantics.asl) — `ScalarOperationApplicable`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ScalarImplicitSourceOperandsLegal`, `ReadReg5`, `WriteReg5`
- [Canonical AVS witness](../../../tests/asl/scalar/bru/C.SETC.EQ/scalar-decode-c-setc-eq-canonical-001.asl) and [execution AVS](../../../tests/asl/scalar/bru/C.SETC.EQ/scalar-exec-c-setc-eq-direct-001.asl)

Both encoded Reg5 sources are snapshotted in left-to-right order with no modifier. Pending body entry follows successful form decode. Applicability checks the active Conditional transfer and clear occurrence marker before explicit source readiness. The effect sets CommitArgument, BARG.TAKEN and the shared condition-present marker. An inapplicable or repeated setter raises Fault_BundleControl.
