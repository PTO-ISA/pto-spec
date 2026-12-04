---
id: PTO-SCALAR-C-ZEXT-W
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

let result = ZeroExtend{PTO_XLEN}(value[31:0]);
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/C.ZEXT.W.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `c_zext_w_16_e8bc051c7e8c`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ExtendScalarValue`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `WriteCompressedTResult`

The low 32 bits supply the value. The rest of the result is zero. Snapshot the source before
the fixed T push. The shared Scalar boundary covers decoding, applicability, operand
readiness and sequential retirement.
