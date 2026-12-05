// PTO-TEST: {"id":"PTO-AVS-BLOCK-SHARED-CUBE-SCALE-CONTROL-ZERO-004","source":"asl/block/model/dispatch/shared-cube-matrix.asl","requirements":["PTO-CUBE-MATRIX-SCALE-001","PTO-CUBE-SHARED-TRANSPOSE-001"],"kind":"execution","summary":"Shared Matrix-MX control zero maps independently bound scale majors.","pass_condition":"TransA=TransB=0 with E4M3/E5M2 K=64, encoded one primaries, and non-unity independent [M,G] and [N,G] E8M0 scales produces FP32 [[128,32],[512,128]].","related_sources":["asl/block/model/dispatch/cube-tmatmul.asl"]}
func main() => integer
begin
    ResetProfileState();
    ConfigureTileForMask(10, 128, 2, 64, 2, 64,
        TileDataType_E4M3, TileLayout_RowMajor, '1111');
    ConfigureTileForMask(11, 128, 2, 2, 2, 2,
        TileDataType_E8M0, TileLayout_RowMajor, '1111');
    ConfigureTileForMask(12, 128, 2, 64, 2, 64,
        TileDataType_E5M2, TileLayout_RowMajor, '1111');
    ConfigureTileForMask(13, 128, 2, 2, 2, 2,
        TileDataType_E8M0, TileLayout_RowMajor, '1111');
    for row = 0 to 1 looplimit 2 do
        for inner = 0 to 63 looplimit 64 do
            // E4M3 0x38 and E5M2 0x3c both encode +1.0.
            WriteTileElement(10, row, inner, Zeros{PTO_XLEN} + 0x38);
            WriteTileElement(12, row, inner, Zeros{PTO_XLEN} + 0x3c);
        end;
    end;
    // Control zero stores AScale and BScale in their [major,group] forms.
    // E8M0 code e scales by 2^(e-127). AScale is [[1,2],[4,8]].
    WriteTileElement(11, 0, 0, Zeros{PTO_XLEN} + 0x7f);
    WriteTileElement(11, 0, 1, Zeros{PTO_XLEN} + 0x80);
    WriteTileElement(11, 1, 0, Zeros{PTO_XLEN} + 0x81);
    WriteTileElement(11, 1, 1, Zeros{PTO_XLEN} + 0x82);
    // BScale is [[2,1],[1/2,1/4]] in physical [N,G] order.
    WriteTileElement(13, 0, 0, Zeros{PTO_XLEN} + 0x80);
    WriteTileElement(13, 0, 1, Zeros{PTO_XLEN} + 0x7f);
    WriteTileElement(13, 1, 0, Zeros{PTO_XLEN} + 0x7e);
    WriteTileElement(13, 1, 1, Zeros{PTO_XLEN} + 0x7d);
    InstallSharedTile((Zeros{6} + 44) as SharedTileID,
        _Tiles[[10]], '1111');
    InstallSharedTile((Zeros{6} + 45) as SharedTileID,
        _Tiles[[11]], '1111');
    InstallSharedTile((Zeros{6} + 46) as SharedTileID,
        _Tiles[[12]], '1111');
    InstallSharedTile((Zeros{6} + 47) as SharedTileID,
        _Tiles[[13]], '1111');

    var start: bits(64) = Zeros{64} + 0x00431181;
    start[31:27] = Zeros{5} + 7;
    let started = ExecuteCommandInstruction(start, 32);
    assert started == CommandExecution_Executed;
    SetBundleDataAttributeState(
        Zeros{5} + 8, Zeros{5}, Zeros{2}, Zeros{3}, Zeros{3},
        FALSE, FALSE);
    _BundleDataAttributesPresent = TRUE;
    SetBundleFixedPointAttributeState(
        Zeros{6}, Zeros{3}, Zeros{4}, FALSE, FALSE, FALSE, FALSE,
        FALSE, FALSE, FALSE);
    SetBundleDimension(0, Zeros{PTO_XLEN} + 2);
    SetBundleDimension(1, Zeros{PTO_XLEN} + 2);
    SetBundleDimension(2, Zeros{PTO_XLEN} + 64);
    BindBundleSharedIO((Zeros{6} + 44) as SharedTileID, 0, '1111');
    BindBundleSharedIO((Zeros{6} + 45) as SharedTileID, 0, '1111');
    BindBundleSharedIO((Zeros{6} + 46) as SharedTileID, 0, '1111');
    BindBundleSharedIO((Zeros{6} + 47) as SharedTileID, 0, '1111');
    AddBundleTileBinding(
        TRUE, 0, 1, '1111', FALSE, FALSE, 0, 0, TRUE);

    let completed = ExecuteBundleTileOperation();
    assert completed && _LastFault == Fault_None;
    let destination = BundleMatrixDestinationAt(0);
    // Each scale group contributes 32 identical products:
    // [[32*(1*2+2*1), 32*(1*1/2+2*1/4)],
    //  [32*(4*2+8*1), 32*(4*1/2+8*1/4)]].
    assert ReadTileElement(destination, 0, 0) ==
        Zeros{PTO_XLEN} + 0x43000000; // FP32 128
    assert ReadTileElement(destination, 0, 1) ==
        Zeros{PTO_XLEN} + 0x42000000; // FP32 32
    assert ReadTileElement(destination, 1, 0) ==
        Zeros{PTO_XLEN} + 0x44000000; // FP32 512
    assert ReadTileElement(destination, 1, 1) ==
        Zeros{PTO_XLEN} + 0x43000000; // FP32 128
    return 0;
end;
