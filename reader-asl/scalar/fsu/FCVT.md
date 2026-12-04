---
id: PTO-SCALAR-FCVT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
var src_type : DataType;
case SrcType of
    when '00' => src_type = FP64;
    when '01' => src_type = FP32;
    when '10' => src_type = FP16;
    when '11' => src_type = E4M3;
end;
var dst_type : DataType;
case DstType of
    when '00000' => dst_type = FP64;
    when '00001' => dst_type = FP32;
    when '00010' => dst_type = FP16;
    when '00011' => dst_type = E4M3;
end;
// Shared Decode rejects DstType 4 through 31.
let width = TileElementBits(src_type);
```

## Operation

```asl
let source = Reg5[n];
let (result, flags) = Convert(src_type, dst_type, FPRounding(), FALSE,
    source[width-1:0]);

RaiseFPFlags(flags);
Reg5[d] = ZeroExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/fsu/FCVT.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [fsu.asl](../../../asl/scalar/model/dispatch/fsu.asl) — `ExecuteDecodedFSUForm → ExecuteDecodedFPConvert`, FCVT arm
- [scalar-fp.asl](../../../asl/scalar/model/fsu/scalar-fp.asl) — type decoding, carrier normalization and selected profile
- [numeric-status.asl](../../../asl/arch/state/numeric-status.asl) — `RecordNumericStatusFlags`
- [reference-conversion.asl](../../../asl/tile/model/numeric/reference-conversion.asl) — `ReferenceCommonConvert`, floating conversion and special values

Scalar conversion uses its own type-code space. Source and result carry only the selected format width. Active rounding and saturation disabled drive the shared conversion, including the special-value and flag path. Sticky flags precede Reg5 publication.
