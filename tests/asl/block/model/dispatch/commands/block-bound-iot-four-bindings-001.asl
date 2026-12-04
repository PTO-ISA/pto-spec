// PTO-TEST: {"id":"PTO-AVS-BLOCK-IOT-FOUR-BINDINGS-001","source":"asl/block/model/dispatch/commands.asl","requirements":["PTO-B-IOT-STREAM-001"],"kind":"boundary","summary":"Decoded Local B.IOT effective-record boundary","pass_condition":"zero participation consumes no slot and the fourth participating B.IOT may terminate the stream","related_sources":["asl/block/operands/B.IOT.asl","asl/block/model/operands/tile-bindings.asl"]}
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
    let zero_binding = ExecuteCommandInstruction(Zeros{64} + 0x0008e013, 32);
    assert zero_binding == CommandExecution_Executed;
    assert BundleTileBindingCount() == 3;
    let binding4 = ExecuteCommandInstruction(Zeros{64} + 0x485213, 32);
    assert binding4 == CommandExecution_Executed;
    assert BundleTileBindingCount() == 4;
    assert BundleTileBindingSequenceClosed();
    return 0;
end;
