---
id: PTO-SCALAR-REV
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let width = UInt(imml) + 1;
let offset = UInt(immr);
```

## Operation

```asl
let value = Reg5[n];

var result : bits(PTO_XLEN) = Zeros{PTO_XLEN};
if width MOD 8 == 0 then
    let bytes = width DIV 8;
    for byte_index = 0 to bytes - 1 do
        let reversed = bytes - 1 - byte_index;
        for bit_index = 0 to 7 do
            let src = (offset + 8 * byte_index + bit_index) MOD PTO_XLEN;
            result[8 * reversed + bit_index] = value[src];
        end;
    end;
end;

Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/REV.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `rev_32_58badc109d49`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedBitfieldWidth`, `ScalarDecodedUInt6`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ReverseBitfieldBytes` → `ExtractBitfield` → `RotateRightWord`

Sources are snapshotted before publication. All field encodings are assigned. The width
spans 1 through 64. The field starts at the decoded offset and wraps through bit 63. Reverse
the byte order within a whole-byte field, retaining each byte’s internal bit order. A non-
byte width normally produces zero. The shared Scalar boundary covers decoding,
applicability, operand readiness and sequential retirement.
