---
id: PTO-SCALAR-UCVTF
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
var src_type : DataType;
case SrcType of
    when '00' => src_type = U64;
    when '01' => src_type = U32;
    when '10' => src_type = U16;
    when '11' => src_type = U8;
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
let (converted, flags) = Convert(src_type, dst_type, FPRounding(), FALSE,
    source[width-1:0]);

let result = ZeroExtend{PTO_XLEN}(converted);
RaiseFPFlags(flags);
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/fsu/UCVTF.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [fsu.asl](../../../asl/scalar/model/dispatch/fsu.asl) — `ExecuteDecodedFSUForm → ExecuteDecodedFPConvert`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ReadReg5`, `WriteReg5`
- [scalar-fp.asl](../../../asl/scalar/model/fsu/scalar-fp.asl) — `ScalarIntegerToFPProfile`, carrier type maps and normalization
- [reference-conversion.asl](../../../asl/tile/model/numeric/reference-conversion.asl) — `ReferenceCommonConvert`, `ReferenceCommonConvertSpecial`
- [matrix-quantization.asl](../../../asl/tile/model/execution/matrix-quantization.asl) — `ReferenceMatrixIntegerEncoding`, `ReferenceMatrixFloatingEncoding`
- [numeric-status.asl](../../../asl/arch/state/numeric-status.asl) — `RecordNumericStatusFlags`
- [Canonical AVS witness](../../../tests/asl/scalar/fsu/UCVTF/scalar-decode-ucvtf-canonical-001.asl), [AVS values](../../../tests/asl/scalar/fsu/UCVTF/scalar-bound-ucvtf-values-001.asl), [AVS flags](../../../tests/asl/scalar/fsu/UCVTF/scalar-state-ucvtf-flags-001.asl), [AVS round](../../../tests/asl/scalar/fsu/UCVTF/scalar-bound-ucvtf-round-001.asl)

Interpret the low source bits in the selected unsigned format. The common converter rounds to the selected floating format with saturation disabled. The floating result is zero-extended from the selected carrier width. Type legality and encoded-source readiness precede operand reads. Numeric flags merge before Reg5 publication even when the destination discards.
