---
id: PTO-SCALAR-CSEL
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let p = UInt(SrcP);
let m = UInt(SrcR);
let negate = SrcRType == '11';
```

## Operation

```asl
let predicate = Reg5[p];
let left = Reg5[n];
let right = Reg5[m];

let alternative = if negate then Zeros{PTO_XLEN} - right else right;
let result = if predicate == Zeros{PTO_XLEN} then alternative else left;
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/CSEL.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `csel_32_ba77cbad3c99`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedSelectRightModifier → DecodeSelectModifier`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ApplySelectModifier` → `ScalarConditionalSelect`

Read all three sources eagerly before any destination effect. An unavailable unselected
source still fails readiness. Raw 00, 01 and 10 select identity. Raw 11 selects modular
negation. Only an all-zero predicate selects the right value. The shared Scalar boundary
covers decoding, applicability, operand readiness and sequential retirement.
