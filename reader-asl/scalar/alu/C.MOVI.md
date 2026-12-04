---
id: PTO-SCALAR-C-MOVI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let immediate = SignExtend{PTO_XLEN}(simm5);
// Shared decode excludes RegDst 10, which selects C.SETRET.
```

## Operation

```asl
Reg5[d] = immediate;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/C.MOVI.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `c_movi_16_2c84faf1bc72`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedWord`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `MoveScalarValue`

Decode extends the immediate. The general GPR range in the owner applies after
the C.MOVI form excludes destination 10. That pattern selects C.SETRET and
updates the retained return address as well as GPR10. The shared Scalar boundary covers decoding, applicability,
operand readiness and sequential retirement.
