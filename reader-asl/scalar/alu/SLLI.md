---
id: PTO-SCALAR-SLLI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let shift = UInt(shamt);
```

## Operation

```asl
let left = Reg5[n];

let result = LSL(left, shift);
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/SLLI.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `slli_32_b43ca2454e3a`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteDecodedShiftImmediate`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedWord`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarBinary`

The six-bit encoded shift gives the shift amount. The shift acts on the full XLEN source.
Shift zero preserves the selected bits. The shared Scalar boundary covers decoding,
applicability, operand readiness and sequential retirement.
