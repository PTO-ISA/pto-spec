// PTO-TEST: {"id":"PTO-AVS-TILE-MATRIX-CONTRACTION-001","source":"asl/tile/model/execution/matrix-scale.asl","requirements":["PTO-CUBE-MATRIX-CONTRACTION-001"],"kind":"execution","summary":"CUBE contraction decodes declared lanes and applies separate FP32 RNE steps","pass_condition":"signed lanes wrap in S32, compact floating ones produce FP32 one, the separate rounding witness cancels to positive zero, and FP32 exceptional and Bias results preserve sticky status","related_sources":["asl/tile/model/execution/cube.asl","asl/arch/data-types/numeric-formats.asl"]}
func CheckCompactCubeOne(data_type: TileDataType, carrier: Word)
begin
    let result = TileProfileMatrixAccumulate(
        Zeros{PTO_XLEN}, carrier, Zeros{PTO_XLEN} + 0x3f800000,
        TileDataType_FP32, data_type, TileDataType_FP32);
    assert result == Zeros{PTO_XLEN} + 0x3f800000;
end;

func main() => integer
begin
    ResetProfileState();
    RecordNumericStatusFlags('00010');
    let integer_result = TileProfileMatrixAccumulate(
        Zeros{PTO_XLEN}, Zeros{PTO_XLEN} + 0xf,
        Zeros{PTO_XLEN} + 1, TileDataType_S32,
        TileDataType_S4X2, TileDataType_S8);
    assert integer_result == Zeros{PTO_XLEN} + 0xffffffff;
    let wrapped = TileProfileMatrixAccumulate(
        Zeros{PTO_XLEN} + 0x7fffffff,
        Zeros{PTO_XLEN} + 0xffff, Zeros{PTO_XLEN} + 0xff,
        TileDataType_S32, TileDataType_S16, TileDataType_S8);
    assert wrapped == Zeros{PTO_XLEN} + 0x80000000;

    CheckCompactCubeOne(TileDataType_HiF8, Zeros{PTO_XLEN} + 0x08);
    CheckCompactCubeOne(TileDataType_E4M3, Zeros{PTO_XLEN} + 0x38);
    CheckCompactCubeOne(TileDataType_E5M2, Zeros{PTO_XLEN} + 0x3c);
    CheckCompactCubeOne(TileDataType_E3M2, Zeros{PTO_XLEN} + 0x0c);
    CheckCompactCubeOne(TileDataType_E2M3, Zeros{PTO_XLEN} + 0x08);
    CheckCompactCubeOne(TileDataType_E2M1X2, Zeros{PTO_XLEN} + 0x02);
    CheckCompactCubeOne(TileDataType_E1M2X2, Zeros{PTO_XLEN} + 0x04);

    // The exact product (1 + 2^-23) * (1 - 2^-23) rounds to 1.
    let separate = TileProfileMatrixAccumulate(
        Zeros{PTO_XLEN} + 0xbf800000,
        Zeros{PTO_XLEN} + 0x3f800001, Zeros{PTO_XLEN} + 0x3f7ffffe,
        TileDataType_FP32, TileDataType_FP32, TileDataType_FP32);
    assert separate == Zeros{PTO_XLEN};

    let signed_zero = TileProfileMatrixAccumulate(
        Zeros{PTO_XLEN} + 0x80000000,
        Zeros{PTO_XLEN} + 0x8000, Zeros{PTO_XLEN} + 0x4000,
        TileDataType_FP32, TileDataType_FP16, TileDataType_BF16);
    assert signed_zero == Zeros{PTO_XLEN} + 0x80000000;

    let overflow_then_add = TileProfileMatrixAccumulate(
        Zeros{PTO_XLEN} + 0xff800000,
        Zeros{PTO_XLEN} + 0x7f7fffff, Zeros{PTO_XLEN} + 0x40000000,
        TileDataType_FP32, TileDataType_FP32, TileDataType_FP32);
    assert overflow_then_add == Zeros{PTO_XLEN} + 0x7fc00000;

    let invalid_bias = TileProfileMatrixBias(
        Zeros{PTO_XLEN} + 0x7f800000, Zeros{PTO_XLEN} + 0xff800000,
        TileDataType_FP32, TileDataType_FP32);
    assert invalid_bias == Zeros{PTO_XLEN} + 0x7fc00000;
    assert NumericStatusFlags() == '00010';
    return 0;
end;
