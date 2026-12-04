// PTO-TEST: {"id":"PTO-AVS-BLOCK-IOT-FIFTH-BINDING-001","source":"asl/block/model/dispatch/commands.asl","requirements":["PTO-B-IOT-STREAM-001"],"kind":"boundary","summary":"Decoded Local B.IOT effective-record boundary","pass_condition":"the fifth participating B.IOT faults before appending, even with the stream still open","related_sources":["asl/block/operands/B.IOT.asl","asl/block/model/operands/tile-bindings.asl"]}
func main() => integer
begin
    ResetProfileState();
    let start = ExecuteCommandInstruction(Zeros{64} + 0x00019181, 32);
    assert start == CommandExecution_Executed;
    let binding1 = ExecuteCommandInstruction(Zeros{64} + 0x105213, 32);
    assert binding1 == CommandExecution_Executed;
    let binding2 = ExecuteCommandInstruction(Zeros{64} + 0x205213, 32);
    assert binding2 == CommandExecution_Executed;
    let binding3 = ExecuteCommandInstruction(Zeros{64} + 0x305213, 32);
    assert binding3 == CommandExecution_Executed;
    let binding4 = ExecuteCommandInstruction(Zeros{64} + 0x405213, 32);
    assert binding4 == CommandExecution_Executed;
    assert BundleTileBindingCount() == 4;
    let fifth_pc = ReadTPC();
    let fifth = ExecuteCommandInstruction(Zeros{64} + 0x00505213, 32);
    assert fifth == CommandExecution_Rejected;
    assert _LastFault == Fault_TileLegality && ReadTPC() == fifth_pc;
    assert BundleTileBindingCount() == 4;
    assert !_BundleTileBindings[[4]].valid;
    return 0;
end;
