// PTO-TEST: {"id":"PTO-AVS-BLOCK-TGPR2T-IOR-ADJACENT-001","source":"asl/block/model/dispatch/commands.asl","requirements":["PTO-B-IOR-BINDING-001","PTO-B-IOT-STREAM-001","PTO-TGPR2T-CONTRACT-001","PTO-BLOCK-MODEL-DISPATCH-TGPR2T-SCHEMA-001"],"kind":"boundary","summary":"Decoded TGPR2T adjacent B.IOR stream","pass_condition":"the adjacent B.IOR pair admits the participating destination and the operation completes","related_sources":["asl/block/operands/B.IOR.asl","asl/block/operands/B.IOT.asl","asl/block/model/dispatch/tgpr2t-schema.asl"]}
func main() => integer
begin
    ResetProfileState();
    let start = ExecuteCommandInstruction(Zeros{64} + 0xdfe19181, 32);
    assert start == CommandExecution_Executed;
    let attributes = ExecuteCommandInstruction(Zeros{64} + 0x01f19023, 32);
    assert attributes == CommandExecution_Executed;
    let columns = ExecuteCommandInstruction(Zeros{64} + 0x00400043, 32);
    assert columns == CommandExecution_Executed;
    let rows = ExecuteCommandInstruction(Zeros{64} + 0x02001043, 32);
    assert rows == CommandExecution_Executed;
    let first = ExecuteCommandInstruction(Zeros{64} + 0x20310013, 32);
    assert first == CommandExecution_Executed;
    let second = ExecuteCommandInstruction(Zeros{64} + 0x00028013, 32);
    assert second == CommandExecution_Executed;
    let destination = ExecuteCommandInstruction(Zeros{64} + 0x0008ee13, 32);
    assert destination == CommandExecution_Executed;
    assert BundleTileBindingCount() == 1;
    let completed = ExecuteBundleTileOperation();
    assert completed && _LastFault == Fault_None;
    return 0;
end;
