// PTO-INSTRUCTION: {"assembly":["B.FPATR PreQuantMode, ReluMode, GroupNCode, RowMaxEn, GroupMaxEn, RowMaxInit, MaxAbsEn, TransA, TransB, CScaleEn"],"block":[],"catalog_indices":[73],"catalog_records":[{"asm":"B.FPATR PreQuantMode, ReluMode, GroupNCode, RowMaxEn, GroupMaxEn, RowMaxInit, MaxAbsEn, TransA, TransB, CScaleEn","constraints":[{"field":"PreQuantMode","operator":"one-of","values":[0,1,2,3,4,5,12,13,16,17,18,19,20,23,24,25,26,27,28,32,33,34,35,36,37,38,39]},{"field":"ReluMode","operator":"one-of","values":[0,1,2,3]},{"field":"GroupNCode","operator":"one-of","values":[0,1,2,3,4,5,6,7,8,9]},{"field":"RowMaxEn","operator":"one-of","values":[0,1]},{"field":"GroupMaxEn","operator":"one-of","values":[0,1]},{"field":"RowMaxInit","operator":"one-of","values":[0,1]},{"field":"MaxAbsEn","operator":"one-of","values":[0,1]},{"field":"Func","operator":"one-of","values":[2]},{"field":"ElementWiseEn","operator":"one-of","values":[0]},{"field":"TransA","operator":"one-of","values":[0,1]},{"field":"TransB","operator":"one-of","values":[0,1]},{"field":"CScaleEn","operator":"one-of","values":[0,1]},{"field":"Reserved","operator":"one-of","values":[0]},{"field":"Opc1","operator":"one-of","values":[2]},{"field":"Opcode","operator":"one-of","values":[1]},{"field":"W","operator":"one-of","values":[1]}],"encoding":[{"index":0,"mask":"0x00007c7f","match":"0x00002023","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"PreQuantMode","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"ReluMode","pieces":[{"instruction_lsb":23,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"GroupNCode","pieces":[{"instruction_lsb":19,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4},{"name":"RowMaxEn","pieces":[{"instruction_lsb":18,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"GroupMaxEn","pieces":[{"instruction_lsb":17,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"RowMaxInit","pieces":[{"instruction_lsb":16,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"MaxAbsEn","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"Func","pieces":[{"instruction_lsb":12,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"ElementWiseEn","pieces":[{"instruction_lsb":11,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"TransA","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"TransB","pieces":[{"instruction_lsb":8,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"CScaleEn","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"Reserved","pieces":[{"instruction_lsb":10,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"Opc1","pieces":[{"instruction_lsb":4,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"Opcode","pieces":[{"instruction_lsb":1,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"W","pieces":[{"instruction_lsb":0,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1}],"form_id":"b_fpatr_32_30c307e06d4a","length_bits":32,"mnemonic":"B.FPATR","semantic_family":"CMD","semantic_group":"Bundle Fixed-Point PostProcess Attribute","semantic_handler":"SetBundleFixedPointAttributes","semantic_summary":"Latches complete-bundle matrix post-processing mode, reduction enables, and fixed-point descriptor controls.","status":"accepted"}],"classification":["attributes"],"mnemonic":"B.FPATR","summary":"Latches complete-bundle matrix post-processing mode, reduction enables, and fixed-point descriptor controls.","surface":"block","id":"PTO-BLOCK-B-FPATR","depends_on":["PTO-ARCH-DATA-TYPES-FP19","PTO-BLOCK-MODEL-SCHEMA-ATTRIBUTES","PTO-BLOCK-MODEL-DISPATCH-DECODE"],"contract":{"block_composition":["Required exactly once in a CUBE Matrix block after BSTART and before scalar or tile bindings and the first body instruction.","The complete block schema places mathematical Local sources first, then optional RowMaxIn, vector pre-quantization, and vector PReLU sources; Local destinations are D, optional RowMaxOut, then optional GroupMaxOut.","Scalar pre-quantization and LReLU/PReLU parameters use the dense B.IOR schema; LReLU-only consumes RegSrc0."],"canonical_assembly":["B.FPATR PreQuantMode, ReluMode, GroupNCode, RowMaxEn, GroupMaxEn, RowMaxInit, MaxAbsEn, TransA, TransB, CScaleEn"],"defaults":["Encoded PreQuantMode=0 and ReluMode=0 disable pre-quantization and activation. GroupNCode=0 selects no group maximum. All four reduction enable bits default to disabled. TransA=0 and TransB=0 select no logical transpose; CScaleEn=0 disables accumulator scaling.","Omitting B.FPATR is not a default for a CUBE Matrix block: complete-bundle preflight rejects the missing command before allocation or effects.","CCTRL[0]=0 selects the final-output path. CCTRL[0]=1 requires final-output post-processing and auxiliary-output controls to remain zero except for legal accumulator-input CScale."],"encoding_class":"standalone-encoded","examples":["B.FPATR None, None, 0, 0, 0, 0, 0, 0, 0, 0","B.FPATR S8Vector, LReLU, 2, 1, 1, 1, 1, 1, 1, 0"],"exceptions":["Missing, duplicate, or non-CUBE-Matrix use raises Fault_BundleControl before operand consumption, allocation, payload, or destination effects.","Decode-reserved field values do not decode and raise Fault_IllegalInstruction. Accepted encodings with inconsistent reduction enables, invalid B.DATR conversion controls, invalid parameters, malformed operand streams, illegal aliases, or invalid derived shapes raise Fault_TileLegality before effects.","Fixed-bit mismatch does not decode as B.FPATR and is rejected by normal command decoding before this handler executes."],"field_contracts":{},"field_zero_meanings":{"PreQuantMode":"No pre-quantization; D retains the FP32, S32, or U32 accumulator type.","ReluMode":"No activation.","GroupNCode":"No group maximum; GroupMaxEn must also be zero.","RowMaxEn":"No RowMax input or output.","GroupMaxEn":"No GroupMax output.","RowMaxInit":"Do not initialize RowMax from RowMaxIn.","MaxAbsEn":"Use signed maximum rather than maximum absolute value for enabled reductions.","ElementWiseEn":"Fixed zero selects complete-bundle Matrix post-processing.","Reserved":"Bit 10 is fixed zero; every nonzero encoding is reserved.","TransA":"Do not transpose Shared A.","TransB":"Do not transpose Shared B.","CScaleEn":"Do not scale the explicit FP32 accumulator C."},"legality":["PreQuantMode accepts exactly codes 0..5, 12..13, 16..20, 23..28, and 32..39; all other six-bit codes are reserved.","Each nonzero PreQuantMode accepts exactly its assigned S32 or FP32 accumulator class; code zero accepts FP32, S32, or U32 and preserves that type.","ReluMode codes 0..3 select None, ReLU, scalar LReLU/PReLU, and vector PReLU; codes 4..7 are reserved.","GroupNCode codes 0..9 select 0, 8, 16, 32, 48, 64, 80, 96, 112, and 128 columns; codes 10..15 are reserved.","RowMaxInit requires RowMaxEn. GroupMaxEn requires nonzero GroupNCode and nonzero GroupNCode requires GroupMaxEn. MaxAbsEn requires RowMaxEn or GroupMaxEn.","TransA and TransB are independent one-bit controls accepted only when the corresponding A or B primary is Shared. CScaleEn is accepted only by FP32 TMATMUL.ACC and TMATMULMX.ACC.","Func=2, ElementWiseEn=0, Reserved[10]=0, Opc1=2, Opcode=1, and W=1 are fixed encoding discriminators.","Matrix B.DATR supplies only destination conversion controls when B.FPATR is present: None requires RMode=NONE and Sat=0; fixed floating modes require RMode=NONE; fixed shift modes require RMode=NONE and Sat=0; programmable integer modes retain the complete rounding selector and final clamp/wrap control.","The derived scalar/vector parameter count, Local source count, and Local destination count must fit the complete-bundle schema without duplicate destinations or illegal source/destination aliases.","When matrix CCTRL[0]=1, PreQuantMode, ReluMode, GroupNCode, RowMaxEn, GroupMaxEn, RowMaxInit, and MaxAbsEn must all be zero; legal CScale remains an accumulator-input transform and D publishes the raw accumulator type.","EffectiveDType is the accumulator type when PreQuantMode is zero and the assigned output type otherwise. If RowMaxEn or GroupMaxEn is enabled, EffectiveDType must be FP32, FP16, or BF16; RowMaxIn, RowMaxOut, and GroupMaxOut must all use that type."],"memory_effects":["none"],"operands":[{"field":"PreQuantMode","role":"closed Matrix destination pre-quantization and output-type selector"},{"field":"ReluMode","role":"pre-conversion activation multiplier selector"},{"field":"GroupNCode","role":"group maximum column-count selector"},{"field":"RowMaxEn","role":"row maximum input/output enable"},{"field":"GroupMaxEn","role":"group maximum output enable"},{"field":"RowMaxInit","role":"row maximum initialization from RowMaxIn enable"},{"field":"MaxAbsEn","role":"maximum-absolute-value reduction selector"},{"field":"Func","role":"fixed B.FPATR function discriminator equal to 2"},{"field":"ElementWiseEn","role":"fixed complete-bundle selector equal to zero"},{"field":"TransA","role":"logical transpose enable for a Shared A primary"},{"field":"TransB","role":"logical transpose enable for a Shared B primary"},{"field":"CScaleEn","role":"per-row FP32 accumulator C scaling enable"},{"field":"Reserved","role":"fixed-zero reserved field"},{"field":"Opc1","role":"fixed command-class discriminator equal to 2"},{"field":"Opcode","role":"fixed block-attribute opcode discriminator equal to 1"},{"field":"W","role":"fixed 32-bit command-width discriminator equal to 1"}],"ordering":["Complete field, B.DATR, operand-schema, alias, shape, and allocation preflight precedes every source consumption and destination effect.","D, RowMaxOut, and GroupMaxOut are published as one atomic complete-block output group; rejection exposes none of them.","Raw-partial CCTRL validation is part of complete preflight; transparent-cache hints cannot change B.FPATR legality, D publication, auxiliary-output suppression, faults, or numeric status."],"standalone_opcode":true,"state_effects":["Latch the accepted fixed-point post-processing descriptor once for the active block; bundle reset clears its presence and every field, including TransA, TransB, and CScaleEn.","Trap save and recovery preserve the complete latched descriptor with the pending block.","Successful execution selects any activation-dependent multiplier before destination conversion, encodes each final D value, reduces those final D values in EffectiveDType, and atomically commits all enabled outputs through the numeric-profile hook.","CCTRL[0]=1 bypasses final-output post-processing and auxiliary publication while preserving legal CScale before raw accumulator-type D publication."]}}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-B-FPATR-MATRIX-POSTPROCESS-001
// ndf: kind=contract level=L1 layer=block status=accepted
// B.FPATR MUST appear exactly once in every CUBE Matrix block and MUST precede
// every effective B.IOR, B.IOT, or B.IOS binding. TransA and TransB MUST
// control only the corresponding Shared primary data operand; the corresponding
// Shared scale remains K-group-major and is never transpose-selected. CScaleEn MUST
// control only an explicit FP32 C source on TMATMUL.ACC or TMATMULMX.ACC;
// bit 10 and every other reserved mode value MUST
// reject before descriptor state or effects. CCTRL[0]=1 MUST require every
// final-output post-processing and auxiliary-output control to be zero except
// legal CScale, and MUST publish raw accumulator-type D. Otherwise enabled D,
// RowMaxOut, and GroupMaxOut results publish as one atomic output group. Every
// assigned nonzero mode MUST execute the bit-exact FP19, conversion,
// activation, reduction, packing, exceptional-value, and numeric-status
// contract rather than an identity or implementation-selected fallback.
// EffectiveDType MUST preserve the accumulator type when PreQuantMode is zero
// and MUST select BundleFPATROutputType otherwise. Enabled RowMax and GroupMax
// MUST consume each final encoded D value after all B.FPATR post-processing;
// their outputs and RowMaxIn MUST use EffectiveDType. Reductions are legal
// only when EffectiveDType is FP32, FP16, or BF16.
// NDF-END: PTO-B-FPATR-MATRIX-POSTPROCESS-001

// NDF-BEGIN: PTO-CUBE-SHARED-TRANSPOSE-001
// ndf: kind=contract level=L1 layer=block status=accepted
// B.FPATR bits 7 and 8 MUST independently select logical transpose for the
// corresponding Shared A or B primary data operand only. Shared ScaleA MUST
// have stored-valid shape [group_M,G_A] and ScaleB [N,G_B], with each G equal
// to ceil(K/group_size) for its own primary type (group-32 E8M0 or group-64
// U32), independent of transpose. Local-side transpose MUST remain illegal.
// Shared A [group_M,K] is physically [group_M,K] at TransA=0 and [K,group_M]
// at TransA=1; Shared B [K,N] is physically [N,K] at TransB=0 and [K,N] at
// TransB=1. Cooperative Shared forms MUST use group_M in 1..128 and N/K in
// 1..65535 without power-of-two restrictions. If a supported packed-four-bit
// Shared primary is present (E2M1X2, E1M2X2, HiF4X2 for Matrix-MX only, S4X2,
// or U4X2), K and every such original parent's physical `columns` pitch MUST
// be even under every transpose combination; valid M/group_M and N gain no
// parity rule. This MUST not affect Local-only TMATMUL, TGEMV, generic Shared
// allocation, or Local packed A when Shared B is not packed. Each Shared
// source MUST expose its exact physical valid shape with a legal padded pitch;
// Local CUBE roles retain existing descriptor/capacity rules, while Shared
// roles are checked against original legal descriptors. Internal read views
// MUST preserve original pitch and typed logical element/carrier/lane mapping
// without a transient Local descriptor or 64 KiB capacity limit. Every
// participating PE MUST pass metadata preflight before payload snapshots,
// destination allocation, or output effects.
// NDF-END: PTO-CUBE-SHARED-TRANSPOSE-001

// NDF-BEGIN: PTO-CUBE-CSCALE-001
// ndf: kind=contract level=L1 layer=block status=accepted
// B.FPATR bit 9 MUST enable one final mathematical Local CScale source only
// for FP32 TMATMUL.ACC and TMATMULMX.ACC. CScale MUST be U8 CUBE_M32 [M,1],
// MUST not alias any output, and MUST scale C[m,n] by 2^-CScale[m,0] before
// RowMax, GroupMax, activation, quantization, and destination conversion.
// Bit 10 MUST remain reserved zero; disabled CScale MUST preserve prior results.
// NDF-END: PTO-CUBE-CSCALE-001
readonly func BFPATREncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_b_fpatr_32_30c307e06d4a);
end;
// PreQuantMode is deliberately a closed code table.  In particular U8 is not
// a synonym for S8 and generic FP8 resolves to E4M3 in the PTO type namespace.
pure func BundleFPATRPreQuantModeLegal(code: bits(6)) => boolean
begin
    let value = UInt(code);
    return value == 0 || value == 1 || value == 2 || value == 3 ||
           value == 4 || value == 5 || value == 12 || value == 13 ||
           value == 16 || value == 17 || value == 18 || value == 19 ||
           value == 20 || value == 23 || value == 24 || value == 25 ||
           value == 26 || value == 27 || value == 28 || value == 32 ||
           value == 33 || value == 34 || value == 35 || value == 36 ||
           value == 37 || value == 38 || value == 39;
end;

pure func BundleFPATRReluModeLegal(code: bits(3)) => boolean
begin
    return UInt(code) <= 3;
end;

pure func BundleFPATRGroupNCodeLegal(code: bits(4)) => boolean
begin
    return UInt(code) <= 9;
end;

pure func BundleFPATRGroupN(code: bits(4)) => integer {0,8,16,32,48,64,80,96,112,128}
begin
    case UInt(code) of
        when 0 => return 0;
        when 1 => return 8;
        when 2 => return 16;
        when 3 => return 32;
        when 4 => return 48;
        when 5 => return 64;
        when 6 => return 80;
        when 7 => return 96;
        when 8 => return 112;
        when 9 => return 128;
        otherwise => unreachable;
    end;
end;

pure func BundleFPATRModeUsesVectorParameter(code: bits(6)) => boolean
begin
    return UInt(code) == 2 || UInt(code) == 4 || UInt(code) == 12 ||
           UInt(code) == 18 || UInt(code) == 20 || UInt(code) == 23 ||
           UInt(code) == 28 || UInt(code) == 33 || UInt(code) == 36 ||
           UInt(code) == 37 || UInt(code) == 38 || UInt(code) == 39;
end;

pure func BundleFPATRModeUsesScalarParameter(code: bits(6)) => boolean
begin
    return UInt(code) == 3 || UInt(code) == 5 || UInt(code) == 13 ||
           UInt(code) == 17 || UInt(code) == 19 || UInt(code) == 24 ||
           UInt(code) == 25 || UInt(code) == 26 || UInt(code) == 27 ||
           UInt(code) == 32 || UInt(code) == 34 || UInt(code) == 35;
end;

pure func BundleFPATRModeUsesS32Accumulator(code: bits(6)) => boolean
begin
    let value = UInt(code);
    return value == 2 || value == 3 || value == 4 || value == 5 ||
           value == 12 || value == 13 || value == 17 || value == 18 ||
           value == 19 || value == 20 || value == 35 || value == 39;
end;

pure func BundleFPATRModeUsesFP32Accumulator(code: bits(6)) => boolean
begin
    return BundleFPATRPreQuantModeLegal(code) &&
           UInt(code) != 0 &&
           !BundleFPATRModeUsesS32Accumulator(code);
end;

pure func BundleFPATRAccumulatorTypeLegal(
    code: bits(6), accumulator_type: TileDataType) => boolean
begin
    if UInt(code) == 0 then
        return accumulator_type == TileDataType_FP32 ||
               accumulator_type == TileDataType_S32 ||
               accumulator_type == TileDataType_U32;
    elsif BundleFPATRModeUsesS32Accumulator(code) then
        return accumulator_type == TileDataType_S32;
    elsif BundleFPATRModeUsesFP32Accumulator(code) then
        return accumulator_type == TileDataType_FP32;
    end;
    return FALSE;
end;

pure func BundleFPATRModeOffsetWidth(code: bits(6))
    => integer {0,5,9,17}
begin
    let value = UInt(code);
    if value == 17 || value == 18 then return 5;
    elsif value == 2 || value == 3 || value == 23 || value == 24 then
        return 9;
    elsif value == 19 || value == 20 then return 17;
    else return 0;
    end;
end;

pure func BundleFPATRModeIsShift(code: bits(6)) => boolean
begin
    return UInt(code) == 12 || UInt(code) == 13;
end;

pure func BundleFPATRModeFixedRounding(code: bits(6)) => boolean
begin
    let value = UInt(code);
    return value == 1 || value == 16 || value == 25 || value == 26 ||
           value == 28 || value == 32 || value == 33 || value == 34 ||
           value == 36 || value == 37;
end;

pure func BundleFPATRModeFinalSatProgrammable(code: bits(6)) => boolean
begin
    return UInt(code) != 0 && !BundleFPATRModeIsShift(code);
end;

pure func BundleFPATRReluModeUsesScalarParameter(code: bits(3)) => boolean
begin
    return UInt(code) == 2;
end;

pure func BundleFPATRReluModeUsesVectorParameter(code: bits(3)) => boolean
begin
    return UInt(code) == 3;
end;

// Quantization descriptors use one closed 64-bit carrier.  The selected
// mode alone determines which payload bits are meaningful; every other bit
// is reserved and must be zero before matrix operands are snapshotted.
pure func BundleFPATRQuantParameterWordLegal(code: bits(6),
                                             value: Word) => boolean
begin
    let mode = UInt(code);
    if mode == 12 || mode == 13 then
        return value[31:0] == Zeros{32} &&
               value[63:36] == Zeros{28};
    end;
    if mode == 17 || mode == 18 then
        return value[12:0] == Zeros{13} &&
               FP19ScaleLegal(value[31:13]) &&
               value[36:32] == Zeros{5} &&
               value[63:42] == Zeros{22};
    end;
    if mode == 2 || mode == 3 || mode == 23 || mode == 24 then
        return value[12:0] == Zeros{13} &&
               FP19ScaleLegal(value[31:13]) &&
               value[36:32] == Zeros{5} &&
               value[63:46] == Zeros{18};
    end;
    if mode == 19 || mode == 20 then
        return value[12:0] == Zeros{13} &&
               FP19ScaleLegal(value[31:13]) &&
               value[36:32] == Zeros{5} &&
               value[63:54] == Zeros{10};
    end;
    if BundleFPATRModeUsesScalarParameter(code) ||
       BundleFPATRModeUsesVectorParameter(code) then
        return value[12:0] == Zeros{13} &&
               FP19ScaleLegal(value[31:13]) &&
               value[63:32] == Zeros{32};
    end;
    return FALSE;
end;

// Scalar LReLU and vector PReLU elements carry one FP19 value in the low
// nineteen bits.  FP19 arithmetic remains profile-owned, but its carrier is
// architectural and therefore rejects nonzero high bits.
pure func BundleFPATRReluParameterWordLegal(value: Word) => boolean
begin
    return value[63:19] == Zeros{45} &&
           FP19ActivationParameterLegal(value[18:0]);
end;

// Matrix B.DATR contributes only the destination conversion controls once
// B.FPATR is present.  None keeps the architectural default conversion
// (RMode=NONE and Sat=0). Fixed floating modes reject a non-default RMode;
// fixed shift modes additionally reject Sat. Other accepted modes retain the
// complete rounding selector and final saturation control.
pure func BundleFPATRDATRFieldsLegal(pre_quant: bits(6),
                                     rounding_mode: bits(3),
                                     saturating: boolean) => boolean
begin
    if !BundleFPATRPreQuantModeLegal(pre_quant) then return FALSE; end;
    if UInt(pre_quant) == 0 then
        return rounding_mode == Zeros{3} && !saturating;
    end;
    if BundleFPATRModeIsShift(pre_quant) then
        return rounding_mode == Zeros{3} && !saturating;
    end;
    if BundleFPATRModeFixedRounding(pre_quant) then
        return rounding_mode == Zeros{3};
    end;
    return TRUE;
end;

pure func BundleFPATROutputType(code: bits(6)) => TileDataType
begin
    case UInt(code) of
        when 0 => return TileDataType_FP32;
        when 1, 4, 5, 32, 33 => return TileDataType_FP16;
        when 2, 3, 23, 24 => return TileDataType_S8;
        when 12, 13, 19, 20 => return TileDataType_S16;
        when 16, 34, 35, 36, 39 => return TileDataType_BF16;
        when 17, 18 => return TileDataType_S4X2;
        when 25, 28 => return TileDataType_HiF8;
        when 26, 37 => return TileDataType_E4M3;
        when 27, 38 => return TileDataType_FP32;
        otherwise => unreachable;
    end;
end;

// PreQuantMode zero preserves the actual accumulator type, including S32 and
// U32. The mode table's code-zero FP32 entry is not an effective-type default.
pure func BundleFPATREffectiveDataType(
    pre_quant_mode: bits(6), accumulator_type: TileDataType)
    => TileDataType
begin
    if UInt(pre_quant_mode) == 0 then return accumulator_type; end;
    return BundleFPATROutputType(pre_quant_mode);
end;

pure func BundleFPATRReductionDataTypeLegal(
    effective_type: TileDataType) => boolean
begin
    return effective_type == TileDataType_FP32 ||
           effective_type == TileDataType_FP16 ||
           effective_type == TileDataType_BF16;
end;

pure func BundleFPATRFieldsLegal(pre_quant: bits(6), relu: bits(3),
                                 group_n: bits(4), row_max: boolean,
                                 group_max: boolean, row_init: boolean,
                                 max_abs: boolean) => boolean
begin
    if !BundleFPATRPreQuantModeLegal(pre_quant) ||
       !BundleFPATRReluModeLegal(relu) ||
       !BundleFPATRGroupNCodeLegal(group_n) then return FALSE; end;
    if !row_max && row_init then return FALSE; end;
    if !group_max && UInt(group_n) != 0 then return FALSE; end;
    if group_max && UInt(group_n) == 0 then return FALSE; end;
    if !row_max && !group_max && max_abs then return FALSE; end;
    return TRUE;
end;

readonly func BFPATRHandler() => CommandSemanticHandler
begin
    return CommandHandler_SetBundleFixedPointAttributes;
end;

pure func BFPATRHeaderOnly()
    => boolean
begin
    return TRUE;
end;

pure func BFPATRDuplicateRejects()
    => boolean
begin
    return TRUE;
end;

func ExecuteBFPATR(instruction: bits(64),
                   form: integer {0..PTO_COMMAND_FORM_COUNT-1})
begin
    let PreQuantMode: bits(6) = DecodeCommandOperandRaw(
        instruction, form, CommandField_PreQuantMode)[5:0];
    let ReluMode: bits(3) = DecodeCommandOperandRaw(
        instruction, form, CommandField_ReluMode)[2:0];
    let GroupNCode: bits(4) = DecodeCommandOperandRaw(
        instruction, form, CommandField_GroupNCode)[3:0];
    let RowMaxEn: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_RowMaxEn)[0:0];
    let GroupMaxEn: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_GroupMaxEn)[0:0];
    let RowMaxInit: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_RowMaxInit)[0:0];
    let MaxAbsEn: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_MaxAbsEn)[0:0];
    let TransA: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_TransA)[0:0];
    let TransB: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_TransB)[0:0];
    let CScaleEn: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_CScaleEn)[0:0];

    // DOC-BEGIN: decode
    let pre_quant = PreQuantMode;
    let activation = ReluMode;
    let group_n_code = GroupNCode;
    let row_max = RowMaxEn == '1';
    let group_max = GroupMaxEn == '1';
    let row_max_init = RowMaxInit == '1';
    let max_abs = MaxAbsEn == '1';
    let trans_a = TransA == '1';
    let trans_b = TransB == '1';
    let scale_c = CScaleEn == '1';
    // Shared Decode checks PreQuantMode, ReluMode and GroupNCode domains.
    // The encoding fixes Func=2, ElementWiseEn=0, Reserved=0, Opc1=2, Opcode=1, W=1.
    // DOC-END: decode

    // DOC-BEGIN: operation
    // Placement and local reduction-control checks precede the latch.
    SetBundleFixedPointAttributeState(pre_quant, activation, group_n_code, row_max,
        group_max, row_max_init, max_abs, trans_a, trans_b, scale_c);
    // DOC-END: operation
end;
