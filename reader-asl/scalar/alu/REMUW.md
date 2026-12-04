---
id: PTO-SCALAR-REMUW
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
```

## Operation

```asl
let left = Reg5[n];
let right = Reg5[m];

let dividend = UInt(left[31:0]);
let divisor = UInt(right[31:0]);

let quotient = if divisor == 0 then 0 else dividend DIVRM divisor;

let remainder = dividend - quotient * divisor;

let result = SignExtend{PTO_XLEN}(ToWord(remainder)[31:0]);
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/REMUW.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `remuw_32_f10ade2f5ccb`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarDivideUnsignedW`, `ScalarRemainderUnsignedW`, `ScalarDivideUnsigned`, `ScalarRemainderUnsigned`, `DivideWordUnsigned`

Read both operands before computing any result. Interpret the low 32-bit operands as
unsigned. A zero divisor produces quotient zero and remainder equal to the effective
dividend. Each published result is truncated to 32 bits and sign-extended, including for
unsigned operands. The shared Scalar boundary covers decoding, applicability, operand
readiness and sequential retirement.
