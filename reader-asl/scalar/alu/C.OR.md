---
id: PTO-SCALAR-C-OR
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
let m = UInt(SrcR);
let d = 31;
```

## Operation

```asl
let left = Reg5[n];
let right = Reg5[m];

let result : bits(PTO_XLEN) = left OR right;
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/C.OR.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `c_or_16_90864d13a661`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteDecodedCompressedBinary`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarBinary`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `WriteCompressedTResult`

Snapshot both XLEN sources before the fixed T push. Code 31 denotes the T destination. A
relative read preserves its entry. The shared Scalar boundary covers decoding,
applicability, operand readiness and sequential retirement.
