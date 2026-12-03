// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-LEA","surface":"tile","classification":["model","execution","lea"],"depends_on":["PTO-TILE-MODEL-DEFINEDNESS-ELEMENTS","PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-LEGALITY-LEA-OPERANDS","PTO-TILE-MODEL-STATE-TYPES"]}

pure func TileLEAExtendedIndex(value: Word, data_type: TileDataType) => Word
begin
    case data_type of
        when TileDataType_S32 => return SignExtend{PTO_XLEN}(value[31:0]);
        when TileDataType_U32 => return ZeroExtend{PTO_XLEN}(value[31:0]);
        when TileDataType_S64, TileDataType_U64 => return value;
        otherwise => unreachable;
    end;
end;

pure func TileLEAByteScale(element_bits: Word) => Word
begin
    assert TileLEAElementBitsLegal(element_bits);
    if element_bits == Zeros{PTO_XLEN} + 8 then
        return Zeros{PTO_XLEN} + 1;
    elsif element_bits == Zeros{PTO_XLEN} + 16 then
        return Zeros{PTO_XLEN} + 2;
    elsif element_bits == Zeros{PTO_XLEN} + 32 then
        return Zeros{PTO_XLEN} + 4;
    end;
    return Zeros{PTO_XLEN} + 8;
end;

pure func TileLEAByteOffset(
    value: Word, data_type: TileDataType, element_bits: Word) => Word
begin
    assert TileLEAIndexDataTypeLegal(data_type);
    assert TileLEAElementBitsLegal(element_bits);
    return MultiplyWord(
        TileLEAExtendedIndex(value, data_type),
        TileLEAByteScale(element_bits));
end;
