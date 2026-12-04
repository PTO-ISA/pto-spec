---
id: PTO-SCALAR-HL-CCATW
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

var packed : bits(PTO_XLEN) = Zeros{PTO_XLEN};
packed[63:32] = left[31:0];
packed[31:0] = right[31:0];
let shifted = if shift < PTO_XLEN then LSR(packed, shift) else Zeros{PTO_XLEN};

let low = SignExtend{PTO_XLEN}(shifted[31:0]);
let high = SignExtend{PTO_XLEN}(shifted[63:32]);

Reg5[d0] = low;
Reg5[d1] = high;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.CCATW.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_ccatw_48_24a85ea4659c`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedUInt7`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ExecuteConcatenatePairW`
- [HL.CCATW.asl](../../../asl/scalar/alu/HL.CCATW.asl) — `HLCCATWLowResult`, `HLCCATWHighResult`

All seven shift bits are used. Shift zero leaves the concatenation unchanged. The 64-bit
concatenation takes the low word from each source. Each result half sign-extends to XLEN.
Shifts 64 through 127 produce two zero results. Both reads precede both writes. RegDst0
receives the low half first and RegDst1 receives the high half second, including for equal
destinations. The shared Scalar boundary covers decoding, applicability, operand readiness
and sequential retirement.
