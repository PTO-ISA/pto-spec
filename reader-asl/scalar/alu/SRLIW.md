---
id: PTO-SCALAR-SRLIW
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

let result = LSR(left[31:0], shift);
Reg5[d] = SignExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/SRLIW.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `srliw_32_ef4aa650f46e`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteDecodedShiftImmediate`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedWord`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarBinaryW`

The five-bit encoded shift gives the shift amount. The shift acts on the low 32 bits and the
result sign-extends. Shift zero preserves the selected bits. The shared Scalar boundary
covers decoding, applicability, operand readiness and sequential retirement.
