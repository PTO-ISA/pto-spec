---
id: PTO-SCALAR-C-SEXT-H
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
let d = 31;
```

## Operation

```asl
let value = Reg5[n];

let result = SignExtend{PTO_XLEN}(value[15:0]);
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/C.SEXT.H.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `c_sext_h_16_90cb7ea36bd3`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ExtendScalarValue`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `WriteCompressedTResult`

The low 16 bits supply the value. The rest of the result replicates the highest selected
bit. Snapshot the source before the fixed T push. The shared Scalar boundary covers
decoding, applicability, operand readiness and sequential retirement.
