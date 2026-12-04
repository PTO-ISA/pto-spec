// PTO-TEST: {"id":"PTO-AVS-BLOCK-B-HINT-BR-LIKELY-ZERO-001","source":"asl/block/lifecycle/B.HINT.asl","requirements":["PTO-B-HINT-LIFECYCLE-001"],"kind":"boundary","summary":"B.HINT BR.LIKELY with V=0 is a valid hint with no usable target prediction.","pass_condition":"V=0 records a present ordinary hint but clears target validity and offset.","related_sources":["asl/block/model/dispatch/commands.asl","asl/block/model/state/types.asl"]}
func main() => integer
begin
    ResetProfileState();
    WriteTPC(Zeros{PTO_XLEN} + 0x180);
    let started = ExecuteCommandInstruction(Zeros{64} + 0x00011181, 32);
    assert started == CommandExecution_Executed;

    let status = ExecuteCommandInstruction(Zeros{64} + 0xffff2033, 32);
    assert status == CommandExecution_Executed;
    assert _BundleHint.present;
    assert !_BundleHint.target_valid;
    assert _BundleHint.target_offset == Zeros{16};
    return 0;
end;
