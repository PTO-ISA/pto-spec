---
id: PTO-SCALAR-ADDW
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
let modifier = SrcRType;
let shift = UInt(shamt);
```

## Operation

```asl
let left = Reg5[n];
let right = Reg5[m];

var operand : bits(PTO_XLEN);
case modifier of
    when '00' => operand = SignExtend{PTO_XLEN}(right[31:0]);
    when '01' => operand = ZeroExtend{PTO_XLEN}(right[31:0]);
    when '10' => operand = Zeros{PTO_XLEN} - right;
    when '11' => operand = right;
end;
let shifted = LSL(operand, shift);

let result : bits(32) = left[31:0] + shifted[31:0];
Reg5[d] = SignExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/ADDW.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteDecodedBinary`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `DecodeBinaryModifier`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ShiftModifiedScalar → ModifyScalarOperand` and `ScalarBinaryW`

Both sources are snapshotted before publication. The four selectors are assigned in displayed order; an omitted suffix encodes 11 and shift zero is identity. The low-word addition wraps at 32 bits and is sign-extended. Common Reg5 and sequential retirement apply.
