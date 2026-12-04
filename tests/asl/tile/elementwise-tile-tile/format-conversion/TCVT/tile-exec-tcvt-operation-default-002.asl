// PTO-TEST: {"id":"PTO-AVS-TILE-TCVT-OPERATION-DEFAULT-002","source":"asl/tile/elementwise-tile-tile/format-conversion/TCVT.asl","requirements":["PTO-TCVT-CONTRACT-001","PTO-BUNDLE-DIMENSION-DEFAULT-001"],"kind":"execution","summary":"RowMajor TCVT resolves geometry and rounding defaults from the selected conversion","pass_condition":"with omitted LB2 and RMode zero, FP32 operation values backed by U32 convert to S32 under RTZ in both columns and leave the source tag and bits intact","related_sources":["asl/block/model/dispatch/tcvt-schema.asl","asl/block/model/dispatch/numeric-control.asl"]}
func main() => integer
begin
    ResetProfileState();
    ConfigureTile(1, 128, 16, 2, 1, 2, TileDataType_U32,
        TileLayout_RowMajor);
    WriteTileElement(1, 0, 0, Zeros{PTO_XLEN} + 0x3fe00000);
    WriteTileElement(1, 0, 1, Zeros{PTO_XLEN} + 0x3fc00000);

    let started = ExecuteCommandInstruction(
        Zeros{PTO_XLEN} + 0x09b19181, 32);
    assert started == CommandExecution_Executed;
    SetBundleDataAttributeState(
        TileDataTypeToEncoding(TileDataType_S32), Zeros{5}, '11',
        Zeros{3}, Zeros{3}, FALSE, FALSE);
    _BundleDataAttributesPresent = TRUE;
    SetBundleDimension(0, Zeros{PTO_XLEN} + 2);
    AddBundleTileBinding(TRUE, 0, 1, '1111', TRUE, FALSE, 1, 0, TRUE);
    assert !_BundleDimensionPresent[[2]];

    let completed = ExecuteBundleTileOperation();
    assert completed;
    assert _LastFault == Fault_None;
    let destination = _BundleTileBindings[[0]].destination;
    assert _Tiles[[destination]].columns == 2;
    assert _Tiles[[destination]].data_type == TileDataType_S32;
    assert ReadTileElement(destination, 0, 0) == Zeros{PTO_XLEN} + 1;
    assert ReadTileElement(destination, 0, 1) == Zeros{PTO_XLEN} + 1;
    assert NumericStatusFlags() == '10000';
    assert _Tiles[[1]].data_type == TileDataType_U32;
    assert ReadTileElement(1, 0, 0) == Zeros{PTO_XLEN} + 0x3fe00000;
    return 0;
end;
