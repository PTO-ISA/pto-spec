---
id: PTO-SCALAR-HL-DIVU
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d0 = UInt(RegDst0);
let d1 = UInt(RegDst1);
let n = UInt(SrcL);
let m = UInt(SrcR);
```

## Operation

```asl
let left = Reg5[n];
let right = Reg5[m];

let dividend = UInt(left);
let divisor = UInt(right);

let quotient = if divisor == 0 then 0 else dividend DIVRM divisor;

let remainder = dividend - quotient * divisor;

let quotient_result = ToWord(quotient);
let remainder_result = ToWord(remainder);

Reg5[d0] = quotient_result;
Reg5[d1] = remainder_result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.DIVU.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_divu_48_597acda29e08`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteScalarDividePair`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarDivideUnsigned`, `ScalarRemainderUnsigned`, `DivideWordUnsigned`

Read both operands before computing any result. Interpret the full XLEN operands as
unsigned. A zero divisor produces quotient zero and remainder equal to the effective
dividend. Publish quotient through RegDst0 first and remainder through RegDst1 second. Both
are computed before either write. An alias retains the second GPR write or makes the second
queue push newest. The shared Scalar boundary covers decoding, applicability, operand
readiness and sequential retirement.

The owner repeats the signed-minimum divided by −1 rule in its state
effects. Those signed values are outside this unsigned interpretation.
With only the dividend’s top bit set and an all-ones divisor, the unsigned
operation produces quotient zero and remainder equal to the dividend.
