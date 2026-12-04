// PTO-TEST: {"id":"PTO-AVS-ARCH-ENCODING-OWNERSHIP-RETIRED-BC-IVA-001","source":"asl/arch/overview/encoding-ownership.asl","requirements":["PTO-ARCH-ENCODING-OWNERSHIP-001"],"kind":"fault","summary":"The retired BC.IVA encoding remains reserved and rejects before scalar effects","pass_condition":"BC.IVA fails scalar decode and execution with IllegalInstruction while preserving source and control state","related_sources":["asl/arch/dispatch/top-level.asl"]}
func main() => integer
begin
    ResetProfileState();
    WriteTPC(Zeros{PTO_XLEN} + 0x100);
    WriteGPR(1, Zeros{PTO_XLEN} + 0x200);
    var instruction: bits(48) = Zeros{48} + 0x0000402b;
    instruction[19:15] = Zeros{5} + 1;
    let before_tpc = ReadTPC();
    let before_source = ReadGPR(1);

    assert DecodeScalarForm(instruction, 32) == PTO_SCALAR_FORM_COUNT;
    let status = ExecuteScalarInstruction(instruction, 32);

    assert status == ScalarExecution_Rejected;
    assert _LastFault == Fault_IllegalInstruction;
    assert ReadTPC() == before_tpc;
    assert ReadGPR(1) == before_source;
    return 0;
end;
