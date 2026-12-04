// PTO-UNIT: {"id":"PTO-TILE-MODEL-NUMERIC-REFERENCE-CONVERSION","surface":"tile","classification":["model","numeric","reference-conversion"],"depends_on":["PTO-ARCH-FEATURES-MX-FORMATS","PTO-TILE-MODEL-NUMERIC-REFERENCE-FIXED-BINARY","PTO-SCALAR-MODEL-FSU-SCALAR-FP","PTO-TILE-MODEL-NUMERIC-FORMATS"]}

// NDF-BEGIN: PTO-COMMON-CONVERSION-001
// ndf: kind=executable level=L3 layer=architecture status=accepted
// TCVT MUST use this common result rule for FP64, FP32, TF32, HF32, FP16,
// BF16, E4M3, E5M2, and signed/unsigned 64/32/16/8 conversions, except for
// the explicitly selected same-type FP16/BF16/FP32/FP64 round-to-integral
// specialization defined by PTO-TCVT-CONTRACT-001. Scalar conversion MUST
// use it for its FP64/FP32/FP16/E4M3 and integer subset and MUST supply
// saturation disabled. Outside that TCVT-only specialization, exact,
// inexact, underflow, overflow, saturation, wrap, signed-zero, NaN,
// infinity, and flag results MUST be identical for equal source,
// destination, and control inputs.
// NDF-END: PTO-COMMON-CONVERSION-001

pure func ReferenceCommonConversionTypeSupported(
    data_type: TileDataType) => boolean
begin
    return data_type == TileDataType_FP64 ||
           data_type == TileDataType_FP32 ||
           data_type == TileDataType_TF32 ||
           data_type == TileDataType_HF32 ||
           data_type == TileDataType_FP16 ||
           data_type == TileDataType_BF16 ||
           data_type == TileDataType_E4M3 ||
           data_type == TileDataType_E5M2 ||
           data_type == TileDataType_S64 ||
           data_type == TileDataType_S32 ||
           data_type == TileDataType_S16 ||
           data_type == TileDataType_S8 ||
           data_type == TileDataType_U64 ||
           data_type == TileDataType_U32 ||
           data_type == TileDataType_U16 ||
           data_type == TileDataType_U8;
end;

pure func ReferenceCommonFloatingFiniteValue(
    value: Word, data_type: TileDataType) => real
begin
    case data_type of
        when TileDataType_FP64 => return ReferenceFP64FiniteValue(value);
        when TileDataType_FP32, TileDataType_TF32, TileDataType_HF32 =>
            return ReferenceFP32FiniteValue(value[31:0]);
        when TileDataType_FP16, TileDataType_BF16 =>
            return ReferenceBinary16FiniteValue(value, data_type);
        when TileDataType_E4M3 =>
            return ReferenceFP8FiniteValue(data_type, value[7:0]);
        when TileDataType_E5M2 =>
            let (available, negative, significand, exponent) =
                TileNumericFiniteDecomposition(data_type, value);
            assert available;
            let magnitude = Real(UInt(significand)) *
                ReferencePowerOfTwo(exponent);
            return if negative then -magnitude else magnitude;
        otherwise => unreachable;
    end;
end;
pure func ReferenceCommonFloatingInfinity(
    data_type: TileDataType, negative: boolean) => (boolean, Word)
begin
    case data_type of
        when TileDataType_FP64 =>
            return (TRUE, Zeros{PTO_XLEN} +
                (if negative then 0xfff0000000000000
                 else 0x7ff0000000000000));
        when TileDataType_FP32, TileDataType_TF32, TileDataType_HF32 =>
            return (TRUE, Zeros{PTO_XLEN} +
                (if negative then 0xff800000 else 0x7f800000));
        when TileDataType_FP16 =>
            return (TRUE, Zeros{PTO_XLEN} +
                (if negative then 0xfc00 else 0x7c00));
        when TileDataType_BF16 =>
            return (TRUE, Zeros{PTO_XLEN} +
                (if negative then 0xff80 else 0x7f80));
        when TileDataType_E5M2 =>
            return (TRUE, Zeros{PTO_XLEN} +
                (if negative then 0xfc else 0x7c));
        when TileDataType_E4M3 => return (FALSE, Zeros{PTO_XLEN});
        otherwise => unreachable;
    end;
end;
func ReferenceCommonConvertSpecial(
    value: Word,
    source_type: TileDataType,
    destination_type: TileDataType,
    control: NumericExecutionControl) => (boolean, Word, bits(5))
begin
    let value_class = TileNumericValueClass(source_type, value);
    if NumericValueClassIsNaN(value_class) ||
       value_class == NumericValue_InvalidEncoding then
        if TileDataTypeIsFloating(destination_type) then
            let (available, canonical) =
                TileNumericCanonicalNaN(destination_type);
            assert available;
            return (
                TRUE, canonical,
                if value_class == NumericValue_SignalingNaN ||
                   value_class == NumericValue_InvalidEncoding then
                    Zeros{5} + 1
                else Zeros{5});
        end;
        return (TRUE, Zeros{PTO_XLEN}, Zeros{5} + 1);
    elsif NumericValueClassIsInfinity(value_class) then
        let negative = value_class == NumericValue_NegativeInfinity;
        if TileDataTypeIsFloating(destination_type) then
            let (has_infinity, infinity) =
                ReferenceCommonFloatingInfinity(
                    destination_type, negative);
            if has_infinity then return (TRUE, infinity, Zeros{5}); end;
            if control.saturating then
                return (
                    TRUE,
                    ReferenceCommonFloatingEndpoint(
                        destination_type, negative),
                    Zeros{5} + 0x14);
            end;
            let (available, canonical) =
                TileNumericCanonicalNaN(destination_type);
            assert available;
            return (TRUE, canonical, Zeros{5} + 0x14);
        end;
        let endpoint = if negative then
            TileIntegerMinimum(destination_type)
            else TileIntegerMaximum(destination_type);
        return (TRUE, endpoint, Zeros{5} + 1);
    elsif NumericValueClassIsZero(value_class) &&
          TileDataTypeIsFloating(destination_type) then
        let (available, positive_zero, negative_zero) =
            HardwareNumericSignedZeroEncodings(destination_type);
        assert available;
        return (
            TRUE,
            if value_class == NumericValue_NegativeZero then negative_zero
            else positive_zero,
            Zeros{5});
    end;
    return (FALSE, Zeros{PTO_XLEN}, Zeros{5});
end;
func ReferenceCommonConvert(
    value: Word,
    source_type: TileDataType,
    destination_type: TileDataType,
    control: NumericExecutionControl) => (Word, bits(5))
begin
    assert ReferenceCommonConversionTypeSupported(source_type);
    assert ReferenceCommonConversionTypeSupported(destination_type);

    if TileDataTypeIsFloating(source_type) then
        let (handled, special, special_flags) =
            ReferenceCommonConvertSpecial(
                value, source_type, destination_type, control);
        if handled then return (special, special_flags); end;

        let finite = ReferenceCommonFloatingFiniteValue(
            value, source_type);
        if TileDataTypeIsFloating(destination_type) then
            if destination_type == TileDataType_TF32 ||
               destination_type == TileDataType_HF32 ||
               destination_type == TileDataType_E5M2 then
                return ReferenceCommonReducedFloatingEncoding(
                    finite, destination_type, control);
            end;
            return ReferenceMatrixFloatingEncoding(
                finite, destination_type, control);
        end;
        return ReferenceMatrixIntegerEncoding(
            finite, destination_type, control);
    end;

    if TileDataTypeIsFloating(destination_type) then
        if destination_type == TileDataType_TF32 ||
           destination_type == TileDataType_HF32 ||
           destination_type == TileDataType_E5M2 then
            return ReferenceCommonReducedFloatingEncoding(
                Real(ReferenceIntegerValue(value, source_type)),
                destination_type, control);
        end;
        return ReferenceMatrixFloatingEncoding(
            Real(ReferenceIntegerValue(value, source_type)),
            destination_type, control);
    end;
    return (
        TileConvertIntegerValue(
            value, source_type, destination_type, control.saturating),
        Zeros{5});
end;

// NDF-BEGIN: PTO-TILE-FLOAT-MODULO-001
// ndf: kind=executable level=L3 layer=tile status=accepted
// TREM and TREMS MUST use the same floating modulo rule. For ordinary
// finite nonzero operands, form the exact integer floor of the quotient,
// subtract its exact product with the divisor from the dividend, and round
// the exact result once under RNE in the selected format, producing its flags.
// A NaN operand, infinite dividend, or zero divisor produces canonical quiet
// NaN. The operation raises NV if either operand is a signaling NaN, the
// dividend is infinite, or the divisor is zero. Otherwise, an infinite
// divisor or zero dividend returns the dividend encoding with no flags.
// NDF-END: PTO-TILE-FLOAT-MODULO-001
func ReferenceTileFloatingModulo(
    data_type: TileDataType, left: Word, right: Word) => (Word, bits(5))
begin
    assert data_type == TileDataType_FP64 ||
           data_type == TileDataType_FP32 ||
           data_type == TileDataType_FP16 ||
           data_type == TileDataType_BF16;
    let left_class = TileNumericValueClass(data_type, left);
    let right_class = TileNumericValueClass(data_type, right);
    let signaling_nan = left_class == NumericValue_SignalingNaN ||
        right_class == NumericValue_SignalingNaN;
    let invalid = NumericValueClassIsInfinity(left_class) ||
        NumericValueClassIsZero(right_class);
    if NumericValueClassIsNaN(left_class) ||
       NumericValueClassIsNaN(right_class) || invalid then
        let (available, quiet_nan) = TileNumericCanonicalNaN(data_type);
        assert available;
        return (
            quiet_nan,
            if signaling_nan || invalid then Zeros{5} + 1 else Zeros{5});
    elsif NumericValueClassIsInfinity(right_class) ||
          NumericValueClassIsZero(left_class) then
        return (left, Zeros{5});
    end;
    let left_value = ReferenceCommonFloatingFiniteValue(left, data_type);
    let right_value = ReferenceCommonFloatingFiniteValue(right, data_type);
    let quotient = RoundDown(left_value / right_value);
    return ReferenceMatrixFloatingEncoding(
        left_value - Real(quotient) * right_value,
        data_type,
        DefaultNumericExecutionControl());
end;

// NDF-BEGIN: PTO-TILE-NARROW-ARITHMETIC-001
// ndf: kind=executable level=L3 layer=tile status=accepted
// For TF32, HF32, E4M3 and E5M2, TADD, TDIV, TROWPROD, TCOLPROD,
// TROWEXPANDMUL, TCOLEXPANDMUL, TROWEXPANDSUB and TCOLEXPANDSUB MUST
// apply their existing arithmetic special cases and round each exact finite
// step once under RNE in the selected format. TEXP MUST apply the existing
// Tile finite exponential algorithm and encode its result in that format
// under RNE. Each step contributes its numeric flags. E4M3 finite nonzero
// division by zero MUST produce canonical quiet NaN with DZ. E4M3 finite
// overflow MUST produce canonical quiet NaN with OF and NX.
// NDF-END: PTO-TILE-NARROW-ARITHMETIC-001
pure func TileNarrowArithmeticDataType(data_type: TileDataType) => boolean
begin
    return data_type == TileDataType_TF32 ||
           data_type == TileDataType_HF32 ||
           data_type == TileDataType_E4M3 ||
           data_type == TileDataType_E5M2;
end;

func ReferenceTileNarrowArithmeticEncoding(
    value: real, data_type: TileDataType) => (Word, bits(5))
begin
    let control = DefaultNumericExecutionControl();
    if data_type == TileDataType_E4M3 then
        return ReferenceFP8Encoding(value, data_type, control);
    end;
    return ReferenceCommonReducedFloatingEncoding(value, data_type, control);
end;

func ReferenceTileNarrowBinary(
    operation: FloatingBinaryOperation, data_type: TileDataType,
    left: Word, right: Word) => (Word, bits(5))
begin
    assert TileNarrowArithmeticDataType(data_type);
    let left_class = TileNumericValueClass(data_type, left);
    let right_class = TileNumericValueClass(data_type, right);
    let (handled, result, flags) = ReferenceFloatingBinarySpecial(
        operation, data_type, left_class, right_class);
    if handled then return (result, flags); end;

    let exact_value = FloatingBinary(
        operation, ReferenceCommonFloatingFiniteValue(left, data_type),
        ReferenceCommonFloatingFiniteValue(right, data_type));
    if (operation == FloatingBinary_ADD ||
        operation == FloatingBinary_SUB) && exact_value == 0.0 then
        let zero = ReferenceFloatingAddSubExactZero(
            operation, NumericRound_RNE, data_type, left_class, right_class);
        return (zero, Zeros{5});
    end;
    return ReferenceTileNarrowArithmeticEncoding(exact_value, data_type);
end;

pure func ReferenceTileExponentialFinite(value: real) => real
begin
    var reduced = value;
    for reduction = 0 to 5 do
        reduced = reduced / 2.0;
    end;
    var result: real = 1.0;
    var term: real = 1.0;
    for index = 1 to 24 do
        term = (term * reduced) / Real(index);
        result = result + term;
    end;
    for expansion = 0 to 5 do
        result = result * result;
    end;
    return result;
end;

pure func ReferenceTileLogarithmFinite(
    value: real, data_type: TileDataType) => real
begin
    assert value > 0.0;
    assert data_type == TileDataType_FP64 ||
           data_type == TileDataType_FP32 ||
           data_type == TileDataType_FP16 ||
           data_type == TileDataType_BF16;
    var normalized = value;
    var exponent: integer {-1074..1023} = 0;
    let maximum_exponent = if data_type == TileDataType_FP64
        then 1023 else 127;
    let minimum_exponent = if data_type == TileDataType_FP64
        then -1074 else -149;
    while normalized >= 2.0 &&
          exponent < maximum_exponent looplimit 1023 do
        normalized = normalized / 2.0;
        exponent = (exponent + 1) as integer {-1074..1023};
    end;
    while normalized < 1.0 &&
          exponent > minimum_exponent looplimit 1074 do
        normalized = normalized * 2.0;
        exponent = (exponent - 1) as integer {-1074..1023};
    end;
    let ratio = (normalized - 1.0) / (normalized + 1.0);
    let ratio_squared = ratio * ratio;
    var power = ratio;
    var series: real = 0.0;
    for index = 0 to 31 do
        series = series + power / Real(2 * index + 1);
        power = power * ratio_squared;
    end;
    return 2.0 * series + Real(exponent) *
        0.693147180559945309417232121458176568;
end;

func ReferenceTileFP64ExponentialFinite(value: real) => real
begin
    let logarithm_two =
        0.693147180559945309417232121458176568;
    let rounded_exponent = FloatingToInteger(
        value / logarithm_two, NumericRound_RNE);
    assert rounded_exponent >= -1076 && rounded_exponent <= 1024;
    let exponent = rounded_exponent as integer {-1076..1024};
    let reduced = value - Real(exponent) * logarithm_two;
    var result: real = 1.0;
    var term: real = 1.0;
    for index = 1 to 24 do
        term = (term * reduced) / Real(index);
        result = result + term;
    end;
    if exponent == -1076 then
        return result * ReferencePowerOfTwo(-1074) * 0.25;
    elsif exponent == -1075 then
        return result * ReferencePowerOfTwo(-1074) * 0.5;
    elsif exponent == 1024 then
        return result * ReferencePowerOfTwo(1023) * 2.0;
    end;
    return result * ReferencePowerOfTwo(
        exponent as integer {-1074..1023});
end;

func ReferenceTileFP64SquareRootFinite(value: real) => real
begin
    assert value > 0.0;
    var normalized = value;
    var scale: integer {-537..512} = 0;
    while normalized >= 4.0 && scale < 512 looplimit 512 do
        normalized = normalized / 4.0;
        scale = (scale + 1) as integer {-537..512};
    end;
    while normalized < 1.0 && scale > -537 looplimit 537 do
        normalized = normalized * 4.0;
        scale = (scale - 1) as integer {-537..512};
    end;
    return SqrtRounded(normalized, 100) *
        ReferencePowerOfTwo(scale as integer {-1074..1023});
end;

func ReferenceTileUnaryFinite(
    operation: TileUnaryOperation,
    data_type: TileDataType,
    value: Word) => (Word, bits(5))
begin
    if operation == TileUnary_EXP &&
       TileNarrowArithmeticDataType(data_type) then
        let input = ReferenceCommonFloatingFiniteValue(value, data_type);
        return ReferenceTileNarrowArithmeticEncoding(
            ReferenceTileExponentialFinite(input), data_type);
    end;
    assert data_type == TileDataType_FP64 ||
           data_type == TileDataType_FP32 ||
           data_type == TileDataType_FP16 ||
           data_type == TileDataType_BF16;
    let input = ReferenceCommonFloatingFiniteValue(value, data_type);
    var result: real = input;
    case operation of
        when TileUnary_EXP =>
            if data_type == TileDataType_FP64 then
                if input > 710.0 then
                    return (
                        Zeros{PTO_XLEN} + 0x7ff0000000000000,
                        Zeros{5} + 0x14);
                elsif input < -746.0 then
                    return (Zeros{PTO_XLEN}, Zeros{5} + 0x18);
                end;
                result = ReferenceTileFP64ExponentialFinite(input);
            else
                result = ReferenceTileExponentialFinite(input);
            end;
        when TileUnary_LOG =>
            result = ReferenceTileLogarithmFinite(input, data_type);
        when TileUnary_RECIP => result = 1.0 / input;
        when TileUnary_SQRT =>
            if data_type == TileDataType_FP64 then
                result = ReferenceTileFP64SquareRootFinite(input);
            else
                result = SqrtRounded(input, 100);
            end;
        when TileUnary_RSQRT =>
            if data_type == TileDataType_FP64 then
                result = 1.0 / ReferenceTileFP64SquareRootFinite(input);
            else
                result = 1.0 / SqrtRounded(input, 100);
            end;
        otherwise => unreachable;
    end;
    return ReferenceMatrixFloatingEncoding(
        result, data_type, DefaultNumericExecutionControl());
end;
