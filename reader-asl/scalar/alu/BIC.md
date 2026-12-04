---
id: PTO-SCALAR-BIC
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

var result = value;
for i = 0 to width - 1 do
    result[(offset + i) MOD PTO_XLEN] = '0';
end;

Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/BIC.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `bic_32_3a10830a3a93`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedBitfieldWidth`, `ScalarDecodedUInt6`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ModifyBitfield` → `RotateRightWord`, `RotateLeftWord`

Sources are snapshotted before publication. All field encodings are assigned. The width
spans 1 through 64. The field starts at the decoded offset and wraps through bit 63. Bits
outside the field keep their original values. The shared Scalar boundary covers decoding,
applicability, operand readiness and sequential retirement.
