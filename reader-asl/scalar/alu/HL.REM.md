---
id: PTO-SCALAR-HL-REM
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

let remainder_result = ToWord(remainder);
let quotient_result = ToWord(quotient);

Reg5[d0] = remainder_result;
Reg5[d1] = quotient_result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.REM.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_rem_48_3c13e08615aa`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteScalarRemainderPair`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarDivideSigned`, `ScalarRemainderSigned`, `DivideWordUnsigned`

Read both operands before computing any result. Interpret the full XLEN operands as signed.
The magnitude quotient is truncated toward zero after restoring the sign. Signed minimum
divided by −1 wraps to signed minimum and has remainder zero. A zero divisor produces
quotient zero and remainder equal to the effective dividend. Publish remainder through
RegDst0 first and quotient through RegDst1 second. Both are computed before either write. An
alias retains the second GPR write or makes the second queue push newest. The shared Scalar
boundary covers decoding, applicability, operand readiness and sequential retirement.
