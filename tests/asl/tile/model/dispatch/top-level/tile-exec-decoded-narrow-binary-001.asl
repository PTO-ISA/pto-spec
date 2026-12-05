// PTO-TEST: {"id":"PTO-AVS-TILE-DECODED-NARROW-BINARY-001","source":"asl/tile/model/dispatch/top-level.asl","requirements":["PTO-TILE-NARROW-ARITHMETIC-001","PTO-NUMERIC-STATUS-STICKY-001","PTO-TADD-CONTRACT-001","PTO-TDIV-CONTRACT-001"],"kind":"execution","summary":"Decoded narrow TADD and TDIV retain sticky flags across instruction boundaries","pass_condition":"Decoded TF32 TADD rounds a tie to one and sets NX; decoded E4M3 TDIV returns canonical NaN and sets DZ without clearing NX","related_sources":["asl/tile/elementwise-tile-tile/arithmetic/TADD.asl","asl/tile/elementwise-tile-tile/transcendental/TDIV.asl"]}
func main() => integer
begin
    ResetProfileState();
    for index = 0 to 2 looplimit 3 do
        ConfigureTile(index as TileIndex, 128, 1, 1, 1, 1,
            TileDataType_TF32, TileLayout_RowMajor);
    end;
    let tf32_one = Zeros{PTO_XLEN} + 0x3f800000;
    let tf32_half_ulp_at_one = Zeros{PTO_XLEN} + 0x3a000000;
    WriteTileElement(0, 0, 0, tf32_one);
    WriteTileElement(1, 0, 0, tf32_half_ulp_at_one);

    var operands = DefaultTileInstructionOperands();
    operands.source0 = 0;
    operands.source1 = 1;
    operands.destination0 = 2;
    let (add_status, -) = ExecuteTileInstruction(
        TileDecode_TEPL, Zeros{12} + 0x000, operands);
    assert add_status == TileExecution_Executed;
    assert ReadTileElement(2, 0, 0) == tf32_one;
    assert ReadTileElement(1, 0, 0) == tf32_half_ulp_at_one;
    assert NumericStatusFlags() == '10000';

    for index = 0 to 2 looplimit 3 do
        ConfigureTile(index as TileIndex, 128, 1, 1, 1, 1,
            TileDataType_E4M3, TileLayout_RowMajor);
    end;
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 0x38);
    WriteTileElement(1, 0, 0, Zeros{PTO_XLEN} + 0x80);
    let (divide_status, -) = ExecuteTileInstruction(
        TileDecode_TEPL, Zeros{12} + 0x003, operands);
    assert divide_status == TileExecution_Executed;
    assert _LastFault == Fault_None;
    assert ReadTileElement(2, 0, 0) == Zeros{PTO_XLEN} + 0x7f;
    assert NumericStatusFlags() == '10010';
    return 0;
end;
