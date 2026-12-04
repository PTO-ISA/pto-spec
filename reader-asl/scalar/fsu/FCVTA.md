---
id: PTO-SCALAR-FCVTA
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
    when '00000' => dst_type = U64;
    when '00001' => dst_type = U32;
    when '00010' => dst_type = U16;
    when '00011' => dst_type = U8;
    when '00100' => dst_type = S64;
    when '00101' => dst_type = S32;
    when '00110' => dst_type = S16;
    when '00111' => dst_type = S8;
end;
// Shared Decode rejects DstType 8 through 31.
let width = TileElementBits(src_type);
let rounding = RNA; // Nearest, ties away from zero.
let signed_result = UInt(DstType) >= 4;
```

## Operation

```asl
let source = Reg5[n];
let (converted, flags) = Convert(src_type, dst_type, rounding, FALSE,
    source[width-1:0]);

let result = if signed_result then SignExtend{PTO_XLEN}(converted)
             else ZeroExtend{PTO_XLEN}(converted);
RaiseFPFlags(flags);
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/fsu/FCVTA.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [fsu.asl](../../../asl/scalar/model/dispatch/fsu.asl) — `ExecuteDecodedFSUForm → ExecuteDecodedFPConvert`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ReadReg5`, `WriteReg5`
- [scalar-fp.asl](../../../asl/scalar/model/fsu/scalar-fp.asl) — `ScalarFPToIntegerProfile`, carrier type maps and normalization
- [reference-conversion.asl](../../../asl/tile/model/numeric/reference-conversion.asl) — `ReferenceCommonConvert`, `ReferenceCommonConvertSpecial`
- [matrix-quantization.asl](../../../asl/tile/model/execution/matrix-quantization.asl) — `ReferenceMatrixIntegerEncoding`, `ReferenceMatrixFloatingEncoding`
- [numeric-status.asl](../../../asl/arch/state/numeric-status.asl) — `RecordNumericStatusFlags`
- [Canonical AVS witness](../../../tests/asl/scalar/fsu/FCVTA/scalar-decode-fcvta-canonical-001.asl), [AVS values](../../../tests/asl/scalar/fsu/FCVTA/scalar-bound-fcvta-values-001.asl), [AVS flags](../../../tests/asl/scalar/fsu/FCVTA/scalar-state-fcvta-flags-001.asl), [AVS round](../../../tests/asl/scalar/fsu/FCVTA/scalar-bound-fcvta-round-001.asl)

Use the selected fixed rounding. A finite rounded integer outside the destination range wraps with OF and NX. A representable rounded value differing from the input contributes NX. NaN returns zero with NV. Infinity returns the corresponding endpoint with NV. Extend the low result according to the destination signedness. Type legality and encoded-source readiness precede operand reads. Numeric flags merge before Reg5 publication even when the destination discards.
