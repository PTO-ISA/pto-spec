// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-COMPARISON","surface":"tile","classification":["model","execution","comparison"],"depends_on":["PTO-TILE-MODEL-EXECUTION-ELEMENTWISE","PTO-TILE-MODEL-LEGALITY-PREDICATE-CARRIERS","PTO-TILE-MODEL-STATE-TYPES"]}
// PTO-REQ-TEPL-COMPARISON-001: packed predicate compare and select semantics.
pure func TileCompareDataTypeSupported(data_type: TileDataType) => boolean
begin
    return TileVecArithmeticDataTypeSupported(data_type);
end;
pure func TileSelectDataTypeSupported(data_type: TileDataType) => boolean
begin
    return TileVecArithmeticDataTypeSupported(data_type);
end;
pure func TileCompareBoolean(
    comparison: TileComparison,
    left_less: boolean,
    equal: boolean) => boolean
begin
    case comparison of
        when TileComparison_EQ => return equal;
        when TileComparison_NE => return !equal;
        when TileComparison_LT => return left_less;
        when TileComparison_LE => return left_less || equal;
        when TileComparison_GT => return !left_less && !equal;
        when TileComparison_GE => return !left_less || equal;
    end;
end;
pure func TileFloatingOrderKey(
    data_type: TileDataType,
    value: Word) => Word
begin
    var carrier = value;
    var sign_mask = Zeros{PTO_XLEN};
    var width_mask = Ones{PTO_XLEN};
    if data_type == TileDataType_FP64 then
        sign_mask = Zeros{PTO_XLEN} + 0x8000000000000000;
    elsif data_type == TileDataType_FP32 ||
          data_type == TileDataType_TF32 ||
          data_type == TileDataType_HF32 then
        carrier = ZeroExtend{PTO_XLEN}(value[31:0]);
        sign_mask = Zeros{PTO_XLEN} + 0x80000000;
        width_mask = Zeros{PTO_XLEN} + 0xffffffff;
    elsif data_type == TileDataType_FP16 ||
          data_type == TileDataType_BF16 then
        carrier = ZeroExtend{PTO_XLEN}(value[15:0]);
        sign_mask = Zeros{PTO_XLEN} + 0x8000;
        width_mask = Zeros{PTO_XLEN} + 0xffff;
    elsif data_type == TileDataType_E4M3 ||
          data_type == TileDataType_E5M2 then
        carrier = ZeroExtend{PTO_XLEN}(value[7:0]);
        sign_mask = Zeros{PTO_XLEN} + 0x80;
        width_mask = Zeros{PTO_XLEN} + 0xff;
    else
        unreachable;
    end;
    if (carrier AND sign_mask) != Zeros{PTO_XLEN} then
        return (NOT carrier) AND width_mask;
    end;
    return carrier OR sign_mask;
end;
func TileProfileFloatingCompare(
    comparison: TileComparison,
    data_type: TileDataType,
    left: Word,
    right: Word) => (boolean, bits(5))
begin
    let left_class = TileNumericValueClass(data_type, left);
    let right_class = TileNumericValueClass(data_type, right);
    let signaling_nan =
        left_class == NumericValue_SignalingNaN ||
        right_class == NumericValue_SignalingNaN;
    if NumericValueClassIsNaN(left_class) ||
       NumericValueClassIsNaN(right_class) then
        return (
            comparison == TileComparison_NE,
            if signaling_nan then Zeros{5} + 1 else Zeros{5});
    end;
    let both_zero = NumericValueClassIsZero(left_class) &&
        NumericValueClassIsZero(right_class);
    let equal = both_zero || left == right;
    let left_less = if both_zero then FALSE else
        UInt(TileFloatingOrderKey(data_type, left)) <
        UInt(TileFloatingOrderKey(data_type, right));
    return (TileCompareBoolean(comparison, left_less, equal), Zeros{5});
end;

readonly func TileProfilePredicateNullGPRPadding() => Word
begin
    return Zeros{PTO_XLEN};
end;

readonly func TilePredicateGPRPaddingValue() => Word
begin
    case CurrentBundlePadValue() of
        when TilePad_Zero, TilePad_Min => return Zeros{PTO_XLEN};
        when TilePad_Max => return Ones{PTO_XLEN};
        when TilePad_Null => return TileProfilePredicateNullGPRPadding();
    end;
end;

func TileCompareElement(
    comparison: TileComparison,
    data_type: TileDataType,
    left: Word,
    right: Word) => (boolean, bits(5))
begin
    assert TileCompareDataTypeSupported(data_type);
    if TileDataTypeIsFloating(data_type) then
        return TileProfileFloatingCompare(
            comparison,
            data_type,
            left,
            right);
    end;
    let left_value = TileIntegerOperandValue(left, data_type);
    let right_value = TileIntegerOperandValue(right, data_type);
    let equal = left_value == right_value;
    let left_less = if TileDataTypeIsSigned(data_type) then
        SInt(left_value) < SInt(right_value) else
        UInt(left_value) < UInt(right_value);
    return (TileCompareBoolean(comparison, left_less, equal), Zeros{5});
end;

func TileProfileCompare(
    comparison: TileComparison,
    data_type: TileDataType,
    left: Word,
    right: Word) => Word
begin
    let (predicate, -) = TileCompareElement(
        comparison,
        data_type,
        left,
        right);
    return if predicate then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
end;

// CUBE predicate-carrier extension.  The legacy packed row-major path above is
// intentionally unchanged; these helpers are selected only for CUBE layouts.
pure func TileCubePredicateColumnBase(data_type: TileDataType,
                                      layout: TileLayout,
                                      high: boolean) => integer {0..8}
begin
    if TileElementBits(data_type) != 8 then return 0; end;
    if layout == TileLayout_CUBE_M32 then return if high then 2 else 0; end;
    return if high then 4 else 0;
end;
readonly func TileOperandsLegal_ExecuteTileCompareGPRAs(
    source_left: TileIndex, source_right: TileIndex, high: boolean,
    operation_type: TileDataType) => boolean
begin
    if !TileCompareDataTypeSupported(operation_type) ||
       !TileCubeNumericShapeMatch(source_left, source_right) then
        return FALSE;
    end;
    let left = _Tiles[[source_left]];
    if left.layout != TileLayout_CUBE_M16 && left.layout != TileLayout_CUBE_M32 then
        return FALSE;
    end;
    return TileCubePredicateGPRDataTypeSupported(operation_type) &&
           TileCubePredicateGPRShapeLegalAs(source_left, operation_type) &&
           (TileElementBits(operation_type) == 8 || !high) &&
           TileCarrierWidthCompatible(left.data_type, operation_type) &&
           TileCarrierWidthCompatible(
               _Tiles[[source_right]].data_type, operation_type) &&
           TileCubeNumericSourceLegalAs(source_left, operation_type) &&
           TileCubeNumericSourceLegalAs(source_right, operation_type);
end;
readonly func TileOperandsLegal_ExecuteTileCompareGPR(
    source_left: TileIndex, source_right: TileIndex, high: boolean) => boolean
begin
    let (operation_type_valid, operation_type) =
        ResolveTileCarrierOperationType(_Tiles[[source_left]].data_type);
    return operation_type_valid &&
           TileOperandsLegal_ExecuteTileCompareGPRAs(
               source_left, source_right, high, operation_type);
end;
