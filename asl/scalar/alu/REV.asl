// PTO-INSTRUCTION: {"assembly":["rev SrcL,  M, N, ->{t, u, Rd}"],"block":[],"catalog_indices":[371],"catalog_records":[{"asm":"rev SrcL,  M, N, ->{t, u, Rd}","constraints":[],"encoding":[{"index":0,"mask":"0x0000707f","match":"0x00007067","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"imml","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"immr","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6}],"form_id":"rev_32_58badc109d49","length_bits":32,"mnemonic":"REV","semantic_family":"ALU","semantic_group":"ALU","semantic_handler":"ReverseBitfieldBytes","semantic_summary":"REV reverses the bytes of an independently selected wrapping scalar field, zero-fills high result bits, and returns zero for a non-byte width.","status":"accepted"}],"classification":["alu"],"contract":{"block_composition":["none"],"canonical_assembly":["rev SrcL,  M, N, ->{t, u, Rd}"],"defaults":["SrcL, imml, immr, and RegDst are required encoded fields; no field can be omitted.","imml encodes N minus one, so raw values 0 through 63 select widths 1 through 64; encoded zero selects N=1.","immr directly encodes M from 0 through 63; encoded zero selects source bit zero."],"encoding_class":"standalone-encoded","examples":["rev a0, 0, 64, ->a1","rev u#1, 60, 16, ->t","rev a0, 0, 7, ->zero"],"exceptions":["An unavailable selected T/U source raises Fault_IllegalInstruction before the destination effect and before TPC advances.","A width that is not a multiple of eight is assigned and completes normally with a zero result; it is not an illegal instruction."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero discards the result.","SrcL":"Encoded zero reads the architectural zero GPR.","imml":"Encoded zero selects a one-bit field.","immr":"Encoded zero starts the selected field at source bit zero."},"legality":["SrcL codes 0..23 select absolute GPRs, 24..27 select T#1..T#4, and 28..31 select U#1..U#4 without consumption.","RegDst codes 0 and 24..29 discard, codes 1..23 write GPRs, code 30 pushes U, and code 31 pushes T.","Every imml and immr value is assigned. The selected N-bit field begins at bit M and wraps through bit 63 to bit 0."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"Reg5 destination or discard"},{"field":"SrcL","role":"Reg5 source"},{"field":"imml","role":"selected field width N minus one"},{"field":"immr","role":"selected field starting bit M"}],"ordering":["Snapshot SrcL before any destination effect so a GPR alias or a T/U destination push observes the pre-instruction source value.","Publish the result, then advance TPC by four bytes."],"standalone_opcode":true,"state_effects":["Extract the N-bit field beginning at bit M, wrapping from bit 63 to bit 0. If N is a multiple of eight, reverse the selected bytes into result bits N-1:0 and zero-fill higher bits; otherwise return zero normally.","Publish the complete XLEN result through the common Reg5 destination map. Relative sources are non-consuming; only a T or U destination push changes a temporary queue.","No memory, reservation, descriptor, numeric-status, block, privilege, branch-target, or other control state changes. Successful execution advances TPC by four bytes."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE"],"id":"PTO-SCALAR-REV","mnemonic":"REV","summary":"REV reverses the bytes of an independently selected wrapping scalar field, zero-fills high result bits, and returns zero for a non-byte width.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-REV-DECISION-BINDING-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// REV MUST implement the mnemonic-local canonical assembly, encoded
// legality, defaults, state and memory effects, ordering, and fault boundaries
// declared in this owner. The operation region below is the executable binding
// for every accepted decision that names this mnemonic.
// NDF-END: PTO-REV-DECISION-BINDING-001
func ExecuteREV(instruction: bits(48),
                form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];
    let imml: bits(6) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_imml)[5:0];
    let immr: bits(6) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_immr)[5:0];

    // DOC-BEGIN: decode
    let d = UInt(RegDst);
    let n = UInt(SrcL);
    let width = UInt(imml) + 1;
    let offset = UInt(immr);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let value = Reg5(n);

    var result: bits(PTO_XLEN) = Zeros{PTO_XLEN};
    if width MOD 8 == 0 then
        let bytes = width DIV 8;
        for byte_index = 0 to bytes - 1 do
            let reversed = (bytes - 1) - byte_index;
            for bit_index = 0 to 7 do
                let src = ((offset + 8 * byte_index) + bit_index) MOD PTO_XLEN;
                result[8 * reversed + bit_index] = value[src];
            end;
        end;
    end;

    Reg5(d) = result;
    // DOC-END: operation
end;
