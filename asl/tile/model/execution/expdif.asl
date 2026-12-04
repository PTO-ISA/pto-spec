// NDF-BEGIN: PTO-TILE-MODEL-EXECUTION-MASK-EXPDIF-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// Predicated TEXPDIF evaluates source encodings, source reads, arithmetic, and numeric-status contribution only for active logical result coordinates. Inactive destination coordinates use the common MERGE/ZERO rule and contribute no numeric flags; the existing source-operation and destination type-pair contract remains unchanged.
// NDF-END: PTO-TILE-MODEL-EXECUTION-MASK-EXPDIF-001
// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-EXPDIF","surface":"tile","classification":["model","execution","expdif"],"depends_on":["PTO-TILE-MODEL-EXECUTION-ELEMENTWISE","PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-EXECUTION-UNARY","PTO-TILE-MODEL-LEGALITY-DTYPE-LAYOUT","PTO-TILE-MODEL-LEGALITY-OPERAND-SCHEMA","PTO-TILE-MODEL-STATE-TYPES"]}
// PTO-REQ-TILE-EXPDIF-001: one typed natural-expansion-difference sequence is
// shared by the binary and broadcast Tile operations.

// Exact FP16/BF16 value widening is an interpretation step, not TCVT. It
// preserves the represented value and contributes no conversion status.
pure func ExactWidenBF16ToFP32(value: Word) => Word
begin
    return LSL(ZeroExtend{PTO_XLEN}(value[15:0]), 16);
end;

pure func ExactWidenFP16ToFP32(value: Word) => Word
begin
    let raw = value[15:0];
    let sign = raw[15];
    let exponent = raw[14:10];
    let fraction = raw[9:0];
    var result: bits(32) = Zeros{32};
    result[31] = sign;
    if exponent == '11111' then
        result[30:23] = Ones{8};
        // Preserve NaN payload and the quiet/signaling bit for FP32 SUB.
        result[22:13] = fraction;
    elsif exponent != Zeros{5} then
        result[30:23] = Zeros{8} + (UInt(exponent) + 112);
        result[22:13] = fraction;
    elsif fraction != Zeros{10} then
        var normalized = fraction;
        var shift_count: integer {0..9} = 0;
        for shift = 0 to 9 looplimit 10 do
            if normalized[9] == '0' then
                normalized = LSL(normalized, 1);
                shift_count = (shift_count + 1) as integer {0..9};
            end;
        end;
        result[30:23] = Zeros{8} + (112 - shift_count);
        result[22:13] = ZeroExtend{10}(normalized[8:0]);
    end;
    return ZeroExtend{PTO_XLEN}(result);
end;

func TileProfileMixedExpdifFP32(
    source_type: TileDataType,
    left: Word,
    right: Word) => (Word, bits(5))
begin
    assert source_type == TileDataType_FP16 ||
           source_type == TileDataType_BF16;
    let (handled, discriminator_result) =
        HardwareNumericMixedExpdifDiscriminator(left, right);
    if handled then return (discriminator_result, Zeros{5}); end;

    let (difference, subtract_flags) = TileProfileBinaryWithFlags(
        TileBinary_SUB,
        TileDataType_FP32,
        left,
        right);
    let (special_handled, special_result, special_flags) =
        TileSFUUnarySpecialValue(
            TileUnary_EXP,
            TileDataType_FP32,
            difference);
    if special_handled then
        return (special_result, subtract_flags OR special_flags);
    end;

    let (profile_result, profile_flags) = TileProfileUnary(
        TileUnary_EXP,
        TileDataType_FP32,
        difference);
    return (profile_result, subtract_flags OR profile_flags);
end;

func TileExpdifValueWithTypesAndFlags(
    source_operation_type: TileDataType,
    destination_type: TileDataType,
    left: Word,
    right: Word) => (Word, bits(5))
begin
    assert TileExpdifTypePairLegal(
        source_operation_type, destination_type);
    if source_operation_type != destination_type then
        assert destination_type == TileDataType_FP32;
        let widened_left = if source_operation_type == TileDataType_FP16 then
            ExactWidenFP16ToFP32(left)
        else
            ExactWidenBF16ToFP32(left);
        let widened_right = if source_operation_type == TileDataType_FP16 then
            ExactWidenFP16ToFP32(right)
        else
            ExactWidenBF16ToFP32(right);
        return TileProfileMixedExpdifFP32(
            source_operation_type, widened_left, widened_right);
    end;

    let (difference, subtract_flags) = TileProfileBinaryWithFlags(
        TileBinary_SUB,
        destination_type,
        left,
        right);
    let (handled, special_result, special_flags) =
        TileSFUUnarySpecialValue(
            TileUnary_EXP,
            destination_type,
            difference);
    if handled then
        return (special_result, subtract_flags OR special_flags);
    end;
    let (profile_result, profile_flags) = TileProfileUnary(
        TileUnary_EXP,
        destination_type,
        difference);
    return (profile_result, subtract_flags OR profile_flags);
end;
