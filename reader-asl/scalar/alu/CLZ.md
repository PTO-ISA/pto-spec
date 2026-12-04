---
id: PTO-SCALAR-CLZ
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let width = UInt(imml) + 1;
let offset = UInt(imms);
```

## Operation

```asl
let value = Reg5[n];

var field : bits(PTO_XLEN) = Zeros{PTO_XLEN};
for i = 0 to width - 1 do
    field[i] = value[(offset + i) MOD PTO_XLEN];
end;

var count : integer = 0;
var searching = TRUE;
for i = 0 to width - 1 do
    if searching && field[width - 1 - i] == '0' then
        count = count + 1;
    else
        searching = FALSE;
    end;
end;

Reg5[d] = ToWord(count);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/CLZ.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `clz_32_f890415c15b6`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedBitfieldWidth`, `ScalarDecodedUInt6`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `CountBitfield` → `ExtractBitfield` → `RotateRightWord`, `NaturalToWord`

Sources are snapshotted before publication. All field encodings are assigned. The width
spans 1 through 64. The field starts at the decoded offset and wraps through bit 63. An all-
zero field counts its width. The first one ends the count from the selected end of the
field. The shared Scalar boundary covers decoding, applicability, operand readiness and
sequential retirement.
