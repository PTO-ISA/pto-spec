---
id: PTO-SCALAR-SUB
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

let result : bits(PTO_XLEN) = left - shifted;
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/SUB.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `sub_32_af383d4a2b42`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteDecodedBinary`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedBinaryRightModifier → DecodeBinaryModifier`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ShiftModifiedScalar` → `ModifyScalarOperand`, `ScalarBinary`

Both sources precede publication. Raw 00/01 extend the low source word with sign/zero, 10
applies modular negation, and 11 is identity and the default suffix. Shift zero is identity.
The result is fixed-width XLEN. The shared Scalar boundary covers decoding, applicability,
operand readiness and sequential retirement.
