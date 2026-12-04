---
id: PTO-SCALAR-REM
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

let result = ToWord(remainder);
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/REM.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `rem_32_0abbd6a3b865`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarDivideSigned`, `ScalarRemainderSigned`, `DivideWordUnsigned`

Read both operands before computing any result. Interpret the full XLEN operands as signed.
The magnitude quotient is truncated toward zero after restoring the sign. Signed minimum
divided by −1 wraps to signed minimum and has remainder zero. A zero divisor produces
quotient zero and remainder equal to the effective dividend. The shared Scalar boundary
covers decoding, applicability, operand readiness and sequential retirement.
