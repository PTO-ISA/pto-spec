// PTO-INSTRUCTION: {"assembly":["fge.{T} SrcL, SrcR, ->{t, u, Rd}"],"block":[],"catalog_indices":[101],"catalog_records":[{"asm":"fge.{T} SrcL, SrcR, ->{t, u, Rd}","constraints":[{"field":"SrcType","operator":"one-of","values":[0,1]}],"encoding":[{"index":0,"mask":"0xf800707f","match":"0x0000305b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcR","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcType","pieces":[{"instruction_lsb":25,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2}],"form_id":"fge_32_b3244b2ffa89","length_bits":32,"mnemonic":"FGE","semantic_family":"FSU","semantic_group":"FSU","semantic_handler":"FloatingCompare","semantic_summary":"FGE performs ordered quiet greater-than-or-equal comparison and returns canonical XLEN zero or one.","status":"accepted"}],"classification":["fsu"],"contract":{"block_composition":["none"],"canonical_assembly":["fge.{T} SrcL, SrcR, ->{t, u, Rd}"],"defaults":["Every displayed operand field is encoded explicitly; encoded zero is a value and never denotes omission.","SrcType=0 selects an FP64 carrier and SrcType=1 selects the zero-extended low-word FP32 carrier. SrcType=2 and SrcType=3 are reserved."],"encoding_class":"standalone-encoded","examples":["fge.fd a0, a1, ->a2","fge.fs t#1, u#1, ->u"],"exceptions":["A fixed-bit mismatch, reserved SrcType, reserved DstType where present, or unavailable selected T/U source raises Fault_IllegalInstruction before source, profile, destination, flag, queue, or TPC effects.","Numeric profile flags update sticky status and do not themselves raise a synchronous PTO trap."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero discards the result.","SrcL":"Encoded zero reads the architectural zero GPR.","SrcR":"Encoded zero reads the architectural zero GPR.","SrcType":"Encoded zero selects the 64-bit source carrier; it is not omission."},"legality":["Every Reg5 source uses codes 0..23 for absolute GPRs, 24..27 for T#1..T#4, and 28..31 for U#1..U#4 without consumption.","Every Reg5 destination is assigned: codes 1..23 write GPRs, 30 pushes U, 31 pushes T, and 0 plus 24..29 discard only the result.","SrcType codes 0 and 1 are assigned; codes 2 and 3 are reserved."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"Reg5 destination or discard"},{"field":"SrcL","role":"left or sole Reg5 source"},{"field":"SrcR","role":"right Reg5 source"},{"field":"SrcType","role":"source carrier selector"}],"ordering":["Validate every encoded type before the first architectural source read or profile call.","Snapshot every explicit source before flag or destination effects; duplicate sources, destination aliases, and same-queue read-then-push observe pre-instruction values.","Accumulate produced flags, publish or discard the destination, and then advance TPC."],"standalone_opcode":true,"state_effects":["FGE performs ordered quiet greater-than-or-equal comparison and returns canonical XLEN zero or one.","Any NaN returns false. This quiet form records sticky NV only for a signaling NaN.","Destination codes 1..23 write GPRs, 30 pushes U, 31 pushes T, and 0 plus 24..29 discard the result.","Successful execution advances TPC by four bytes."]},"depends_on":["PTO-SCALAR-MODEL-FSU-SCALAR-FP","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE"],"id":"PTO-SCALAR-FGE","mnemonic":"FGE","summary":"FGE performs ordered quiet greater-than-or-equal comparison and returns canonical XLEN zero or one.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
readonly func FGEOperation()
    => ScalarOperation
begin
    return ScalarOperation_FGE;
end;
readonly func FGEHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_FloatingCompare;
end;

pure func FGESourceTypeLegal(encoded: bits(2))
    => boolean
begin
    return encoded == '00' || encoded == '01';
end;

pure func DecodeFGESourceCarrier(encoded: bits(2))
    => bits(5)
begin
    assert FGESourceTypeLegal(encoded);
    return ScalarFPSourceTypeCode(encoded);
end;

pure func FGESourceArity()
    => integer {1..3}
begin
    return 2;
end;

pure func FGEUsesProfileFlags()
    => boolean
begin
    return FALSE;
end;

pure func FGEUsesActiveRounding()
    => boolean
begin
    return FALSE;
end;

pure func FGECompareOperation()
    => FloatingCompareOperation
begin
    return FloatingCompare_GE;
end;

pure func FGESignalingCompare()
    => boolean
begin
    return FALSE;
end;

func ExecuteFGE(instruction: bits(48),
                form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];
    let SrcR: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcR)[4:0];
    let SrcType: bits(2) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcType)[1:0];

    if !ScalarFPTypeCodeSupported(ScalarFPSourceTypeCode(SrcType)) then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return;
    end;

    // DOC-BEGIN: decode
    let d = UInt(RegDst);
    let n = UInt(SrcL);
    let m = UInt(SrcR);
    let t = ScalarFPSourceTypeCode(SrcType);
    // Shared Decode admits SrcType '00' and '01'.
    let width = if t == '00000' then 64 else 32;
    // DOC-END: decode

    // DOC-BEGIN: operation
    let left = Reg5(n);
    let right = Reg5(m);
    let x = left[width-1:0];
    let y = right[width-1:0];

    let unordered = ScalarFPIsNaN(ZeroExtend{PTO_XLEN}(x), SrcType) || ScalarFPIsNaN(ZeroExtend{PTO_XLEN}(y), SrcType);
    if ScalarFPIsSignalingNaN(ZeroExtend{PTO_XLEN}(x), SrcType) || ScalarFPIsSignalingNaN(ZeroExtend{PTO_XLEN}(y), SrcType) then
        ScalarFPRecordFlags(Zeros{5} + 1);
    end;

    var condition = FALSE;
    if !unordered then
        condition = !ScalarFPEncodingCompare(FloatingCompare_LT,
            ZeroExtend{PTO_XLEN}(x), ZeroExtend{PTO_XLEN}(y), SrcType);
    end;
    let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
    Reg5(d) = result;
    // DOC-END: operation
end;
