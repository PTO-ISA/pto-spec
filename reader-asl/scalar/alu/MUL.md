---
id: PTO-SCALAR-MUL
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

let product = UInt(left) * UInt(right);
let result = ToWord(product);

Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/MUL.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `mul_32_9f2affd8efb8`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `MultiplyWord`

Retain the low XLEN bits of the product. The retained bits are independent of the operands’
signed interpretation. All sources are read before publication. The shared Scalar boundary
covers decoding, applicability, operand readiness and sequential retirement.
