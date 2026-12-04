// PTO-INSTRUCTION: {"assembly":["hl.cmp.geui SrcL, uimm, ->{t, u, Rd}"],"block":[],"catalog_indices":[132],"catalog_records":[{"asm":"hl.cmp.geui SrcL, uimm, ->{t, u, Rd}","constraints":[],"encoding":[{"index":0,"mask":"0x0000707f000f","match":"0x00007055000e","width_bits":48}],"encoding_kind":"HL48","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":23,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcL","pieces":[{"instruction_lsb":31,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"uimm24","pieces":[{"instruction_lsb":36,"value_lsb":0,"width":12},{"instruction_lsb":4,"value_lsb":12,"width":12}],"signedness":"unsigned","width":24}],"form_id":"hl_cmp_geui_48_c71f4fb29e6b","length_bits":48,"mnemonic":"HL.CMP.GEUI","semantic_family":"BRU","semantic_group":"BRU","semantic_handler":"ExecuteCompare","semantic_summary":"HL.CMP.GEUI - Compare scalar operands and write the encoded boolean result.","status":"accepted"}],"classification":["bru"],"contract":{"block_composition":["none"],"canonical_assembly":["hl.cmp.geui SrcL, uimm, ->{t, u, Rd}"],"defaults":["The selected assembly form determines which fields are present; every present field carries its encoded value and no encoded zero means omission."],"encoding_class":"standalone-encoded","examples":["hl.cmp.geui SrcL, uimm, ->{t, u, Rd}"],"exceptions":["Reserved field encodings raise Fault_IllegalInstruction before effects; handler-specific arithmetic, memory, control-flow, system-register, and privilege faults follow the embedded normative ASL operation."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero names the architectural zero GPR.","SrcL":"Encoded zero names the architectural zero GPR.","uimm24":"Encoded zero supplies numeric zero for the 24-bit unsigned immediate."},"legality":["Every value in each unconstrained encoded field is assigned; constrained complements are reserved and reject before effects."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"absolute GPR destination"},{"field":"SrcL","role":"left absolute GPR source"},{"field":"uimm24","role":"24-bit unsigned immediate"}],"ordering":["none"],"standalone_opcode":true,"state_effects":["HL.CMP.GEUI - Compare scalar operands and write the encoded boolean result.","After decode and legality checks, execute the normative ExecuteCompare ASL handler; no other architectural state is modified."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-BRU-SEMANTICS"],"id":"PTO-SCALAR-HL-CMP-GEUI","mnemonic":"HL.CMP.GEUI","summary":"HL.CMP.GEUI - Compare scalar operands and write the encoded boolean result.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
func ExecuteHLCMPGEUI(instruction: bits(48),
                      form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];
    let uimm24: bits(24) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_uimm24)[23:0];

    // DOC-BEGIN: decode
    let d = UInt(RegDst);
    let n = UInt(SrcL);
    let immediate = ZeroExtend{PTO_XLEN}(uimm24);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let left = Reg5(n);
    let condition = UInt(left) >= UInt(immediate);

    let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
    Reg5(d) = result;
    // DOC-END: operation
end;
