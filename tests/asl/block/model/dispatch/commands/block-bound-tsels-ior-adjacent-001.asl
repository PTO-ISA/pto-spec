// PTO-TEST: {"id":"PTO-AVS-BLOCK-TSELS-IOR-ADJACENT-001","source":"asl/block/model/dispatch/commands.asl","requirements":["PTO-B-IOR-BINDING-001","PTO-TSELS-CONTRACT-001"],"kind":"boundary","summary":"Decoded Local CUBE TSELS two-record GPR ExecutionMask placement","pass_condition":"the contiguous final flagged B.IOR binds and TSELS produces the expected result","related_sources":["asl/block/operands/B.IOR.asl","asl/block/model/dispatch/scalar-schema.asl"]}
func main() => integer
begin
    ResetProfileState();
    let source_ready = ConfigureCubeTile(
        10, 128, 1, 2, TileDataType_U8, TileLayout_CUBE_M16);
    assert source_ready;
    InstallRelativeTileFixture(10, 10);
    WriteTileElement(10, 0, 0, Zeros{PTO_XLEN} + 20);
    WriteTileElement(10, 0, 1, Zeros{PTO_XLEN} + 21);
    MarkTileValidRegionDefined(10);
    WritePEGPR(0, 2, Zeros{PTO_XLEN} + 0x10001);
    WritePEGPR(0, 4, Zeros{PTO_XLEN} + 7);
    WritePEGPR(0, 5, Zeros{PTO_XLEN} + 0x10000);
    let start = ExecuteCommandInstruction(Zeros{64} + 0xdba19181, 32);
    assert start == CommandExecution_Executed;
    let attributes = ExecuteCommandInstruction(Zeros{64} + 0x01f03023, 32);
    assert attributes == CommandExecution_Executed;
    let columns = ExecuteCommandInstruction(Zeros{64} + 0x00200043, 32);
    assert columns == CommandExecution_Executed;
    let rows = ExecuteCommandInstruction(Zeros{64} + 0x00101043, 32);
    assert rows == CommandExecution_Executed;
    let dim2 = ExecuteCommandInstruction(Zeros{64} + 0x00202043, 32);
    assert dim2 == CommandExecution_Executed;
    let tile_binding = ExecuteCommandInstruction(Zeros{64} + 0x00a8d213, 32);
    assert tile_binding == CommandExecution_Executed;
    let first = ExecuteCommandInstruction(Zeros{64} + 0x20310013, 32);
    assert first == CommandExecution_Executed;
    let second = ExecuteCommandInstruction(Zeros{64} + 0x04628013, 32);
    assert second == CommandExecution_Executed;
    let completed = ExecuteBundleTileOperation();
    assert completed && _LastFault == Fault_None;
    assert ReadTileElement(_BundleTileBindings[[0]].destination, 0, 1) ==
        Zeros{PTO_XLEN} + 21;
    return 0;
end;
