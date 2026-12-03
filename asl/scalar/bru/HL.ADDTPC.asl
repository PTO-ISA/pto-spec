// PTO-INSTRUCTION: {"assembly":["hl.addtpc imm, ->{t, u, Rd}"],"block":[],"catalog_indices":[119],"catalog_records":[{"asm":"hl.addtpc imm, ->{t, u, Rd}","constraints":[{"field":"RegDst","operator":"not-equal","value":10}],"encoding":[{"index":0,"mask":"0x0000007f000f","match":"0x00000007000e","width_bits":48}],"encoding_kind":"HL48","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":23,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"imm32","pieces":[{"instruction_lsb":28,"value_lsb":0,"width":20},{"instruction_lsb":4,"value_lsb":20,"width":12}],"signedness":"encoding-defined","width":32}],"form_id":"hl_addtpc_48_2e8e692eea09","length_bits":48,"mnemonic":"HL.ADDTPC","semantic_family":"BRU","semantic_group":"BRU","semantic_handler":"AddToPC","semantic_summary":"HL.ADDTPC - Add a signed 4 KiB page displacement to the current TPC.","status":"accepted"}],"classification":["bru"],"contract":{"block_composition":["none"],"canonical_assembly":["hl.addtpc imm, ->{t, u, Rd}"],"defaults":["The imm32 field is sign-extended and scaled by 4096 bytes; encoded zero contributes a zero page displacement and produces the current instruction TPC.","The selected assembly form determines which fields are present; every present field carries its encoded value and no encoded zero means omission."],"encoding_class":"standalone-encoded","examples":["hl.addtpc imm, ->{t, u, Rd}"],"exceptions":["Reserved field encodings raise Fault_IllegalInstruction before effects; handler-specific arithmetic, memory, control-flow, system-register, and privilege faults follow the embedded normative ASL operation."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero names the architectural zero GPR.","imm32":"Encoded zero contributes a zero page displacement and produces the current instruction TPC."},"legality":["hl_addtpc_48_2e8e692eea09.RegDst excludes 10; the excluded encoding is reserved."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"absolute GPR destination"},{"field":"imm32","role":"signed 32-bit 4 KiB page displacement"}],"ordering":["Read the current instruction TPC before computing the wrapping XLEN result.","After the destination effect, the scalar dispatch boundary advances TPC by six bytes."],"standalone_opcode":true,"state_effects":["HL.ADDTPC writes TPC + (SignExtend(imm32) << 12), wrapping at XLEN, through the selected Reg5 destination.","The instruction does not install a control-flow target and does not directly modify TPC."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-BRU-SEMANTICS"],"id":"PTO-SCALAR-HL-ADDTPC","mnemonic":"HL.ADDTPC","summary":"HL.ADDTPC - Add a signed 4 KiB page displacement to the current TPC.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-HL-ADDTPC-PAGE-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// HL.ADDTPC MUST add SignExtend(imm32) shifted left by twelve to the current
// instruction TPC, MUST wrap at XLEN, and MUST write only through the selected
// Reg5 destination. It MUST NOT install a control-flow target or directly
// advance TPC. Encoded immediate zero MUST produce the current TPC.
// NDF-END: PTO-HL-ADDTPC-PAGE-001
func ExecuteHLADDTPC(instruction: bits(48),
                     form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let imm32: bits(32) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_imm32)[31:0];

    // DOC-BEGIN: decode
    // Shared decode selects HL.SETRET when RegDst equals 10.
    let d = UInt(RegDst);
    let offset = SignExtend{PTO_XLEN}(imm32);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let address = ReadTPC() + LSL(offset, 12);

    Reg5(d) = address;
    // DOC-END: operation
end;
