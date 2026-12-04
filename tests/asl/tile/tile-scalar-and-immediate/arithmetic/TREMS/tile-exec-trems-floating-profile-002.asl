// PTO-TEST: {"id":"PTO-AVS-TILE-TREMS-FLOATING-PROFILE-002","source":"asl/tile/tile-scalar-and-immediate/arithmetic/TREMS.asl","requirements":["PTO-INST-TILE-TREMS","PTO-TREMS-CONTRACT-001","PTO-TREM-CONTRACT-001","PTO-TILE-FLOAT-MODULO-001"],"kind":"execution","summary":"TREM and TREMS share the binary32 floor modulo profile","pass_condition":"both forms produce the same exact floor results, special encodings and sticky numeric flags","related_sources":["asl/tile/elementwise-tile-tile/transcendental/TREM.asl","asl/tile/model/numeric/reference-conversion.asl"]}
func CheckFloatingModulo(dividend: Word, divisor: Word,
                         expected: Word, flags: bits(5))
begin
    ResetProfileState();
    for index = 0 to 3 looplimit 4 do
        ConfigureTile(index as TileIndex, 128, 8, 1, 1, 1,
            TileDataType_FP32, TileLayout_RowMajor);
    end;
    WriteTileElement(0, 0, 0, dividend);
    WriteTileElement(1, 0, 0, divisor);
    RecordNumericStatusFlags('00010');

    ExecuteTREM(2, 0, 1);
    assert ReadTileElement(2, 0, 0) == expected;
    assert NumericStatusFlags() == ('00010' OR flags);

    ResetProfileState();
    ConfigureTile(0, 128, 8, 1, 1, 1,
        TileDataType_FP32, TileLayout_RowMajor);
    ConfigureTile(3, 128, 8, 1, 1, 1,
        TileDataType_FP32, TileLayout_RowMajor);
    WriteTileElement(0, 0, 0, dividend);
    RecordNumericStatusFlags('00010');

    ExecuteTREMS(3, 0, divisor);
    assert ReadTileElement(3, 0, 0) == expected;
    assert NumericStatusFlags() == ('00010' OR flags);
end;

func main() => integer
begin
    // Floor quotient gives +1 for -5 mod +3 and -1 for +5 mod -3.
    CheckFloatingModulo(Zeros{PTO_XLEN} + 0xc0a00000,
        Zeros{PTO_XLEN} + 0x40400000, Zeros{PTO_XLEN} + 0x3f800000, '00000');
    CheckFloatingModulo(Zeros{PTO_XLEN} + 0x40a00000,
        Zeros{PTO_XLEN} + 0xc0400000, Zeros{PTO_XLEN} + 0xbf800000, '00000');

    // The exact result for -2^-149 mod +1 rounds to +1 with NX.
    CheckFloatingModulo(Zeros{PTO_XLEN} + 0x80000001,
        Zeros{PTO_XLEN} + 0x3f800000, Zeros{PTO_XLEN} + 0x3f800000, '10000');

    CheckFloatingModulo(Zeros{PTO_XLEN} + 0x80000000,
        Zeros{PTO_XLEN} + 0x40400000, Zeros{PTO_XLEN} + 0x80000000, '00000');
    CheckFloatingModulo(Zeros{PTO_XLEN} + 0xc0a00000,
        Zeros{PTO_XLEN} + 0x7f800000, Zeros{PTO_XLEN} + 0xc0a00000, '00000');
    CheckFloatingModulo(Zeros{PTO_XLEN} + 0x7f800000,
        Zeros{PTO_XLEN} + 0x40400000, Zeros{PTO_XLEN} + 0x7fc00000, '00001');
    CheckFloatingModulo(Zeros{PTO_XLEN} + 0x40a00000,
        Zeros{PTO_XLEN}, Zeros{PTO_XLEN} + 0x7fc00000, '00001');
    CheckFloatingModulo(Zeros{PTO_XLEN} + 0x7fc00001,
        Zeros{PTO_XLEN} + 0x40400000, Zeros{PTO_XLEN} + 0x7fc00000, '00000');
    CheckFloatingModulo(Zeros{PTO_XLEN} + 0x7f800001,
        Zeros{PTO_XLEN} + 0x40400000, Zeros{PTO_XLEN} + 0x7fc00000, '00001');
    return 0;
end;
