// PTO-TEST: {"id":"PTO-AVS-TILE-TDIVS-ORDER-001","source":"asl/tile/tile-scalar-and-immediate/arithmetic/TDIVS.asl","requirements":["PTO-INST-TILE-TDIVS"],"kind":"execution","summary":"TDIVS divides the Tile element by the scalar in source-first order","pass_condition":"U16 values nine and sixty-five thousand five hundred thirty-five divided by scalar two produce four and thirty-two thousand seven hundred sixty-seven","related_sources":["asl/tile/model/execution/elementwise.asl"]}
func main() => integer
begin
    ResetProfileState();
    ConfigureTile(
        0,
        128,
        8,
        2,
        1,
        2,
        TileDataType_U16,
        TileLayout_RowMajor);
    ConfigureTile(
        1,
        128,
        8,
        2,
        1,
        2,
        TileDataType_U16,
        TileLayout_RowMajor);
    WriteTileElement(
        0,
        0,
        0,
        Zeros{PTO_XLEN} + 9);
    WriteTileElement(
        0,
        0,
        1,
        Zeros{PTO_XLEN} + 65535);

    ExecuteTDIVS(
        1,
        0,
        Zeros{PTO_XLEN} + 2);

    assert ReadTileElement(1, 0, 0) == Zeros{PTO_XLEN} + 4;
    assert ReadTileElement(1, 0, 1) == Zeros{PTO_XLEN} + 32767;
    assert ReadTileElement(0, 0, 0) == Zeros{PTO_XLEN} + 9;
    return 0;
end;
