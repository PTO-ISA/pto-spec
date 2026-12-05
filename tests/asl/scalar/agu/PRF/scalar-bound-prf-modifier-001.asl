// PTO-UNIT: {"id":"PTO-TEST-SCALAR-PRF-MODIFIER-001","surface":"scalar","classification":["agu","PRF","scalar-bound-prf-modifier-001"],"depends_on":["PTO-SCALAR-PRF"]}
// PTO-TEST: {"id":"PTO-AVS-SCALAR-PRF-MODIFIER-001","source":"asl/scalar/agu/PRF.asl","requirements":["PTO-INST-SCALAR-PRF"],"kind":"boundary","summary":"PRF address formation preserves raw 00, sign-extends raw 01, zero-extends raw 10, and reserves raw 11","pass_condition":"the address-specific modifier decoder and PRF form legality match ADR-0029 and NDF clause PTO-REQ-AGU-SRCRTYPE-001","related_sources":["asl/scalar/model/dispatch/decode.asl","asl/scalar/model/dispatch/agu.asl"]}

func main() => integer
begin
    assert DecodeAddressModifier('00') == ScalarRight_None;
    assert DecodeAddressModifier('01') == ScalarRight_SignedWord;
    assert DecodeAddressModifier('10') == ScalarRight_UnsignedWord;
    let none_instruction = Zeros{48} + 0x00007009;
    let signed_instruction = Zeros{48} + 0x02007009;
    let unsigned_instruction = Zeros{48} + 0x04007009;
    let reserved_instruction = Zeros{48} + 0x06007009;
    let decoded_form = DecodeScalarForm(none_instruction, 32);
    assert decoded_form < PTO_SCALAR_FORM_COUNT;
    let prf_form = decoded_form as integer {0..PTO_SCALAR_FORM_COUNT-1};
    assert ScalarOperationOfForm(prf_form) == ScalarOperation_PRF;
    assert DecodeScalarForm(signed_instruction, 32) == decoded_form;
    assert DecodeScalarForm(unsigned_instruction, 32) == decoded_form;
    assert DecodeScalarForm(reserved_instruction, 32) == decoded_form;
    assert ScalarFormOperandsLegal(none_instruction, prf_form);
    assert ScalarFormOperandsLegal(signed_instruction, prf_form);
    assert ScalarFormOperandsLegal(unsigned_instruction, prf_form);
    assert !ScalarFormOperandsLegal(reserved_instruction, prf_form);
    return 0;
end;
