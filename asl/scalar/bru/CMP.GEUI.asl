// PTO-INSTRUCTION: {"assembly":["cmp.geui SrcL, uimm, ->{t, u, Rd}"],"block":[],"catalog_indices":[60],"catalog_records":[{"asm":"cmp.geui SrcL, uimm, ->{t, u, Rd}","constraints":[],"encoding":[{"index":0,"mask":"0x0000707f","match":"0x00007055","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"uimm12","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":12}],"signedness":"unsigned","width":12}],"form_id":"cmp_geui_32_69ec7b908f5d","length_bits":32,"mnemonic":"CMP.GEUI","semantic_family":"BRU","semantic_group":"BRU","semantic_handler":"ExecuteCompare","semantic_summary":"CMP.GEUI - Compare scalar operands and write the encoded boolean result.","status":"accepted"}],"classification":["bru"],"contract":{"block_composition":["none"],"canonical_assembly":["cmp.geui SrcL, uimm, ->{t, u, Rd}"],"defaults":["The selected assembly form determines which fields are present; every present field carries its encoded value and no encoded zero means omission."],"encoding_class":"standalone-encoded","examples":["cmp.geui SrcL, uimm, ->{t, u, Rd}"],"exceptions":["Reserved field encodings raise Fault_IllegalInstruction before effects; handler-specific arithmetic, memory, control-flow, system-register, and privilege faults follow the embedded normative ASL operation."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero names the architectural zero GPR.","SrcL":"Encoded zero names the architectural zero GPR.","uimm12":"Encoded zero supplies numeric zero for the 12-bit unsigned immediate."},"legality":["Every value in each unconstrained encoded field is assigned; constrained complements are reserved and reject before effects."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"absolute GPR destination"},{"field":"SrcL","role":"left absolute GPR source"},{"field":"uimm12","role":"12-bit unsigned immediate"}],"ordering":["none"],"standalone_opcode":true,"state_effects":["CMP.GEUI - Compare scalar operands and write the encoded boolean result.","After decode and legality checks, execute the normative ExecuteCompare ASL handler; no other architectural state is modified."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-BRU-SEMANTICS"],"id":"PTO-SCALAR-CMP-GEUI","mnemonic":"CMP.GEUI","summary":"CMP.GEUI - Compare scalar operands and write the encoded boolean result.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
func ExecuteCMPGEUI(instruction: bits(48),
                    form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];
    let uimm12: bits(12) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_uimm12)[11:0];

    // DOC-BEGIN: decode
    let d = UInt(RegDst);
    let n = UInt(SrcL);
    let immediate = ZeroExtend{PTO_XLEN}(uimm12);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let left = Reg5(n);
    let condition = UInt(left) >= UInt(immediate);

    let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
    Reg5(d) = result;
    // DOC-END: operation
end;
