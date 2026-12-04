// PTO-TEST: {"id":"PTO-AVS-TILE-MATRIX-EXACT-SCALE-001","source":"asl/tile/model/execution/matrix-scale.asl","requirements":["PTO-CUBE-MATRIX-CONTRACTION-001","PTO-CUBE-MATRIX-SCALE-NUMERIC-001"],"kind":"execution","summary":"Matrix MX applies E8M0 and HiF4 scales before any FP32 rounding","pass_condition":"opposite E8M0 scales cancel without early overflow, the HiF4 group lane selects independent bit fields, and a NaN scale gives canonical FP32 quiet NaN","related_sources":["asl/arch/data-types/formats/e8m0.asl","asl/arch/data-types/formats/hif4-scale.asl"]}
func main() => integer
begin
    ResetProfileState();
    let zero = Zeros{PTO_XLEN};
    let e4m3_one = zero + 0x38;
    let e4m3_two = zero + 0x40;
    let opposite_scales = TileProfileMatrixScaledAccumulate(
        zero, e4m3_two, e4m3_one, zero + 0xfe, zero,
        TRUE, TRUE, TileDataType_FP32, TileDataType_E4M3, TileDataType_E4M3,
        TileDataType_E8M0, TileDataType_E8M0, 0);
    assert opposite_scales == zero + 0x40000000;

    // E6M2 0xc0 represents one. Lanes 0 and 4 share E1_8 bit 8,
    // while only lane 4 selects the set E1_16 bit 17.
    let hif4_scale = zero + 0x000201c0;
    let first_lane = TileProfileMatrixScaledAccumulate(
        zero, zero + 4, e4m3_one, hif4_scale, zero + 0x7f,
        TRUE, TRUE, TileDataType_FP32, TileDataType_HiF4X2, TileDataType_E4M3,
        TileDataType_U32, TileDataType_E8M0, 0);
    let later_lane = TileProfileMatrixScaledAccumulate(
        zero, zero + 4, e4m3_one, hif4_scale, zero + 0x7f,
        TRUE, TRUE, TileDataType_FP32, TileDataType_HiF4X2, TileDataType_E4M3,
        TileDataType_U32, TileDataType_E8M0, 68);
    assert first_lane == zero + 0x40000000;
    assert later_lane == zero + 0x40800000;

    let quiet_nan = TileProfileMatrixScaledAccumulate(
        zero, zero, e4m3_one, zero + 0xff, zero + 0x7f,
        TRUE, TRUE, TileDataType_FP32, TileDataType_E4M3, TileDataType_E4M3,
        TileDataType_E8M0, TileDataType_E8M0, 0);
    assert quiet_nan == zero + 0x7fc00000;
    assert NumericStatusFlags() == Zeros{5};
    return 0;
end;
