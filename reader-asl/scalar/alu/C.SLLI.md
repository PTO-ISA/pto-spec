---
id: PTO-SCALAR-C-SLLI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = 24;
let d = 31;
let shift = UInt(uimm5);
```

## Operation

```asl
let value = Reg5[n];

let result = LSL(value, shift);
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/C.SLLI.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `c_slli_16_958a14dc4058`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarImplicitSourceOperandsLegal`, `ReadReg5`, `WriteCompressedTResult`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedWord`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarBinary`

Selector 24 reads the old T#1 after its implicit readiness check. The fixed destination
pushes the XLEN result to T after the read. The complete unsigned five-bit amount is used.
The shared Scalar boundary covers decoding, applicability, operand readiness and sequential
retirement.
