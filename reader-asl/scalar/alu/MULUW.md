---
id: PTO-SCALAR-MULUW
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

let product = UInt(left[31:0]) * UInt(right[31:0]);
let result = ToWord(product);

Reg5[d] = SignExtend{PTO_XLEN}(result[31:0]);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/MULUW.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `muluw_32_8f52b3d45e53`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarMultiplyW`, `MultiplyWord`

Retain the low 32-bit bits of the product. The retained bits are independent of the
operands’ signed interpretation. The retained low word sign-extends to XLEN. All sources are
read before publication. The shared Scalar boundary covers decoding, applicability, operand
readiness and sequential retirement.
