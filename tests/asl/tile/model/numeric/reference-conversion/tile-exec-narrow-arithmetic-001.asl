// PTO-TEST: {"id":"PTO-AVS-TILE-NARROW-ARITHMETIC-001","source":"asl/tile/model/numeric/reference-conversion.asl","requirements":["PTO-TILE-NARROW-ARITHMETIC-001","PTO-TADD-CONTRACT-001","PTO-TDIV-CONTRACT-001","PTO-TEXP-CONTRACT-001","PTO-TROWPROD-CONTRACT-001","PTO-TCOLEXPANDSUB-CONTRACT-001"],"kind":"execution","summary":"Tile narrow arithmetic rounds in the selected operation format and publishes its flags","pass_condition":"TF32 ADD, HF32 DIV, E5M2 EXP and SUB, and E4M3 DIV and reduction product produce independent typed result bits and sticky flags","related_sources":["asl/tile/model/execution/elementwise.asl","asl/tile/model/execution/reduction.asl","asl/tile/model/execution/expansion.asl","asl/tile/model/execution/unary.asl"]}
func PrepareNarrowBinary(data_type: TileDataType, left: Word, right: Word)
begin
    ResetProfileState();
    for index = 0 to 2 looplimit 3 do
        ConfigureTile(index as TileIndex, 128, 1, 1, 1, 1,
            data_type, TileLayout_RowMajor);
    end;
    WriteTileElement(0, 0, 0, left);
    WriteTileElement(1, 0, 0, right);
end;

func main() => integer
begin
    // TF32 1 + 2^-11 is a tie and rounds to the even carrier for 1.
    PrepareNarrowBinary(TileDataType_TF32, Zeros{PTO_XLEN} + 0x3f800000,
        Zeros{PTO_XLEN} + 0x3a000000);
    ExecuteTADD(2, 0, 1);
    assert ReadTileElement(2, 0, 0) == Zeros{PTO_XLEN} + 0x3f800000;
    assert NumericStatusFlags() == '10000';

    PrepareNarrowBinary(TileDataType_HF32, Zeros{PTO_XLEN} + 0x3f800000,
        Zeros{PTO_XLEN} + 0x40400000);
    ExecuteTDIV(2, 0, 1);
    assert ReadTileElement(2, 0, 0) == Zeros{PTO_XLEN} + 0x3eaab000;
    assert NumericStatusFlags() == '10000';

    PrepareNarrowBinary(TileDataType_E4M3, Zeros{PTO_XLEN} + 0x38,
        Zeros{PTO_XLEN} + 0x80);
    ExecuteTDIV(2, 0, 1);
    assert ReadTileElement(2, 0, 0) == Zeros{PTO_XLEN} + 0x7f;
    assert NumericStatusFlags() == '00010';

    PrepareNarrowBinary(TileDataType_E5M2, Zeros{PTO_XLEN} + 0x3c,
        Zeros{PTO_XLEN} + 0x2c);
    ExecuteTCOLEXPANDSUB(2, 0, 1);
    assert ReadTileElement(2, 0, 0) == Zeros{PTO_XLEN} + 0x3c;
    assert NumericStatusFlags() == '10000';

    // E5M2 rounds exp(1) to 2.5.
    PrepareNarrowBinary(TileDataType_E5M2, Zeros{PTO_XLEN} + 0x3c,
        Zeros{PTO_XLEN});
    ExecuteTEXP(2, 0);
    assert ReadTileElement(2, 0, 0) == Zeros{PTO_XLEN} + 0x41;
    assert NumericStatusFlags() == '10000';

    // E4M3 product 24 * 24 exceeds the finite endpoint.
    ResetProfileState();
    ConfigureTile(0, 128, 1, 2, 1, 2,
        TileDataType_E4M3, TileLayout_RowMajor);
    ConfigureTile(1, 128, 1, 1, 1, 1,
        TileDataType_E4M3, TileLayout_RowMajor);
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 0x5c);
    WriteTileElement(0, 0, 1, Zeros{PTO_XLEN} + 0x5c);
    ExecuteTROWPROD(1, 0);
    assert ReadTileElement(1, 0, 0) == Zeros{PTO_XLEN} + 0x7f;
    assert NumericStatusFlags() == '10100';
    return 0;
end;
