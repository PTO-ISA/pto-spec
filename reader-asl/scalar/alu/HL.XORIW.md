---
id: PTO-SCALAR-HL-XORIW
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let immediate = SignExtend{PTO_XLEN}(simm24);
```

## Operation

```asl
let left = Reg5[n];

let result : bits(32) = left[31:0] XOR immediate[31:0];
Reg5[d] = SignExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.XORIW.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_xoriw_48_9a3edbd09746`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteDecodedImmediateBinary`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedWord`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarBinaryW`

Decode sign-extends the reassembled 24-bit immediate. The source is read before the
destination effect. The low 32-bit operation is sign-extended to XLEN. The shared Scalar
boundary covers decoding, applicability, operand readiness and sequential retirement.
