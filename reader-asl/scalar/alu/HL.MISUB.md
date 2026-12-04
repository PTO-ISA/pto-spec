---
id: PTO-SCALAR-HL-MISUB
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
let immediate = UInt(uimm19);
```

## Operation

```asl
let left = Reg5[n];
let right = Reg5[m];

let product = ToWord(UInt(right) * immediate);
let result : bits(PTO_XLEN) = left - product;

Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.MISUB.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_misub_48_e9e4c7b23479`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedBits19`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarMultiplyImmediateAdd` → `MultiplyWord`

An unsigned 19-bit multiplier scales the right source. The left source supplies the minuend
or addend. The intermediate and final operations retain their low XLEN bits. The shared
Scalar boundary covers decoding, applicability, operand readiness and sequential retirement.
