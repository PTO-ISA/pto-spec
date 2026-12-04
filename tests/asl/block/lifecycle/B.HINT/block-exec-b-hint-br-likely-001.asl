// PTO-TEST: {"id":"PTO-AVS-BLOCK-B-HINT-BR-LIKELY-001","source":"asl/block/lifecycle/B.HINT.asl","requirements":["PTO-B-HINT-LIFECYCLE-001"],"kind":"execution","summary":"B.HINT BR.LIKELY records an advisory target offset without changing control flow.","pass_condition":"V and simm16 become pending target-prediction state and the functional target stays unchanged.","related_sources":["asl/block/model/dispatch/commands.asl","asl/block/model/state/types.asl"]}
func main() => integer
begin
    ResetProfileState();
    WriteTPC(Zeros{PTO_XLEN} + 0x180);
    BeginBundleAt(
        ReadTPC(),
        BundleKind_Floating,
        BundleTransfer_Conditional,
        Zeros{PTO_XLEN} + 0x240,
        Zeros{PTO_XLEN} + 0x180,
        Zeros{PTO_XLEN} + 0x184,
        FALSE);
    let started = ExecuteCommandInstruction(Zeros{64} + 0x00005001, 32);
    assert started == CommandExecution_Executed;
    assert _BARG.transfer_type == BundleTransfer_Indirect;
    let hint_pc = ReadTPC();
    let functional_target = _BARG.bpcn;

    let status = ExecuteCommandInstruction(Zeros{64} + 0x0008a033, 32);
    assert status == CommandExecution_Executed;
    assert _BundleHint.present;
    assert !_BundleHint.trace;
    assert _BundleHint.target_valid;
    assert _BundleHint.target_offset == Zeros{16} + 8;
    assert !_BundleHint.branch_valid;
    assert !_BundleHint.branch_likely;
    assert _BundleHint.temperature == Zeros{2};
    assert _BundleHint.prefetch_size == Zeros{12};
    assert _BARG.transfer_type == BundleTransfer_Indirect;
    assert _BARG.bpcn == functional_target;
    assert ReadTPC() == hint_pc + (Zeros{PTO_XLEN} + 4);
    return 0;
end;
