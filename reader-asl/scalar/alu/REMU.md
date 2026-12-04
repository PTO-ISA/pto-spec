---
id: PTO-SCALAR-REMU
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

let dividend = UInt(left);
let divisor = UInt(right);

let quotient = if divisor == 0 then 0 else dividend DIVRM divisor;

let remainder = dividend - quotient * divisor;

let result = ToWord(remainder);
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/REMU.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `remu_32_d7a5d1ebbbf5`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarDivideUnsigned`, `ScalarRemainderUnsigned`, `DivideWordUnsigned`

Read both operands before computing any result. Interpret the full XLEN operands as
unsigned. A zero divisor produces quotient zero and remainder equal to the effective
dividend. The shared Scalar boundary covers decoding, applicability, operand readiness and
sequential retirement.
