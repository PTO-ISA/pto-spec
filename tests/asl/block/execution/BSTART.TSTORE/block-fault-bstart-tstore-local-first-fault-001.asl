// PTO-TEST: {"id":"PTO-AVS-BLOCK-TSTORE-LOCAL-FIRST-FAULT-001","source":"asl/block/execution/BSTART.TSTORE.asl","requirements":["PTO-BSTART-TSTORE-MEMORY-001","PTO-TSTORE-MEMORY-001"],"kind":"fault","summary":"Normal Local TSTORE performs selected GM accesses in first-fault order after source preflight.","pass_condition":"A two-element crop stores its first U32 element and emits one event before the second access crosses the GM boundary.","related_sources":["asl/block/model/dispatch/tile-instruction-operands.asl","asl/tile/model/memory/load-store.asl"]}
func main() => integer
begin
    ResetProfileState();
    ConfigureTile(0, 128, 1, 4, 1, 4, TileDataType_U32,
        TileLayout_RowMajor);
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 21);
    WriteTileElement(0, 0, 1, Zeros{PTO_XLEN} + 22);
    let base = Zeros{PTO_XLEN} + 4092;
    Store(base, 4, Zeros{PTO_XLEN} + 9);
    WriteGPR(2, base);
    let started = ExecuteCommandInstruction(Zeros{64} + 0xc8111181, 32);
    SetBundleDimension(0, Zeros{PTO_XLEN} + 2);
    SetBundleDimension(2, Zeros{PTO_XLEN} + 4);
    let source = ExecuteCommandInstruction(Zeros{64} + 0x00085e13, 32);
    let address = ExecuteCommandInstruction(Zeros{64} + 0x00010013, 32);
    assert started == CommandExecution_Executed &&
           source == CommandExecution_Executed &&
           address == CommandExecution_Executed;
    StartMemoryEventCapture(0);
    let completed = ExecuteBundleTileOperation();
    assert !completed && _LastFault == Fault_DataPage;
    assert _MemoryEventCount == 1 && _Memory[[4092]] == Zeros{8} + 21;
    assert _Tiles[[0]].valid_columns == 4;
    StopMemoryEventCapture();
    return 0;
end;
