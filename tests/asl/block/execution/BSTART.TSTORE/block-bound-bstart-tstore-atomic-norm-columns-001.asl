// PTO-TEST: {"id":"PTO-AVS-BLOCK-TSTORE-ATOMIC-NORM-COLUMNS-001","source":"asl/block/execution/BSTART.TSTORE.asl","requirements":["PTO-TSTORE-STRIDED-ATOMIC-RED-001","PTO-BUNDLE-DIMENSION-DEFAULT-001"],"kind":"boundary","summary":"Atomic Local NORM TSTORE resolves omitted LB2 to one.","pass_condition":"A two-column source requires explicit Col=2, while omitted LB2 permits a one-column source and a dense one-element byte stride.","related_sources":["asl/block/model/dispatch/tlsu-atomic-tstore.asl"]}
func BindAtomicNORMColumnSource(valid_columns: integer, explicit_columns: boolean)
begin
    let started = ExecuteCommandInstruction(Zeros{64} + 0xc8111181, 32);
    let attributes = ExecuteCommandInstruction(Zeros{64} + 0x03f01023, 32);
    SetBundleDimension(0, Zeros{PTO_XLEN} + valid_columns);
    SetBundleDimension(1, Zeros{PTO_XLEN} + 2);
    if explicit_columns then
        SetBundleDimension(2, Zeros{PTO_XLEN} + valid_columns);
    end;
    let source = ExecuteCommandInstruction(Zeros{64} + 0x00085e13, 32);
    assert started == CommandExecution_Executed &&
           attributes == CommandExecution_Executed &&
           source == CommandExecution_Executed;
end;

func main() => integer
begin
    ResetProfileState();
    ConfigureTile(0, 128, 2, 2, 2, 2, TileDataType_U32,
        TileLayout_RowMajor);
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 1);
    WriteTileElement(0, 0, 1, Zeros{PTO_XLEN} + 2);
    WriteTileElement(0, 1, 0, Zeros{PTO_XLEN} + 3);
    WriteTileElement(0, 1, 1, Zeros{PTO_XLEN} + 4);
    BindAtomicNORMColumnSource(2, FALSE);
    StartMemoryEventCapture(0);
    let omitted_wide = ExecuteBundleTileOperation();
    assert !omitted_wide && _LastFault == Fault_TileLegality;
    assert _MemoryEventCount == 0;
    StopMemoryEventCapture();

    ResetProfileState();
    ConfigureTile(0, 128, 2, 2, 2, 2, TileDataType_U32,
        TileLayout_RowMajor);
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 1);
    WriteTileElement(0, 0, 1, Zeros{PTO_XLEN} + 2);
    WriteTileElement(0, 1, 0, Zeros{PTO_XLEN} + 3);
    WriteTileElement(0, 1, 1, Zeros{PTO_XLEN} + 4);
    BindAtomicNORMColumnSource(2, TRUE);
    let explicit_wide = ExecuteBundleTileOperation();
    assert explicit_wide && _LastFault == Fault_None;
    assert _Memory[[0]] == Zeros{8} + 1 && _Memory[[4]] == Zeros{8} + 2;
    assert _Memory[[8]] == Zeros{8} + 3 && _Memory[[12]] == Zeros{8} + 4;

    ResetProfileState();
    ConfigureTile(0, 128, 2, 1, 2, 1, TileDataType_U32,
        TileLayout_RowMajor);
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 5);
    WriteTileElement(0, 1, 0, Zeros{PTO_XLEN} + 6);
    BindAtomicNORMColumnSource(1, FALSE);
    let omitted_narrow = ExecuteBundleTileOperation();
    assert omitted_narrow && _LastFault == Fault_None;
    assert _Memory[[0]] == Zeros{8} + 5 && _Memory[[4]] == Zeros{8} + 6;
    return 0;
end;
