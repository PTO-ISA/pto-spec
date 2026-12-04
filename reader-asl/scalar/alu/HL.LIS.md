---
id: PTO-SCALAR-HL-LIS
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let immediate = SignExtend{PTO_XLEN}(simm32);
```

## Operation

```asl
Reg5[d] = immediate;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.LIS.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_lis_48_908853d6ef87`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedBits32`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `MaterializeLongSigned`

Decode extends the reassembled split immediate. The shared Scalar boundary covers decoding,
applicability, operand readiness and sequential retirement.
