// PTO-TEST: {"id":"PTO-AVS-ARCH-ENCODING-OWNERSHIP-RETIRED-J-001","source":"asl/arch/overview/encoding-ownership.asl","requirements":["PTO-ARCH-ENCODING-OWNERSHIP-001"],"kind":"fault","summary":"The retired J encoding remains reserved and rejects before scalar effects","pass_condition":"J fails scalar decode and execution with IllegalInstruction while preserving control state","related_sources":["asl/arch/dispatch/top-level.asl"]}
func main() => integer
begin
    ResetProfileState();
    WriteTPC(Zeros{PTO_XLEN} + 0x100);
    let before_tpc = ReadTPC();
    let instruction: bits(48) = Zeros{48} + 0x00000037;

    assert DecodeScalarForm(instruction, 32) == PTO_SCALAR_FORM_COUNT;
    let status = ExecuteScalarInstruction(instruction, 32);

    assert status == ScalarExecution_Rejected;
    assert _LastFault == Fault_IllegalInstruction;
    assert ReadTPC() == before_tpc;
    return 0;
end;
