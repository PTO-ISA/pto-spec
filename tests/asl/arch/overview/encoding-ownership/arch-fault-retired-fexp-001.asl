// PTO-TEST: {"id":"PTO-AVS-ARCH-ENCODING-OWNERSHIP-RETIRED-FEXP-001","source":"asl/arch/overview/encoding-ownership.asl","requirements":["PTO-ARCH-ENCODING-OWNERSHIP-001"],"kind":"fault","summary":"The retired FEXP encoding remains reserved and rejects before scalar effects","pass_condition":"FEXP fails scalar decode and execution with IllegalInstruction while preserving source, destination, and control state","related_sources":["asl/arch/dispatch/top-level.asl"]}
func main() => integer
begin
    ResetProfileState();
    WriteTPC(Zeros{PTO_XLEN} + 0x100);
    WriteGPR(1, Zeros{PTO_XLEN} + 0x3ff0000000000000);
    WriteGPR(2, Zeros{PTO_XLEN} + 0x55);
    var instruction: bits(48) = Zeros{48} + 0x0000307b;
    instruction[19:15] = Zeros{5} + 1;
    instruction[11:7] = Zeros{5} + 2;
    let before_tpc = ReadTPC();
    let before_source = ReadGPR(1);
    let before_destination = ReadGPR(2);

    assert DecodeScalarForm(instruction, 32) == PTO_SCALAR_FORM_COUNT;
    let status = ExecuteScalarInstruction(instruction, 32);

    assert status == ScalarExecution_Rejected;
    assert _LastFault == Fault_IllegalInstruction;
    assert ReadTPC() == before_tpc;
    assert ReadGPR(1) == before_source;
    assert ReadGPR(2) == before_destination;
    return 0;
end;
