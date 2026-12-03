// PTO-INSTRUCTION: {"assembly":["c.and srcL, srcR, ->t"],"block":[],"catalog_indices":[25],"catalog_records":[{"asm":"c.and srcL, srcR, ->t","constraints":[],"encoding":[{"index":0,"mask":"0x003f","match":"0x0028","width_bits":16}],"encoding_kind":"C16","fields":[{"name":"SrcL","pieces":[{"instruction_lsb":6,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcR","pieces":[{"instruction_lsb":11,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"c_and_16_379e5bed3352","length_bits":16,"mnemonic":"C.AND","semantic_family":"ALU","semantic_group":"ALU","semantic_handler":"ScalarBinary","semantic_summary":"C.AND snapshots two complete Reg5 sources, computes the bitwise conjunction of SrcL and SrcR, and pushes the wrapping XLEN result to T.","status":"accepted"}],"classification":["alu"],"contract":{"block_composition":["none"],"canonical_assembly":["c.and srcL, srcR, ->t"],"defaults":["SrcL and SrcR are required encoded fields; neither source can be omitted.","The destination is not encoded: every successful form pushes exactly one result to T."],"encoding_class":"standalone-encoded","examples":["c.and t#1, u#1, ->t"],"exceptions":["Bitwise and is a total fixed-width operation and raises no arithmetic exception.","An unavailable selected T/U source raises Fault_IllegalInstruction before the T push, before TPC advances, and before any other effect."],"field_contracts":{},"field_zero_meanings":{"SrcL":"Encoded zero reads the architectural zero GPR.","SrcR":"Encoded zero reads the architectural zero GPR."},"legality":["Each source code 0..23 selects an absolute GPR, 24..27 selects T#1..T#4, and 28..31 selects U#1..U#4 without consumption.","Duplicate, absolute-relative, and relative-relative source pairs are legal. Every encoded source value is assigned."],"memory_effects":["none"],"operands":[{"field":"SrcL","role":"left Reg5 source"},{"field":"SrcR","role":"right Reg5 source"}],"ordering":["Snapshot both sources before pushing the destination so aliases observe the pre-instruction queue state.","Push the result as the newest T entry, then advance TPC by two bytes."],"standalone_opcode":true,"state_effects":["Compute bitwise AND on the two complete XLEN source values.","Push exactly one XLEN result to T. Existing T entries shift toward older indices, the former T#4 is discarded, and no source is consumed.","No GPR, U queue, memory, reservation, descriptor, numeric-status, block, privilege, predicate, or other control state changes. Successful execution advances TPC by two bytes."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE"],"id":"PTO-SCALAR-C-AND","mnemonic":"C.AND","summary":"C.AND snapshots two complete Reg5 sources, computes the bitwise conjunction of SrcL and SrcR, and pushes the wrapping XLEN result to T.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
func ExecuteCAND(instruction: bits(48),
                 form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];
    let SrcR: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcR)[4:0];

    // DOC-BEGIN: decode
    let n = UInt(SrcL);
    let m = UInt(SrcR);
    let d = 31;
    // DOC-END: decode

    // DOC-BEGIN: operation
    let left = Reg5(n);
    let right = Reg5(m);

    let result: bits(PTO_XLEN) = left AND right;
    Reg5(d) = result;
    // DOC-END: operation
end;
