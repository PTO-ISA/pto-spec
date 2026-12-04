// PTO-INSTRUCTION: {"assembly":["fne.{T} SrcL, SrcR, ->{t, u, Rd}"],"block":[],"catalog_indices":[107],"catalog_records":[{"asm":"fne.{T} SrcL, SrcR, ->{t, u, Rd}","constraints":[{"field":"SrcType","operator":"one-of","values":[0,1]}],"encoding":[{"index":0,"mask":"0xf800707f","match":"0x0000105b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcR","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcType","pieces":[{"instruction_lsb":25,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2}],"form_id":"fne_32_822c18caca3b","length_bits":32,"mnemonic":"FNE","semantic_family":"FSU","semantic_group":"FSU","semantic_handler":"FloatingCompare","semantic_summary":"FNE performs ordered quiet inequality and returns canonical XLEN zero or one.","status":"accepted"}],"classification":["fsu"],"contract":{"block_composition":["none"],"canonical_assembly":["fne.{T} SrcL, SrcR, ->{t, u, Rd}"],"defaults":["Every displayed operand field is encoded explicitly; encoded zero is a value and never denotes omission.","SrcType=0 selects an FP64 carrier and SrcType=1 selects the zero-extended low-word FP32 carrier. SrcType=2 and SrcType=3 are reserved."],"encoding_class":"standalone-encoded","examples":["fne.fd a0, a1, ->a2","fne.fs t#1, u#1, ->u"],"exceptions":["A fixed-bit mismatch, reserved SrcType, reserved DstType where present, or unavailable selected T/U source raises Fault_IllegalInstruction before source, profile, destination, flag, queue, or TPC effects.","Numeric profile flags update sticky status and do not themselves raise a synchronous PTO trap."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero discards the result.","SrcL":"Encoded zero reads the architectural zero GPR.","SrcR":"Encoded zero reads the architectural zero GPR.","SrcType":"Encoded zero selects the 64-bit source carrier; it is not omission."},"legality":["Every Reg5 source uses codes 0..23 for absolute GPRs, 24..27 for T#1..T#4, and 28..31 for U#1..U#4 without consumption.","Every Reg5 destination is assigned: codes 1..23 write GPRs, 30 pushes U, 31 pushes T, and 0 plus 24..29 discard only the result.","SrcType codes 0 and 1 are assigned; codes 2 and 3 are reserved."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"Reg5 destination or discard"},{"field":"SrcL","role":"left or sole Reg5 source"},{"field":"SrcR","role":"right Reg5 source"},{"field":"SrcType","role":"source carrier selector"}],"ordering":["Validate every encoded type before the first architectural source read or profile call.","Snapshot every explicit source before flag or destination effects; duplicate sources, destination aliases, and same-queue read-then-push observe pre-instruction values.","Accumulate produced flags, publish or discard the destination, and then advance TPC."],"standalone_opcode":true,"state_effects":["FNE performs ordered quiet inequality and returns canonical XLEN zero or one.","Any NaN returns false. This quiet form records sticky NV only for a signaling NaN.","Destination codes 1..23 write GPRs, 30 pushes U, 31 pushes T, and 0 plus 24..29 discard the result.","Successful execution advances TPC by four bytes."]},"depends_on":["PTO-SCALAR-MODEL-FSU-SCALAR-FP","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE"],"id":"PTO-SCALAR-FNE","mnemonic":"FNE","summary":"FNE performs ordered quiet inequality and returns canonical XLEN zero or one.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-FNE-DECISION-BINDING-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// FNE MUST implement the mnemonic-local canonical assembly, encoded
// legality, defaults, state and memory effects, ordering, and fault boundaries
// declared in this owner. The operation region below is the executable binding
// for every accepted decision that names this mnemonic.
// NDF-END: PTO-FNE-DECISION-BINDING-001
readonly func FNEOperation()
    => ScalarOperation
begin
    return ScalarOperation_FNE;
end;
readonly func FNEHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_FloatingCompare;
end;

pure func FNESourceTypeLegal(encoded: bits(2))
    => boolean
begin
    return encoded == '00' || encoded == '01';
end;

pure func DecodeFNESourceCarrier(encoded: bits(2))
    => bits(5)
begin
    assert FNESourceTypeLegal(encoded);
    return ScalarFPSourceTypeCode(encoded);
end;

pure func FNESourceArity()
    => integer {1..3}
begin
    return 2;
end;

pure func FNEUsesProfileFlags()
    => boolean
begin
    return FALSE;
end;

pure func FNEUsesActiveRounding()
    => boolean
begin
    return FALSE;
end;

pure func FNECompareOperation()
    => FloatingCompareOperation
begin
    return FloatingCompare_NE;
end;

pure func FNESignalingCompare()
    => boolean
begin
    return FALSE;
end;

func ExecuteFNE(instruction: bits(48),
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
        let both_zero = x[width-2:0] == Zeros{width-1} &&
                        y[width-2:0] == Zeros{width-1};
        let equal = x == y || both_zero;
        condition = !equal;
    end;
    let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
    Reg5(d) = result;
    // DOC-END: operation
end;
