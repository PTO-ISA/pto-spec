---
id: PTO-SCALAR-LUI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let immediate = SignExtend{PTO_XLEN}(imm20);
```

## Operation

```asl
let result = LSL(immediate, 12);
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/LUI.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `lui_32_982113b541d6`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedBits20`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `MaterializeLUI`

Decode extends the immediate. The 12-bit left shift fills the vacated low bits with zero and
discards any high overflow. The shared Scalar boundary covers decoding, applicability,
operand readiness and sequential retirement.
