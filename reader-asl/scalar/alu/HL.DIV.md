---
id: PTO-SCALAR-HL-DIV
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

let dividend = SInt(left);
let divisor = SInt(right);

var quotient : integer = 0;
if divisor != 0 then
    let dividend_magnitude = if dividend < 0 then -dividend else dividend;
    let divisor_magnitude = if divisor < 0 then -divisor else divisor;
    let magnitude = dividend_magnitude DIVRM divisor_magnitude;
    quotient = if (dividend < 0) != (divisor < 0) then -magnitude else magnitude;
end;

let remainder = dividend - quotient * divisor;

let quotient_result = ToWord(quotient);
let remainder_result = ToWord(remainder);

Reg5[d0] = quotient_result;
Reg5[d1] = remainder_result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.DIV.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_div_48_e8ff1fc1cb98`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteScalarDividePair`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarDivideSigned`, `ScalarRemainderSigned`, `DivideWordUnsigned`

Read both operands before computing any result. Interpret the full XLEN operands as signed.
The magnitude quotient is truncated toward zero after restoring the sign. Signed minimum
divided by −1 wraps to signed minimum and has remainder zero. A zero divisor produces
quotient zero and remainder equal to the effective dividend. Publish quotient through
RegDst0 first and remainder through RegDst1 second. Both are computed before either write.
An alias retains the second GPR write or makes the second queue push newest. The shared
Scalar boundary covers decoding, applicability, operand readiness and sequential retirement.
