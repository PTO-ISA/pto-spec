// PTO-TEST: {"id":"PTO-AVS-SCALAR-C-CMP-NEI-READINESS-001","source":"asl/scalar/bru/C.CMP.NEI.asl","requirements":["PTO-INST-SCALAR-C-CMP-NEI","PTO-REQ-SCALAR-BODY-ENTRY-001"],"kind":"fault","summary":"C.CMP.NEI rejects an unavailable implicit T#1 source after decoded body entry","pass_condition":"IllegalInstruction preserves the T queue and captures the active body at the faulting TPC","related_sources":["asl/scalar/model/types/operands.asl","asl/scalar/model/dispatch/top-level.asl"]}
func main() => integer
begin
    ResetProfileState();
    SetCurrentACR(2);
    let handler = Zeros{PTO_XLEN} + 0x900;
    WriteContextRegister(1, 0x0f01, handler);
    let entry = Zeros{PTO_XLEN} + 0x100;
    let body = entry + 2;
    BeginBundleAt(entry, BundleKind_Standard, BundleTransfer_Fallthrough,
        body, body, Zeros{PTO_XLEN}, FALSE);
    assert BundleIsActive();
    assert !BundleBodyIsActive();
    assert !TemporaryQueueSourceAvailable(TRUE, 0);

    let t_queue_before = _TQueue;
    let instruction = Zeros{48} + 0x082c;
    let form = DecodeScalarForm(instruction, 16);
    assert form < PTO_SCALAR_FORM_COUNT;
    assert ScalarOperationOfForm(form as integer {0..PTO_SCALAR_FORM_COUNT-1})
        == ScalarOperation_C_CMP_NEI;

    let status = ExecuteScalarInstruction(instruction, 16);
    assert status == ScalarExecution_Rejected;
    assert _LastFault == Fault_IllegalInstruction;
    assert _FaultAddress == body;
    assert CurrentACR() == 1;
    assert ReadTPC() == handler;
    assert BundleIsActive();
    assert BundleBodyIsActive();
    assert _BARG.block_type == BundleKind_Standard;
    assert _TrapContexts[[1]].valid;
    assert _TrapContexts[[1]].tpc == body;
    assert _TrapContexts[[1]].bundle_active;
    assert _TrapContexts[[1]].bundle_body_active;
    assert _TrapContexts[[1]].barg.block_type == BundleKind_Standard;
    for index = 0 to PTO_TEMPORARY_QUEUE_DEPTH - 1 do
        assert !TemporaryQueueSourceAvailable(TRUE, index);
        assert ReadTemporaryQueue(TRUE, index) == t_queue_before[[index]];
        assert !_TrapContexts[[1]].t_queue_valid[[index]];
        assert _TrapContexts[[1]].t_queue[[index]] == t_queue_before[[index]];
    end;
    return 0;
end;
