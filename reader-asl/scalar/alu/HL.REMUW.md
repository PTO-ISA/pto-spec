---
id: PTO-SCALAR-HL-REMUW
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

let dividend = UInt(left[31:0]);
let divisor = UInt(right[31:0]);

let quotient = if divisor == 0 then 0 else dividend DIVRM divisor;

let remainder = dividend - quotient * divisor;

let remainder_result = SignExtend{PTO_XLEN}(ToWord(remainder)[31:0]);
let quotient_result = SignExtend{PTO_XLEN}(ToWord(quotient)[31:0]);

Reg5[d0] = remainder_result;
Reg5[d1] = quotient_result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.REMUW.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_remuw_48_26ea6e70f2fc`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteScalarRemainderPairW`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarDivideUnsignedW`, `ScalarRemainderUnsignedW`, `ScalarDivideUnsigned`, `ScalarRemainderUnsigned`, `DivideWordUnsigned`

Read both operands before computing any result. Interpret the low 32-bit operands as
unsigned. A zero divisor produces quotient zero and remainder equal to the effective
dividend. Each published result is truncated to 32 bits and sign-extended, including for
unsigned operands. Publish remainder through RegDst0 first and quotient through RegDst1
second. Both are computed before either write. An alias retains the second GPR write or
makes the second queue push newest. The shared Scalar boundary covers decoding,
applicability, operand readiness and sequential retirement.

The owner repeats the signed-minimum divided by −1 rule in its state
effects. Those signed values are outside this unsigned interpretation.
With only the dividend’s top bit set and an all-ones divisor, the unsigned
operation produces quotient zero and remainder equal to the dividend. See the [unsigned word-pair AVS](../../../tests/asl/scalar/alu/HL.REMUW/scalar-exec-hl-remuw-pair-001.asl).
