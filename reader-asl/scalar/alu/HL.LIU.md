---
id: PTO-SCALAR-HL-LIU
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let immediate = ZeroExtend{PTO_XLEN}(uimm32);
```

## Operation

```asl
Reg5[d] = immediate;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.LIU.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_liu_48_9dd207ce3aea`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedBits32`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `MaterializeLongUnsigned`

Decode extends the reassembled split immediate. The shared Scalar boundary covers decoding,
applicability, operand readiness and sequential retirement.
