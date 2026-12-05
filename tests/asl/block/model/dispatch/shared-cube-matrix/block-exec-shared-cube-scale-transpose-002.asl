// PTO-TEST: {"id":"PTO-AVS-BLOCK-SHARED-CUBE-SCALE-TRANSPOSE-002","source":"asl/block/model/dispatch/shared-cube-matrix.asl","requirements":["PTO-CUBE-MATRIX-SCALE-001","PTO-CUBE-SHARED-TRANSPOSE-001"],"kind":"execution","summary":"Shared Matrix transpose changes only primary data while canonical non-uniform scales remain K-group-major for non-square dimensions.","pass_condition":"TransA=TransB=1 accepts axis-sensitive encoded A [K,M] and B [K,N] primaries with canonical ScaleA [M,G_A] and ScaleB [N,G_B], producing the independently derived FP32 4x4 result.","related_sources":["asl/block/model/dispatch/cube-tmatmul.asl"]}

pure func TransposedLeftPrimary(column: integer {0..3}) => Word
begin
    case column of
        when 0 => return Zeros{PTO_XLEN} + 0x38; // E4M3 1
        when 1 => return Zeros{PTO_XLEN} + 0x40; // E4M3 2
        when 2 => return Zeros{PTO_XLEN} + 0x30; // E4M3 1/2
        when 3 => return Zeros{PTO_XLEN} + 0x48; // E4M3 4
        otherwise => unreachable;
    end;
end;

pure func TransposedRightPrimary(column: integer {0..3}) => Word
begin
    case column of
        when 0 => return Zeros{PTO_XLEN} + 0x3c; // E5M2 1
        when 1 => return Zeros{PTO_XLEN} + 0x38; // E5M2 1/2
        when 2 => return Zeros{PTO_XLEN} + 0x40; // E5M2 2
        when 3 => return Zeros{PTO_XLEN} + 0x44; // E5M2 4
        otherwise => unreachable;
    end;
end;

pure func TransposedLeftScale(row: integer {0..3},
                              group: integer {0..1}) => Word
begin
    if row == 0 then return Zeros{PTO_XLEN} +
        (if group == 0 then 0x7f else 0x80); end; // [1,2]
    if row == 1 then return Zeros{PTO_XLEN} +
        (if group == 0 then 0x80 else 0x7f); end; // [2,1]
    if row == 2 then return Zeros{PTO_XLEN} +
        (if group == 0 then 0x81 else 0x7e); end; // [4,1/2]
    return Zeros{PTO_XLEN} +
        (if group == 0 then 0x7e else 0x81);       // [1/2,4]
end;

pure func TransposedRightScale(row: integer {0..3},
                               group: integer {0..1}) => Word
begin
    if row == 0 then return Zeros{PTO_XLEN} + 0x7f; end; // [1,1]
    if row == 1 then return Zeros{PTO_XLEN} +
        (if group == 0 then 0x80 else 0x7e); end; // [2,1/2]
    if row == 2 then return Zeros{PTO_XLEN} +
        (if group == 0 then 0x7e else 0x80); end; // [1/2,2]
    return Zeros{PTO_XLEN} +
        (if group == 0 then 0x81 else 0x7d);       // [4,1/4]
end;

func main() => integer
begin
    ResetProfileState();
    ConfigureTileForMask(10, 512, 128, 4, 64, 4,
        TileDataType_E4M3, TileLayout_RowMajor, '1111');
    ConfigureTileForMask(11, 128, 64, 2, 4, 2,
        TileDataType_E8M0, TileLayout_RowMajor, '1111');
    ConfigureTileForMask(12, 512, 128, 4, 64, 4,
        TileDataType_E5M2, TileLayout_RowMajor, '1111');
    ConfigureTileForMask(13, 128, 64, 2, 4, 2,
        TileDataType_E8M0, TileLayout_RowMajor, '1111');
    for row = 0 to 63 looplimit 64 do
        for column = 0 to 3 looplimit 4 do
            // Transposed A primary is physically [K,M].
            WriteTileElement(10, row, column,
                TransposedLeftPrimary(column));
        end;
        // Transposed B primary is physically [K,N].
        for column = 0 to 3 looplimit 4 do
            WriteTileElement(12, row, column,
                TransposedRightPrimary(column));
        end;
    end;
    // Shared ScaleA is always physically [M,G_A] with M=4 and G_A=2.
    for row = 0 to 3 looplimit 4 do
        for group = 0 to 1 looplimit 2 do
            WriteTileElement(11, row, group,
                TransposedLeftScale(row, group));
        end;
    end;
    // Shared ScaleB is always physically [N,G_B], representing ScaleB[g,n],
    // with N=4 and G_B=2.
    for row = 0 to 3 looplimit 4 do
        for group = 0 to 1 looplimit 2 do
            WriteTileElement(13, row, group,
                TransposedRightScale(row, group));
        end;
    end;

    InstallSharedTile((Zeros{6} + 44) as SharedTileID, _Tiles[[10]], '1111');
    InstallSharedTile((Zeros{6} + 45) as SharedTileID, _Tiles[[11]], '1111');
    InstallSharedTile((Zeros{6} + 46) as SharedTileID, _Tiles[[12]], '1111');
    InstallSharedTile((Zeros{6} + 47) as SharedTileID, _Tiles[[13]], '1111');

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
        TRUE, TRUE, FALSE);
    SetBundleDimension(0, Zeros{PTO_XLEN} + 4);
    SetBundleDimension(1, Zeros{PTO_XLEN} + 4);
    SetBundleDimension(2, Zeros{PTO_XLEN} + 64);
    BindBundleSharedIO((Zeros{6} + 44) as SharedTileID, 0, '1111');
    BindBundleSharedIO((Zeros{6} + 45) as SharedTileID, 0, '1111');
    BindBundleSharedIO((Zeros{6} + 46) as SharedTileID, 0, '1111');
    BindBundleSharedIO((Zeros{6} + 47) as SharedTileID, 0, '1111');
    AddBundleTileBinding(
        TRUE, 0, 2, '1111', FALSE, FALSE, 0, 0, TRUE);
    assert BundleMatrixSharedSourcesReady(4);
    assert BundleMatrixSharedSchemasLegal(
        4, TileDataType_E4M3, TileDataType_E5M2, 4, 4, 64, 4);
    let debug_left = MaterializeBundleSharedMatrixLeftPrimary(
        0, 4, 64, TileDataType_E4M3, TRUE, 0);
    let debug_left_scale = MaterializeBundleSharedMatrixLeftScale(
        1, 4, 64, TileDataType_E4M3, 0);
    let debug_right = MaterializeBundleSharedMatrixPrimary(
        2, 64, 4, TileDataType_E5M2, TRUE, 0);
    let debug_right_scale = MaterializeBundleSharedMatrixPrimary(
        3, 2, 4, TileDataType_E8M0, FALSE, 0);
    assert BundleMatrixCooperativeScalesLegal(
        debug_left, debug_left_scale, TRUE, TRUE,
        debug_right, debug_right_scale, TRUE,
        TileDataType_E4M3, TileDataType_E5M2);
    let completed = ExecuteBundleTileOperation();
    assert completed && _LastFault == Fault_None;
    let destination = BundleMatrixDestinationAt(0);
    assert _Tiles[[destination]].valid_rows == 4;
    assert _Tiles[[destination]].valid_columns == 4;
    // For each (m,n), 32 terms use each K group:
    // 32*A[m]*B[n]*(AScale[m,0]*BScale[n,0] +
    //                AScale[m,1]*BScale[n,1]).
    assert ReadTileElement(destination, 0, 0) == Zeros{PTO_XLEN} + 0x42c00000;
    assert ReadTileElement(destination, 0, 1) == Zeros{PTO_XLEN} + 0x42400000;
    assert ReadTileElement(destination, 0, 2) == Zeros{PTO_XLEN} + 0x43900000;
    assert ReadTileElement(destination, 0, 3) == Zeros{PTO_XLEN} + 0x44100000;
    assert ReadTileElement(destination, 1, 0) == Zeros{PTO_XLEN} + 0x43400000;
    assert ReadTileElement(destination, 1, 1) == Zeros{PTO_XLEN} + 0x43100000;
    assert ReadTileElement(destination, 1, 2) == Zeros{PTO_XLEN} + 0x43c00000;
    assert ReadTileElement(destination, 1, 3) == Zeros{PTO_XLEN} + 0x45040000;
    assert ReadTileElement(destination, 2, 0) == Zeros{PTO_XLEN} + 0x42900000;
    assert ReadTileElement(destination, 2, 1) == Zeros{PTO_XLEN} + 0x42840000;
    assert ReadTileElement(destination, 2, 2) == Zeros{PTO_XLEN} + 0x42c00000;
    assert ReadTileElement(destination, 2, 3) == Zeros{PTO_XLEN} + 0x44810000;
    assert ReadTileElement(destination, 3, 0) == Zeros{PTO_XLEN} + 0x44100000;
    assert ReadTileElement(destination, 3, 1) == Zeros{PTO_XLEN} + 0x43400000;
    assert ReadTileElement(destination, 3, 2) == Zeros{PTO_XLEN} + 0x45040000;
    assert ReadTileElement(destination, 3, 3) == Zeros{PTO_XLEN} + 0x44c00000;
    assert SharedTileRecord((Zeros{6} + 44) as SharedTileID).published;
    assert SharedTileRecord((Zeros{6} + 45) as SharedTileID).published;
    return 0;
end;
