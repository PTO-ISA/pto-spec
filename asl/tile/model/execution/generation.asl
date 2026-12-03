// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-GENERATION","surface":"tile","classification":["model","execution","generation"],"depends_on":["PTO-TILE-MODEL-EXECUTION-EXPANSION","PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-LEGALITY-LAYOUT-REARRANGEMENT"]}
// PTO-REQ-TEPL-GENERATE-001: generated sequences, masks, and padding.

pure func TileTCIDataTypeSupported(data_type: TileDataType) => boolean
begin
    return data_type == TileDataType_S64 ||
           data_type == TileDataType_S32 ||
           data_type == TileDataType_S16 ||
           data_type == TileDataType_U64 ||
           data_type == TileDataType_U32 ||
           data_type == TileDataType_U16;
end;

pure func TileTTRIDataTypeSupported(data_type: TileDataType) => boolean
begin
    return data_type == TileDataType_FP64 ||
           data_type == TileDataType_FP32 ||
           data_type == TileDataType_FP16 ||
           data_type == TileDataType_S64 ||
           data_type == TileDataType_S32 ||
           data_type == TileDataType_S16 ||
           data_type == TileDataType_U64 ||
           data_type == TileDataType_U32 ||
           data_type == TileDataType_U16;
end;

pure func TileTTRIOneEncoding(data_type: TileDataType) => Word
begin
    case data_type of
        when TileDataType_FP64 =>
            return Zeros{PTO_XLEN} + 0x3ff0000000000000;
        when TileDataType_FP32 =>
            return Zeros{PTO_XLEN} + 0x3f800000;
        when TileDataType_FP16 =>
            return Zeros{PTO_XLEN} + 0x3c00;
        when TileDataType_BF16 =>
            return Zeros{PTO_XLEN} + 0x3f80;
        otherwise =>
            return Zeros{PTO_XLEN} + 1;
    end;
end;

readonly func TileOperandsLegal_TCICube(destination: TileIndex, start: Word, step2d: Word) => boolean
begin
    let tile = _Tiles[[destination]];
    let row_step = SInt(step2d[63:32]); let column_step = SInt(step2d[31:0]);
    return TileCubeDescriptorLegal(tile) && TileTCIDataTypeSupported(tile.data_type) &&
           tile.storage_kind == TileStorage_Numeric &&
           (tile.layout == TileLayout_CUBE_M16 || tile.layout == TileLayout_CUBE_M32) &&
           tile.valid_rows >= 1 && tile.valid_columns >= 1 &&
           (row_step == -1 || row_step == 0 || row_step == 1) &&
           (column_step == -1 || column_step == 0 || column_step == 1);
end;
