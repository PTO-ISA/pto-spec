// PTO-TEST: {"id":"PTO-AVS-BLOCK-TSTORE-LOCAL-RECTANGLE-001","source":"asl/block/execution/BSTART.TSTORE.asl","requirements":["PTO-BSTART-TSTORE-MEMORY-001","PTO-TSTORE-MEMORY-001","PTO-BUNDLE-DIMENSION-DEFAULT-001"],"kind":"execution","summary":"Normal Local TSTORE validates and snapshots the requested top-left rectangle.","pass_condition":"A 1x2 request on a 2x4 source writes exactly two elements. Undefined selected elements and an omitted Col with ValidCol=2 fault before memory effects.","related_sources":["asl/block/model/dispatch/tile-instruction-operands.asl","asl/tile/model/memory/load-store.asl"]}
func BindNormalTStoreRectangle(explicit_columns: boolean)
begin
    let started = ExecuteCommandInstruction(Zeros{64} + 0xc8111181, 32);
    SetBundleDimension(0, Zeros{PTO_XLEN} + 2);
    SetBundleDimension(1, Zeros{PTO_XLEN} + 1);
    if explicit_columns then
        SetBundleDimension(2, Zeros{PTO_XLEN} + 4);
    end;
    let source = ExecuteCommandInstruction(Zeros{64} + 0x00085e13, 32);
    assert started == CommandExecution_Executed &&
           source == CommandExecution_Executed;
end;

func main() => integer
begin
    ResetProfileState();
    ConfigureTile(0, 128, 2, 4, 2, 4, TileDataType_U32,
        TileLayout_RowMajor);
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 5);
    WriteTileElement(0, 0, 1, Zeros{PTO_XLEN} + 7);
    WriteTileElement(0, 0, 2, Zeros{PTO_XLEN} + 9);
    WriteTileElement(0, 1, 0, Zeros{PTO_XLEN} + 11);
    _Memory[[8]] = Zeros{8} + 0xa5;
    _Memory[[16]] = Zeros{8} + 0x5a;
    BindNormalTStoreRectangle(TRUE);
    StartMemoryEventCapture(0);
    let cropped = ExecuteBundleTileOperation();
    assert cropped && _LastFault == Fault_None && _MemoryEventCount == 2;
    assert _Memory[[0]] == Zeros{8} + 5 && _Memory[[4]] == Zeros{8} + 7;
    assert _Memory[[8]] == Zeros{8} + 0xa5 && _Memory[[16]] == Zeros{8} + 0x5a;
    assert _Tiles[[0]].valid_rows == 2 && _Tiles[[0]].valid_columns == 4;
    StopMemoryEventCapture();

    ResetProfileState();
    ConfigureTile(0, 128, 2, 4, 2, 4, TileDataType_U32,
        TileLayout_RowMajor);
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 5);
    BindNormalTStoreRectangle(TRUE);
    StartMemoryEventCapture(0);
    let undefined_selected = ExecuteBundleTileOperation();
    assert !undefined_selected && _LastFault == Fault_TileLegality;
    assert _MemoryEventCount == 0;
    StopMemoryEventCapture();

    ResetProfileState();
    ConfigureTile(0, 128, 1, 2, 1, 2, TileDataType_U32,
        TileLayout_RowMajor);
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 5);
    WriteTileElement(0, 0, 1, Zeros{PTO_XLEN} + 7);
    BindNormalTStoreRectangle(FALSE);
    StartMemoryEventCapture(0);
    let omitted_columns = ExecuteBundleTileOperation();
    assert !omitted_columns && _LastFault == Fault_TileLegality;
    assert _MemoryEventCount == 0;
    StopMemoryEventCapture();

    ResetProfileState();
    ConfigureTile(0, 128, 4, 4, 1, 4, TileDataType_U64,
        TileLayout_RowMajor);
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 5);
    WriteTileElement(0, 0, 1, Zeros{PTO_XLEN} + 7);
    _Memory[[0]] = Zeros{8} + 0xa5;
    BindNormalTStoreRectangle(TRUE);
    StartMemoryEventCapture(0);
    let mismatched_type = ExecuteBundleTileOperation();
    assert !mismatched_type && _LastFault == Fault_TileLegality;
    assert _MemoryEventCount == 0 && _Memory[[0]] == Zeros{8} + 0xa5;
    assert _Tiles[[0]].data_type == TileDataType_U64;
    StopMemoryEventCapture();
    return 0;
end;
