// PTO-UNIT: {"id":"PTO-TILE-MODEL-NUMERIC-FORMATS","surface":"tile","classification":["model","numeric","formats"],"depends_on":["PTO-TILE-MODEL-EXECUTION-GENERATION","PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-STATE-TYPES","PTO-ARCH-DATA-TYPES-NUMERIC-CLASSIFICATION","PTO-ARCH-FEATURES-MX-FORMATS","PTO-ARCH-STATE-NUMERIC-STATUS"]}
// PTO-REQ-TEPL-CONVERT-001: conversion, quantization, and dequantization.

pure func NormalizeTileInteger(value: Word, data_type: TileDataType) => Word
begin
    case data_type of
        when TileDataType_S4X2 => return SignExtend{PTO_XLEN}(value[3:0]);
        when TileDataType_U4X2 => return ZeroExtend{PTO_XLEN}(value[3:0]);
        when TileDataType_S8 => return SignExtend{PTO_XLEN}(value[7:0]);
        when TileDataType_U8 => return ZeroExtend{PTO_XLEN}(value[7:0]);
        when TileDataType_S16 => return SignExtend{PTO_XLEN}(value[15:0]);
        when TileDataType_U16 => return ZeroExtend{PTO_XLEN}(value[15:0]);
        when TileDataType_S32 => return SignExtend{PTO_XLEN}(value[31:0]);
        when TileDataType_U32 => return ZeroExtend{PTO_XLEN}(value[31:0]);
        when TileDataType_S64, TileDataType_U64 => return value;
        otherwise => return value;
    end;
end;

pure func TileIntegerMinimum(data_type: TileDataType) => Word
begin
    assert TileDataTypeIsInteger(data_type);
    case data_type of
        when TileDataType_S4X2 =>
            return SignExtend{PTO_XLEN}('1000');
        when TileDataType_S8 =>
            return SignExtend{PTO_XLEN}('10000000');
        when TileDataType_S16 =>
            return SignExtend{PTO_XLEN}('1000000000000000');
        when TileDataType_S32 =>
            return Zeros{PTO_XLEN} + 0xffffffff80000000;
        when TileDataType_S64 =>
            return Zeros{PTO_XLEN} + 0x8000000000000000;
        otherwise => return Zeros{PTO_XLEN};
    end;
end;

pure func TileIntegerMaximum(data_type: TileDataType) => Word
begin
    assert TileDataTypeIsInteger(data_type);
    case data_type of
        when TileDataType_S4X2 => return Zeros{PTO_XLEN} + 0x7;
        when TileDataType_U4X2 => return Zeros{PTO_XLEN} + 0xf;
        when TileDataType_S8 => return Zeros{PTO_XLEN} + 0x7f;
        when TileDataType_U8 => return Zeros{PTO_XLEN} + 0xff;
        when TileDataType_S16 => return Zeros{PTO_XLEN} + 0x7fff;
        when TileDataType_U16 => return Zeros{PTO_XLEN} + 0xffff;
        when TileDataType_S32 => return Zeros{PTO_XLEN} + 0x7fffffff;
        when TileDataType_U32 => return Zeros{PTO_XLEN} + 0xffffffff;
        when TileDataType_S64 =>
            return Zeros{PTO_XLEN} + 0x7fffffffffffffff;
        when TileDataType_U64 => return Ones{PTO_XLEN};
        otherwise => unreachable;
    end;
end;

pure func TileConvertIntegerSaturating(
    value: Word,
    source_type: TileDataType,
    destination_type: TileDataType) => Word
begin
    assert TileDataTypeIsInteger(source_type);
    assert TileDataTypeIsInteger(destination_type);
    let source = NormalizeTileInteger(value, source_type);
    let minimum = TileIntegerMinimum(destination_type);
    let maximum = TileIntegerMaximum(destination_type);
    if TileDataTypeIsSigned(source_type) then
        if !TileDataTypeIsSigned(destination_type) && SInt(source) < 0 then
            return minimum;
        end;
        if TileDataTypeIsSigned(destination_type) then
            if SInt(source) < SInt(minimum) then return minimum; end;
            if SInt(source) > SInt(maximum) then return maximum; end;
        elsif UInt(source) > UInt(maximum) then
            return maximum;
        end;
    elsif UInt(source) > UInt(maximum) then
        return maximum;
    end;
    return NormalizeTileInteger(source, destination_type);
end;

pure func TileConvertIntegerValue(
    value: Word,
    source_type: TileDataType,
    destination_type: TileDataType,
    saturating: boolean) => Word
begin
    if saturating then
        return TileConvertIntegerSaturating(
            value, source_type, destination_type);
    end;
    return NormalizeTileInteger(
        NormalizeTileInteger(value, source_type), destination_type);
end;

func TileProfileConvert(
    value: Word,
    source_type: TileDataType,
    destination_type: TileDataType,
    control: NumericExecutionControl) => (Word, bits(5))
begin
    // The E6M2/RCPE6M2 scale identities and the packed X2 formats have their
    // own closed reference policy; route them through the same dispatcher the
    // TCVT instruction uses instead of the generic raw-encoding fallback.
    if source_type == TileDataType_E2M1X2 ||
       source_type == TileDataType_E1M2X2 ||
       destination_type == TileDataType_E2M1X2 ||
       destination_type == TileDataType_E1M2X2 ||
       source_type == TileDataType_E6M2 ||
       destination_type == TileDataType_E6M2 ||
       source_type == TileDataType_RCPE6M2 then
        return ReferenceTCVTConvert(
            value, source_type, destination_type, control);
    end;
    if ReferenceCommonConversionTypeSupported(source_type) &&
       ReferenceCommonConversionTypeSupported(destination_type) then
        return ReferenceCommonConvert(
            value, source_type, destination_type, control);
    elsif destination_type == TileDataType_E8M0 then
        return ReferenceFloatToE8M0(value, source_type, control);
    elsif !TileDataTypeIsFloating(destination_type) then
        return (
            NormalizeTileInteger(value, destination_type),
            Zeros{5});
    end;
    return (value, Zeros{5});
end;

func TileConvertValue(value: Word, source_type: TileDataType,
                      destination_type: TileDataType,
                      control: NumericExecutionControl)
                      => (Word, bits(5))
begin
    if TileDataTypeIsFloating(source_type) || TileDataTypeIsFloating(destination_type) then
        return TileProfileConvert(value, source_type, destination_type, control);
    else
        // Integer conversion first interprets the source width/signedness,
        // then truncates or extends into the destination representation.
        return (TileConvertIntegerValue(
            value, source_type, destination_type, control.saturating),
            Zeros{5});
    end;
end;

func TileCommitConversionResult(destination: TileIndex,
                                result: TileInfo,
                                flags: bits(5))
begin
    // All conversion and padding work is complete before this non-faulting
    // architectural publish boundary is entered.
    RecordNumericStatusFlags(flags);
    _Tiles[[destination]] = result;
end;
