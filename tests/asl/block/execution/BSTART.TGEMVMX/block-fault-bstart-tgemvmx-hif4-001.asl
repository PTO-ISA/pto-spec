// PTO-TEST: {"id":"PTO-AVS-BLOCK-TGEMVMX-HIF4-FAULT-001","source":"asl/block/execution/BSTART.TGEMVMX.asl","requirements":["PTO-CUBE-MATRIX-SCALE-001","PTO-BSTART-TGEMVMX-CONTRACT-001"],"kind":"fault","summary":"Decoded TGEMVMX keeps HiF4X2 outside its primary types","pass_condition":"HiF4X2 on either primary side faults before destination allocation even with a matching group-64 scale descriptor","related_sources":["asl/block/model/dispatch/cube-tmatmul.asl","asl/tile/model/legality/matrix-functions.asl"]}

func CheckGEMVMXHiF4Primary(left_hif4: boolean)
begin
    ResetProfileState();
    let left_type = if left_hif4 then TileDataType_HiF4X2
        else TileDataType_E4M3;
    let right_type = if left_hif4 then TileDataType_E4M3
        else TileDataType_HiF4X2;
    let left_ready = ConfigureCubeTileForMask(
        1, 128, 1, 1, left_type, TileLayout_CUBE_M16, '1111');
    let left_scale_ready = ConfigureCubeTileForMask(
        2, 128, 1, 1, TileMXScaleCarrierType(left_type),
        TileLayout_CUBE_M32, '1111');
    let right_ready = ConfigureCubeTileForMask(
        3, 128, 1, 1, right_type, TileLayout_CUBE_N8, '1111');
    let right_scale_ready = ConfigureCubeTileForMask(
        4, 128, 1, 1, TileMXScaleCarrierType(right_type),
        TileLayout_CUBE_M32, '1111');
    assert left_ready && left_scale_ready && right_ready &&
           right_scale_ready;
    WriteTileElement(1, 0, 0, Zeros{PTO_XLEN});
    WriteTileElement(2, 0, 0, Zeros{PTO_XLEN});
    WriteTileElement(3, 0, 0, Zeros{PTO_XLEN});
    WriteTileElement(4, 0, 0, Zeros{PTO_XLEN});
    let capacity_before = TileCapacityInUse();

    var start: bits(64) = Zeros{64} + 0x01431181;
    start[31:27] = TileDataTypeToEncoding(left_type);
    let started = ExecuteCommandInstruction(start, 32);
    assert started == CommandExecution_Executed;
    SetBundleDataAttributeState(TileDataTypeToEncoding(right_type),
        Zeros{5}, Zeros{2}, Zeros{3}, Zeros{3}, FALSE, FALSE);
    _BundleDataAttributesPresent = TRUE;
    SetBundleFixedPointAttributeState(
        Zeros{6}, Zeros{3}, Zeros{4}, FALSE, FALSE, FALSE, FALSE);
    AddBundleTileBinding(
        FALSE, 0, 0, '1111', TRUE, TRUE, 1, 2, FALSE);
    AddBundleTileBinding(
        TRUE, 0, 1, '1111', TRUE, TRUE, 3, 4, TRUE);

    let completed = ExecuteBundleTileOperation();
    assert !completed && _LastFault == Fault_TileLegality;
    assert !_BundleTileBindings[[1]].destination_allocated_by_bundle;
    assert TileCapacityInUse() == capacity_before;
end;

func main() => integer
begin
    CheckGEMVMXHiF4Primary(TRUE);
    CheckGEMVMXHiF4Primary(FALSE);
    return 0;
end;
