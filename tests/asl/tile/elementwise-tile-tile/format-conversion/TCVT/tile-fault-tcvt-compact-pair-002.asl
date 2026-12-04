// PTO-TEST: {"id":"PTO-AVS-TILE-TCVT-COMPACT-PAIR-002","source":"asl/tile/elementwise-tile-tile/format-conversion/TCVT.asl","requirements":["PTO-TCVT-CONTRACT-001"],"kind":"fault","summary":"TCVT does not admit assigned compact formats without a conversion profile","pass_condition":"E3M2 to FP32 faults before allocating a destination or modifying the source or status","related_sources":["asl/block/model/dispatch/tcvt-schema.asl","asl/tile/model/numeric/e8m0-conversion.asl"]}
func main() => integer
begin
    ResetProfileState();
    ConfigureTile(1, 128, 64, 2, 1, 2, TileDataType_E3M2,
        TileLayout_RowMajor);
    let source_value = Zeros{PTO_XLEN} + 0x0c;
    WriteTileElement(1, 0, 0, source_value);
    WriteTileElement(1, 0, 1, source_value);
    let capacity_before = TileCapacityInUse();
    let status_before = NumericStatusFlags();

    let started = ExecuteCommandInstruction(
        Zeros{PTO_XLEN} + 0x49b19181, 32);
    assert started == CommandExecution_Executed;
    SetBundleDataAttributeState(
        TileDataTypeToEncoding(TileDataType_FP32), Zeros{5}, '11',
        Zeros{3}, Zeros{3}, FALSE, FALSE);
    _BundleDataAttributesPresent = TRUE;
    SetBundleDimension(0, Zeros{PTO_XLEN} + 2);
    SetBundleDimension(2, Zeros{PTO_XLEN} + 2);
    AddBundleTileBinding(TRUE, 0, 3, '1111', TRUE, FALSE, 1, 0, TRUE);

    let completed = ExecuteBundleTileOperation();
    assert !completed;
    assert _LastFault == Fault_TileLegality;
    assert !_BundleTileBindings[[0]].destination_allocated_by_bundle;
    assert TileCapacityInUse() == capacity_before;
    assert NumericStatusFlags() == status_before;
    assert ReadTileElement(1, 0, 0) == source_value;
    return 0;
end;
