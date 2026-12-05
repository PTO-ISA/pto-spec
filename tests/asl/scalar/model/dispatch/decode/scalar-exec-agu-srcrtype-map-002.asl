// PTO-TEST: {"id":"PTO-AVS-SCALAR-AGU-SRCRTYPE-MAP-002","source":"asl/scalar/model/dispatch/decode.asl","requirements":["PTO-REQ-AGU-SRCRTYPE-001"],"kind":"execution","summary":"AGU SrcRType keeps its address-specific modifier mapping and rejects raw code 11.","pass_condition":"00 preserves the complete offset, 01 sign-extends, 10 zero-extends, and 11 rejects before effects.","related_sources":["asl/scalar/model/dispatch/agu.asl","asl/scalar/model/dispatch/top-level.asl","asl/scalar/model/alu/semantics.asl"]}
func main() => integer
begin
    let word_value = Zeros{PTO_XLEN} + 0x80000000;
    let full_value = Zeros{PTO_XLEN} + 0x100000001;

    assert DecodeAddressModifier('00') == ScalarRight_None;
    assert DecodeAddressModifier('01') ==
        ScalarRight_SignedWord;
    assert DecodeAddressModifier('10') ==
        ScalarRight_UnsignedWord;

    assert ModifyScalarOperand(
        full_value, DecodeAddressModifier('00'), FALSE) ==
        full_value;
    assert ModifyScalarOperand(
        word_value, DecodeAddressModifier('01'), FALSE) ==
        Zeros{PTO_XLEN} + 0xffffffff80000000;
    assert ModifyScalarOperand(
        word_value, DecodeAddressModifier('10'), FALSE) ==
        Zeros{PTO_XLEN} + 0x80000000;

    let reserved_instruction = Zeros{48} + 0x06007009;
    let decoded_form = DecodeScalarForm(reserved_instruction, 32);
    assert decoded_form < PTO_SCALAR_FORM_COUNT;
    let prf_form = decoded_form as integer {0..PTO_SCALAR_FORM_COUNT-1};
    assert ScalarOperationOfForm(prf_form) == ScalarOperation_PRF;
    assert !ScalarFormOperandsLegal(reserved_instruction, prf_form);
    ResetProfileState();
    let status = ExecuteScalarInstruction(reserved_instruction, 32);
    assert status == ScalarExecution_Rejected;
    assert _LastFault == Fault_IllegalInstruction;
    return 0;
end;
