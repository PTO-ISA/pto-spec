---
id: PTO-SCALAR-C-ADDI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
let immediate = SignExtend{PTO_XLEN}(simm5);
let d = 31;
```

## Operation

```asl
let left = Reg5[n];

let result : bits(PTO_XLEN) = left + immediate;
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/C.ADDI.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `c_addi_16_3050744f2322`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedWord`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarBinary`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `WriteCompressedTResult`

The signed five-bit immediate is added modulo XLEN. The fixed T push follows the source
read. The shared Scalar boundary covers decoding, applicability, operand readiness and
sequential retirement.
