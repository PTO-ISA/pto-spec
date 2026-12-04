---
id: PTO-SCALAR-MADD
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let a = UInt(SrcD);
let n = UInt(SrcL);
let m = UInt(SrcR);
```

## Operation

```asl
let addend = Reg5[a];
let left = Reg5[n];
let right = Reg5[m];

let product = UInt(left) * UInt(right);
let result = ToWord(product + UInt(addend));

Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/MADD.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `madd_32_6208e8e59303`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarMultiplyAdd`, `MultiplyWord`

Retain the low XLEN bits of the product plus addend. The retained bits are independent of
the operands’ signed interpretation. All sources are read before publication. The shared
Scalar boundary covers decoding, applicability, operand readiness and sequential retirement.
