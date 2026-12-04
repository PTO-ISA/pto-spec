// PTO-UNIT: {"id":"PTO-TEST-SCALAR-CSEL-MODIFIER-001","surface":"scalar","classification":["alu","CSEL","scalar-bound-csel-modifier-001"],"depends_on":["PTO-SCALAR-CSEL"]}
// PTO-TEST: {"id":"PTO-AVS-SCALAR-CSEL-MODIFIER-001","source":"asl/scalar/alu/CSEL.asl","requirements":["PTO-INST-SCALAR-CSEL"],"kind":"boundary","summary":"CSEL keeps raw modifier codes 00, 01, and 10 as unmodified aliases and negates only raw code 11","pass_condition":"encoded CSEL preserves the false source for 00, 01, and 10 and negates it for 11","related_sources":["asl/scalar/model/dispatch/decode.asl","asl/scalar/model/alu/semantics.asl"]}

func main() => integer
begin
    ResetProfileState();
    let value: Word = Zeros{PTO_XLEN} + 7;
    WriteGPR(3, value);

    var instruction: bits(48) = Zeros{48} + 0x00000077;
    instruction[11:7] = Zeros{5} + 4;
    instruction[24:20] = Zeros{5} + 3;

    for modifier = 0 to 3 do
        instruction[26:25] = Zeros{2} + modifier;
        let status = ExecuteScalarInstruction(instruction, 32);
        assert status == ScalarExecution_Executed;
        assert ReadGPR(4) == (if modifier == 3 then Zeros{PTO_XLEN} - value else value);
    end;
    return 0;
end;
