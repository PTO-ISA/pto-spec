---
id: PTO-SCALAR-HL-CCAT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d0 = UInt(RegDst0);
let d1 = UInt(RegDst1);
let n = UInt(SrcL);
let m = UInt(SrcR);
let shift = UInt(shamt);
```

## Operation

```asl
let left = Reg5[n];
let right = Reg5[m];

var packed : bits(128) = Zeros{128};
packed[127:64] = left;
packed[63:0] = right;
let shifted = LSR(packed, shift);

let low = shifted[63:0];
let high = shifted[127:64];

Reg5[d0] = low;
Reg5[d1] = high;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.CCAT.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_ccat_48_a1200d8bf5ac`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedUInt7`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ExecuteConcatenatePair`
- [HL.CCAT.asl](../../../asl/scalar/alu/HL.CCAT.asl) — `HLCCATLowResult`, `HLCCATHighResult`

All seven shift bits are used. Shift zero leaves the concatenation unchanged. The full
sources form a 128-bit value. For shifts 64 through 127, the upper result is zero. Both
reads precede both writes. RegDst0 receives the low half first and RegDst1 receives the high
half second, including for equal destinations. The shared Scalar boundary covers decoding,
applicability, operand readiness and sequential retirement.
