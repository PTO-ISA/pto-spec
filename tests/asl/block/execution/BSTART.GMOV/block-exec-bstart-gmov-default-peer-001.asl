// PTO-TEST: {"id":"PTO-AVS-BLOCK-GMOV-DEFAULT-PEER-001","source":"asl/block/execution/BSTART.GMOV.asl","requirements":["PTO-BSTART-GMOV-COLLECTIVE-001","PTO-GMOV-CORE4-PEER-001"],"kind":"execution","summary":"An encoded GMOV with omitted B.IOR selects PE0 in all four streams.","pass_condition":"PE2 can copy PE0's private source with no B.IOR and an explicit effective-one dimension through the Core4 preflight.","related_sources":["asl/block/model/dispatch/tlsu-gmov.asl"]}
func main() => integer
begin
    ResetProfileState();
    let launched = LaunchKernelInvocation(0, Zeros{PTO_XLEN} + 0x200);
    assert launched == KernelLifecycle_Started;
    SelectExecutionContext(0, 0);
    var source_mask = Zeros{4};
    source_mask[PTOPEMaskBitOfPEIdentity(0)] = '1';
    ConfigureTileForMask(0, 128, 1, 128, 1, 1, TileDataType_U8,
        TileLayout_RowMajor, source_mask);
    InstallRelativeTileFixture(0, 0);
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + 0x5a);

    SelectExecutionContext(0, 2);
    let started = ExecuteCommandInstruction(Zeros{64} + 0xd8d11181, 32);
    SetBundleDimension(2, Zeros{PTO_XLEN} + 1);
    let binding = ExecuteCommandInstruction(Zeros{64} + 0x0008de13, 32);
    assert started == CommandExecution_Executed &&
           binding == CommandExecution_Executed;
    let completed = ExecuteBundleTileOperation();
    assert completed && _LastFault == Fault_None;
    let destination = _BundleTileBindings[[0]].destination;
    assert _Tiles[[destination]].allocated;
    assert ReadTileElement(destination, 0, 0) == Zeros{PTO_XLEN} + 0x5a;
    return 0;
end;
