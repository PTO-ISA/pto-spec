---
id: PTO-SCALAR-CMP-AND
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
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

let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/CMP.AND.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `ExecuteCompareLogical`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `DecodeCompareModifier`
- [ALU semantics](../../../asl/scalar/model/alu/semantics.asl) — `ModifyScalarOperand`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ScalarImplicitSourceOperandsLegal`, `ReadReg5`, `WriteReg5`
- [Canonical AVS witness](../../../tests/asl/scalar/bru/CMP.AND/scalar-decode-cmp-and-canonical-001.asl) and [execution AVS](../../../tests/asl/scalar/bru/CMP.AND/scalar-exec-cmp-and-direct-001.asl)

Right source is snapshotted before the left. Modifier 01 sign-extends the low word and 10 zero-extends it. 00 preserves the source and 11 complements the full word. Test the full bitwise combination for nonzero after reading the sources. The comparison publishes a full XLEN zero or one through Reg5.
