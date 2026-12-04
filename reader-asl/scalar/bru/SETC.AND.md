---
id: PTO-SCALAR-SETC-AND
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// Shared preflight requires an active Conditional body with its condition unset.
let n = UInt(SrcL);
let m = UInt(SrcR);
let modifier = SrcRType;
```

## Operation

```asl
let right = Reg5[m];
var operand = right;
if modifier == '01' then
    operand = SignExtend{PTO_XLEN}(right[31:0]);
elsif modifier == '10' then
    operand = ZeroExtend{PTO_XLEN}(right[31:0]);
elsif modifier == '11' then
    operand = NOT(right);
end;
let left = Reg5[n];
let combined = left AND operand;
let condition = combined != Zeros{PTO_XLEN};

SetCommitCondition(condition);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/SETC.AND.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `ExecuteSetCommitLogical`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `DecodeCompareModifier`
- [ALU semantics](../../../asl/scalar/model/alu/semantics.asl) — `ModifyScalarOperand`
- [SYS semantics](../../../asl/scalar/model/sys/semantics.asl) — `ScalarOperationApplicable`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ScalarImplicitSourceOperandsLegal`, `ReadReg5`, `WriteReg5`
- [Canonical AVS witness](../../../tests/asl/scalar/bru/SETC.AND/scalar-decode-setc-and-canonical-001.asl) and [execution AVS](../../../tests/asl/scalar/bru/SETC.AND/scalar-exec-setc-and-direct-001.asl)

Right source is snapshotted before the left. Modifier 01 sign-extends the low word and 10 zero-extends it. 00 preserves the source and 11 complements the full word. Test the full bitwise combination for nonzero after reading the sources. Pending body entry follows successful form decode. Applicability checks the active Conditional transfer and clear occurrence marker before explicit source readiness. The effect sets CommitArgument, BARG.TAKEN and the shared condition-present marker. An inapplicable or repeated setter raises Fault_BundleControl.
