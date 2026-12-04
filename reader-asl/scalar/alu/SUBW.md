---
id: PTO-SCALAR-SUBW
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

let result : bits(32) = left[31:0] - shifted[31:0];
Reg5[d] = SignExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/SUBW.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `subw_32_3a8d45653c98`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteDecodedBinary`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedBinaryRightModifier → DecodeBinaryModifier`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ShiftModifiedScalar` → `ModifyScalarOperand`, `ScalarBinaryW`
- [SUBW.asl](../../../asl/scalar/alu/SUBW.asl) — `SUBWResult`

Both sources precede publication. Raw 00/01 extend the low source word with sign/zero, 10
applies modular negation, and 11 is identity and the default suffix. Shift zero is identity.
The low 32-bit operation is sign-extended to XLEN. The shared Scalar boundary covers
decoding, applicability, operand readiness and sequential retirement.

The metadata says “subtract SrcL at 32-bit width.” The owning `SUBWResult`
passes SrcL as the left operand, matching dispatch and the independent
[AVS witness](../../../tests/asl/scalar/alu/SUBW/scalar-exec-subw-modifier-001.asl).
For SrcL=10, SrcR=3, raw modifier 10 and shift 1, SrcL minus the shifted
negated operand gives 16. Reversing the subtraction gives −16.
