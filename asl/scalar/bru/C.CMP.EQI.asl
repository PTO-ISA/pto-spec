// PTO-INSTRUCTION: {"assembly":["c.cmp.eqi t#1, simm, ->t"],"block":[],"catalog_indices":[24],"catalog_records":[{"asm":"c.cmp.eqi t#1, simm, ->t","constraints":[],"encoding":[{"index":0,"mask":"0xf83f","match":"0x002c","width_bits":16}],"encoding_kind":"C16","fields":[{"name":"simm5","pieces":[{"instruction_lsb":6,"value_lsb":0,"width":5}],"signedness":"signed","width":5}],"form_id":"c_cmp_eqi_16_e34367883ba1","length_bits":16,"mnemonic":"C.CMP.EQI","semantic_family":"BRU","semantic_group":"BRU","semantic_handler":"ExecuteCompare","semantic_summary":"C.CMP.EQI - Compare scalar operands and write the encoded boolean result.","status":"accepted"}],"classification":["bru"],"contract":{"block_composition":["none"],"canonical_assembly":["c.cmp.eqi t#1, simm, ->t"],"defaults":["The selected assembly form determines which fields are present; every present field carries its encoded value and no encoded zero means omission."],"encoding_class":"standalone-encoded","examples":["c.cmp.eqi t#1, simm, ->t"],"exceptions":["Reserved field encodings raise Fault_IllegalInstruction before effects; handler-specific arithmetic, memory, control-flow, system-register, and privilege faults follow the embedded normative ASL operation."],"field_contracts":{},"field_zero_meanings":{"simm5":"Encoded zero supplies numeric zero for the 5-bit signed immediate."},"legality":["Every value in each unconstrained encoded field is assigned; constrained complements are reserved and reject before effects."],"memory_effects":["none"],"operands":[{"field":"simm5","role":"5-bit signed immediate"}],"ordering":["none"],"standalone_opcode":true,"state_effects":["C.CMP.EQI - Compare scalar operands and write the encoded boolean result.","After decode and legality checks, execute the normative ExecuteCompare ASL handler; no other architectural state is modified."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-BRU-SEMANTICS"],"id":"PTO-SCALAR-C-CMP-EQI","mnemonic":"C.CMP.EQI","summary":"C.CMP.EQI - Compare scalar operands and write the encoded boolean result.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-C-CMP-EQI-DECISION-BINDING-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// C.CMP.EQI MUST implement the mnemonic-local canonical assembly, encoded
// legality, defaults, state and memory effects, ordering, and fault boundaries
// declared in this owner. The operation region below is the executable binding
// for every accepted decision that names this mnemonic.
// NDF-END: PTO-C-CMP-EQI-DECISION-BINDING-001
func ExecuteCCMPEQI(instruction: bits(48),
                    form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let simm5: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_simm5)[4:0];

    // DOC-BEGIN: decode
    let d = 31;
    let n = 24;
    let immediate = SignExtend{PTO_XLEN}(simm5);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let left = Reg5(n);
    let condition = left == immediate;

    let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
    Reg5(d) = result;
    // DOC-END: operation
end;
