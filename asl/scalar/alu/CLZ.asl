// PTO-INSTRUCTION: {"assembly":["clz SrcL,  M, N, ->{t, u, Rd}"],"block":[],"catalog_indices":[54],"catalog_records":[{"asm":"clz SrcL,  M, N, ->{t, u, Rd}","constraints":[],"encoding":[{"index":0,"mask":"0x0000707f","match":"0x00005067","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"imml","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"imms","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6}],"form_id":"clz_32_f890415c15b6","length_bits":32,"mnemonic":"CLZ","semantic_family":"ALU","semantic_group":"ALU","semantic_handler":"CountBitfield","semantic_summary":"CLZ counts leading zero bits in an independently selected wrapping scalar field and publishes the XLEN count.","status":"accepted"}],"classification":["alu"],"contract":{"block_composition":["none"],"canonical_assembly":["clz SrcL,  M, N, ->{t, u, Rd}"],"defaults":["SrcL, imml, imms, and RegDst are required encoded fields; no field can be omitted.","imml encodes N minus one, so raw values 0 through 63 select widths 1 through 64; encoded zero selects N=1.","imms directly encodes M from 0 through 63; encoded zero selects source bit zero."],"encoding_class":"standalone-encoded","examples":["clz a0, 0, 64, ->a1","clz t#1, 60, 8, ->u","clz zero, 0, 1, ->zero"],"exceptions":["An unavailable selected T/U source raises Fault_IllegalInstruction before the destination effect and before TPC advances.","CLZ raises no arithmetic, memory, alignment, permission, or control-flow exception."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero discards the result.","SrcL":"Encoded zero reads the architectural zero GPR.","imml":"Encoded zero selects a one-bit field.","imms":"Encoded zero starts the selected field at source bit zero."},"legality":["SrcL codes 0..23 select absolute GPRs, 24..27 select T#1..T#4, and 28..31 select U#1..U#4 without consumption.","RegDst codes 0 and 24..29 discard, codes 1..23 write GPRs, code 30 pushes U, and code 31 pushes T.","Every imml and imms value is assigned. The selected N-bit field begins at bit M and wraps through bit 63 to bit 0."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"Reg5 destination or discard"},{"field":"SrcL","role":"Reg5 source"},{"field":"imml","role":"selected field width N minus one"},{"field":"imms","role":"selected field starting bit M"}],"ordering":["Snapshot SrcL before any destination effect so a GPR alias or a T/U destination push observes the pre-instruction source value.","Publish the result, then advance TPC by four bytes."],"standalone_opcode":true,"state_effects":["Extract the N-bit field beginning at bit M, wrapping from bit 63 to bit 0, then count zero bits from the selected field most-significant end until the first one. An all-zero selected field returns N.","Publish the complete XLEN result through the common Reg5 destination map. Relative sources are non-consuming; only a T or U destination push changes a temporary queue.","No memory, reservation, descriptor, numeric-status, block, privilege, branch-target, or other control state changes. Successful execution advances TPC by four bytes."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE"],"id":"PTO-SCALAR-CLZ","mnemonic":"CLZ","summary":"CLZ counts leading zero bits in an independently selected wrapping scalar field and publishes the XLEN count.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-CLZ-DECISION-BINDING-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// CLZ MUST implement the mnemonic-local canonical assembly, encoded
// legality, defaults, state and memory effects, ordering, and fault boundaries
// declared in this owner. The operation region below is the executable binding
// for every accepted decision that names this mnemonic.
// NDF-END: PTO-CLZ-DECISION-BINDING-001
func ExecuteCLZ(instruction: bits(48),
                form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];
    let imml: bits(6) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_imml)[5:0];
    let imms: bits(6) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_imms)[5:0];

    // DOC-BEGIN: decode
    let d = UInt(RegDst);
    let n = UInt(SrcL);
    let width = UInt(imml) + 1;
    let offset = UInt(imms);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let value = Reg5(n);

    var field: bits(PTO_XLEN) = Zeros{PTO_XLEN};
    for i = 0 to width - 1 do
        field[i] = value[(offset + i) MOD PTO_XLEN];
    end;

    var count : integer = 0;
    var searching = TRUE;
    for i = 0 to width - 1 do
        if searching && field[(width - 1) - i] == '0' then
            count = count + 1;
        else
            searching = FALSE;
        end;
    end;

    Reg5(d) = ToWord(count);
    // DOC-END: operation
end;
