---
id: PTO-SCALAR-HL-BFI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
let first = UInt(immr);
let last = UInt(imms);
```

## Operation

```asl
let base = Reg5[n];
let source = Reg5[m];

let width = ((last - first + PTO_XLEN) MOD PTO_XLEN) + 1;
var result = base;
for i = 0 to width - 1 do
    result[(first + i) MOD PTO_XLEN] = source[i];
end;

Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.BFI.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_bfi_48_8adfd476aacc`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedUInt6`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `InsertBitfield`

Sources are snapshotted before publication. All field encodings are assigned. Destination
endpoints are inclusive. A last endpoint below the first wraps around bit 63. Bits outside
the interval retain the base value. The shared Scalar boundary covers decoding,
applicability, operand readiness and sequential retirement.
