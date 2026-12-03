// PTO-INSTRUCTION: {"assembly":["minu SrcL, SrcR, ->{t, u, Rd}"],"block":[],"catalog_indices":[361],"catalog_records":[{"asm":"minu SrcL, SrcR, ->{t, u, Rd}","constraints":[],"encoding":[{"index":0,"mask":"0xfe00707f","match":"0x0800505b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcR","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"minu_32_9bdb71ef7b19","length_bits":32,"mnemonic":"MINU","semantic_family":"ALU","semantic_group":"ALU","semantic_handler":"ScalarBinary","semantic_summary":"MINU performs an unsigned full-XLEN comparison and publishes the complete bit pattern of the minimum operand.","status":"accepted"}],"classification":["alu"],"contract":{"block_composition":["none"],"canonical_assembly":["minu SrcL, SrcR, ->{t, u, Rd}"],"defaults":["SrcL, SrcR, and RegDst are required fields; no field can be omitted.","Encoded source zero reads the architectural zero GPR; encoded destination zero discards the result."],"encoding_class":"standalone-encoded","examples":["minu a0, a1, ->a2","minu t#1, u#1, ->u","minu zero, zero, ->zero"],"exceptions":["MINU raises no arithmetic exception; comparison selects one unchanged operand bit pattern.","Bits 31:25 are fixed by the accepted form. A mismatch or unavailable T/U source raises Fault_IllegalInstruction before the destination effect and TPC advance."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero discards the result.","SrcL":"Encoded zero reads the architectural zero GPR.","SrcR":"Encoded zero reads the architectural zero GPR."},"legality":["SrcL and SrcR codes 0..23 select absolute GPRs, 24..27 select T#1..T#4, and 28..31 select U#1..U#4 without consumption.","RegDst codes 0 and 24..29 discard, code 30 pushes U, code 31 pushes T, and codes 1..23 write GPRs.","The operands use an unsigned full-XLEN comparison; every XLEN bit pattern is legal."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"Reg5 destination or discard"},{"field":"SrcL","role":"left Reg5 source"},{"field":"SrcR","role":"right Reg5 source"}],"ordering":["Snapshot both sources before the destination effect so repeated sources, destination aliases, and queue publication use pre-instruction values.","Publish the selected operand, then advance TPC by four bytes."],"standalone_opcode":true,"state_effects":["Perform an unsigned full-XLEN comparison and return the complete bit pattern of the minimum operand; equal operands are observationally identical.","Destination codes 0 and 24..29 discard, code 30 pushes U, code 31 pushes T, and codes 1..23 write GPRs; source queues are non-consuming.","No memory, reservation, descriptor, numeric-flag, trap, block, privilege, or control-flow state changes except the successful TPC advance."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE"],"id":"PTO-SCALAR-MINU","mnemonic":"MINU","summary":"MINU performs an unsigned full-XLEN comparison and publishes the complete bit pattern of the minimum operand.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
func ExecuteMINU(instruction: bits(48),
                 form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];
    let SrcR: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcR)[4:0];

    // DOC-BEGIN: decode
    let d = UInt(RegDst);
    let n = UInt(SrcL);
    let m = UInt(SrcR);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let left = Reg5(n);
    let right = Reg5(m);

    let result = if UInt(left) < UInt(right) then left else right;
    Reg5(d) = result;
    // DOC-END: operation
end;
