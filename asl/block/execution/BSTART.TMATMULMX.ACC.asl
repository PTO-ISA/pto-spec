// PTO-INSTRUCTION: {"assembly":["BSTART.TMATMULMX.ACC DataType"],"block":[],"catalog_indices":[45],"catalog_records":[{"asm":"BSTART.TMATMULMX.ACC DataType","constraints":[{"field":"DataType","operator":"one-of","values":[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,16,17,18,19,20,24,25,26,27,28]}],"encoding":[{"index":0,"mask":"0x07ffffff","match":"0x00631181","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"DataType","pieces":[{"instruction_lsb":27,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"bstart_tmatmulmx_acc_32_70fa59b0ab4c","length_bits":32,"mnemonic":"BSTART.TMATMULMX.ACC","semantic_family":"CMD","semantic_group":"Bundle Split","semantic_handler":"ExecuteBundleStart","semantic_summary":"Starts CUBE Function 6 for the TMATMUL_MX_ACC Matrix-matrix complete-bundle operation.","status":"accepted","state_effects":["runtime:CurrentBundleCCTRL:raw-partial-and-transparent-cache-hints"]}],"classification":["execution"],"contract":{"block_composition":["BSTART.TMATMULMX.ACC AType","B.DATR BType, PadValueOrByteId/CCTRL, RMode, Sat (optional; BType defaults to AType)","B.FPATR PreQuantMode, ReluMode, GroupNCode, RowMaxEn, GroupMaxEn, RowMaxInit, MaxAbsEn, TransA, TransB, CScaleEn (exactly one)","B.DIM LB0 M or cooperative group_M (optional, default 1)","B.DIM LB1 N (optional, default 1)","B.DIM LB2 K (optional, default 1)","B.IOS complete right or both matrix operand groups (optional; cooperative mask 1111)","B.IOT ordered Local mathematical sources: C CUBE_M16/M32 accumulator matching A with encoded selector distinct from DstTile, A CUBE_M16/M32 primary, optional A scale, B CUBE_N8 primary, optional B scale, optional U8 CScale CUBE_M32 [M,1]","B.IOT D matching A's CUBE_M16/M32 layout with a distinct encoded destination index, optional RowMaxOut, optional GroupMaxOut destinations","B.IOT/B.IOR postprocess operands selected by B.FPATR","BSTOP or the next BSTART completion boundary"],"canonical_assembly":["BSTART.TMATMULMX.ACC DataType"],"defaults":["Encoded DataType is always AType. Omitted B.DATR preserves AType as BType, selects RNE, and disables saturation.","Omitted LB0 defaults Local M or cooperative group_M to one; omitted LB1 and LB2 default N and K to one.","Exactly one all-zero B.FPATR selects no conversion, activation, or reduction; B.IOR and auxiliary B.IOT operands exist only when a selected postprocess mode requires them.","Local A uses persistent CUBE_M16 or CUBE_M32, Local B uses persistent CUBE_N8, and D is newly allocated in A's M layout; Local C also uses A's M layout. M, N, and K are arbitrary positive values independent of per-PE TSize; when a Local Matrix-MX scale is required, its M/N major is at most 32 because Local scales use one-block CUBE_M32, while Shared scales remain ordinary Tiles. Each side uses group-32 E8M0 or HiF4X2 group-64 U32 scale; Local scales use CUBE_M32 and Shared scales remain ordinary Tiles.","TransA=0 and TransB=0 select no logical transpose. Each nonzero control is legal only when the corresponding primary is Shared.","C and D are both mandatory. CScaleEn accepts one final U8 CUBE_M32 [M,1] Local mathematical source only with FP32 C; omission defaults CScaleEn to zero. In decoded blocks C's six-bit relative selector must differ from zero-extended DstTile before rename; direct Tile calls require destination TileIndex to differ from accumulator TileIndex.","Omitted CCTRL selects 00: final D output and no transparent-cache hint."],"encoding_class":"standalone-encoded","examples":["BSTART.TMATMULMX.ACC AType; B.DATR BType, PadValueOrByteId/CCTRL, RMode, Sat (optional; BType defaults to AType); B.FPATR PreQuantMode, ReluMode, GroupNCode, RowMaxEn, GroupMaxEn, RowMaxInit, MaxAbsEn, TransA, TransB, CScaleEn (exactly one); B.DIM LB0 M or cooperative group_M (optional, default 1); B.DIM LB1 N (optional, default 1); B.DIM LB2 K (optional, default 1); B.IOS complete right or both matrix operand groups (optional; cooperative mask 1111); B.IOT ordered Local mathematical sources: C CUBE_M16/M32 accumulator matching A with encoded selector distinct from DstTile, A CUBE_M16/M32 primary, optional A scale, B CUBE_N8 primary, optional B scale; B.IOT D matching A's CUBE_M16/M32 layout with a distinct encoded destination index, optional RowMaxOut, optional GroupMaxOut destinations; B.IOT/B.IOR postprocess operands selected by B.FPATR; BSTOP or the next BSTART completion boundary"],"exceptions":["A reserved DataType or fixed-bit mismatch raises Fault_IllegalInstruction before block state changes.","Missing, duplicate, or non-Matrix B.FPATR use raises Fault_BundleControl before allocation or payload effects.","Illegal types, dimensions, masks, binding streams, descriptors, shapes, capacities, aliases, readiness, or postprocess values raise Fault_TileLegality before source snapshots and effects."],"field_contracts":{"DataType":{"ref":"PTO-FIELD-BLOCK-DATATYPE"}},"field_zero_meanings":{"DataType":"Encoded zero selects FP64."},"legality":["The carrier selects exactly CUBE Function 6 and TileOperation_TMATMUL_MX_ACC.","Local A uses persistent CUBE_M16 or CUBE_M32, Local B uses persistent CUBE_N8, and D is newly allocated in A's M layout; Local C also uses A's M layout. M, N, and K are arbitrary positive values independent of per-PE TSize; when a Local Matrix-MX scale is required, its M/N major is at most 32 because Local scales use one-block CUBE_M32, while Shared scales remain ordinary Tiles. Each side uses group-32 E8M0 or HiF4X2 group-64 U32 scale; Local scales use CUBE_M32 and Shared scales remain ordinary Tiles.","C and D are both mandatory. CScaleEn accepts one final U8 CUBE_M32 [M,1] Local mathematical source only with FP32 C; omission defaults CScaleEn to zero. In decoded blocks C's six-bit relative selector must differ from zero-extended DstTile before rename; direct Tile calls require destination TileIndex to differ from accumulator TileIndex.","A Shared primary must satisfy hardware-maintained whole-parent readiness and publication before payload access; fixed-quarter allocation or initialization masks are not a prerequisite. Any cooperative Local-A/Shared-B or Shared-A/Shared-B TMATMUL interprets LB0 as Core-total group_M in 1..128; Shared A has exact physical valid shape [group_M,K] with physical index m*pitch+k (K-major) for TransA=0 or [K,group_M] with physical index k*pitch+m (M-major) for TransA=1; Shared B has exact physical valid shape [N,K] with physical index n*pitch+k (K-major, ordinary dense column-major/DN-equivalent) for TransB=0 or [K,N] with physical index k*pitch+n (N-major, ordinary dense row-major) for TransB=1; physical columns may be legally padded, and PE i uses valid_M=clamp(group_M-i*M_per_PE,0,M_per_PE) with M_per_PE 16 for group_M<=64 and 32 for group_M>=65. TransA and TransB apply only to their corresponding Shared primary. Right-only Shared inherits Local A layout; all-Shared ACC inherits C layout; all-Shared non-ACC selects M16 through M=16 and M32 through M=32.","Each non-FP16/BF16 side requires its assigned scale: group-32 E8M0 for MX FP8/FP4 or group-64 U32 for HiF4X2. C is one explicit Local MxN accumulator source and D is a distinct newly published destination; C's encoded relative selector and D's zero-extended DstTile hand must differ before rename. Published Shared operands may replace the right group or both matrix groups; supplementary operands and destinations remain Local.","Every cooperative nonzero PE_MASK must be 1111; all four PEs complete Shared readiness, while zero-row PEs suppress every compute-only Local resolution and effect. Mask zero is a strict no-op before descriptor reads, faults, allocation, readiness checks, or lifetime effects.","B.DATR permits BType, matrix CCTRL via PadValueOrByteId, RMode, and Sat. Exactly one B.FPATR is mandatory and closes the conditional postprocess schema.","For init=1 forms CCTRL[1] must be zero. CCTRL[0]=1 selects raw accumulator-type D and forbids final-output post-processing and auxiliary outputs except legal CScale; CCTRL[1] is an ACC-only non-binding explicit-C cache-use or prefetch hint. Every successful form allocates and publishes D.","Cooperative Shared Matrix forms accept group_M in 1..128 and N/K in 1..65535 without power-of-two restrictions. Validate Local CUBE roles with existing descriptor and capacity rules; validate Shared roles against the original legal Shared descriptor and physical pitch. Internal read views preserve original pitch and use typed logical element/carrier/lane reads without a transient Local descriptor or 64 KiB capacity limit.","If any supported four-bit Shared primary is present (E2M1X2, E1M2X2, HiF4X2 for Matrix-MX only, S4X2, or U4X2), K and each such original parent physical columns pitch are even under every transpose combination. Valid M/group_M and N gain no parity restriction. This does not affect Local-only TMATMUL, TGEMV, generic Shared allocation, or Local packed A when Shared B is not packed.","Shared Matrix-MX ScaleA has exact stored-valid shape [group_M,G_A] and ScaleB [N,G_B], with each G equal to ceil(K/group_size) for its side (group-32 E8M0 or group-64 U32), independent of TransA/TransB; valid k selects floor(k/group_size)."],"memory_effects":["none"],"operands":[{"field":"DataType","role":"tile element data type selector"}],"ordering":["Complete schema, field, type, dimension, descriptor, shape, capacity, readiness, alias, and allocation preflight precedes every source snapshot and destination effect.","D and every enabled reduction output publish as one atomic group; rejection publishes none and does not complete source last-use. Matrix computation leaves source values and descriptors unmodified; payload retention and retirement follow the bound B.IOT/B.IOS reuse and last-use contracts.","Transparent-cache hints occur only after complete preflight and cannot alter source snapshots, D allocation or publication, faults, or numeric status."],"standalone_opcode":true,"state_effects":["Start a CUBE Function 6 descriptor with encoded DataType preserved as AType.","At block completion execute TileOperation_TMATMUL_MX_ACC using the resolved M, N, K, input types, mathematical operands, and B.FPATR postprocess schema.","Publish the complete output group atomically after successful preflight and computation; source payload retention and retirement follow the bound B.IOT/B.IOS reuse and last-use contracts.","For Local execution, publish D with A's CUBE_M16 or CUBE_M32 layout and final output dtype; Bias uses Local CUBE_N8; RowMaxIn/Out and GroupMaxOut use the resolved M layout; vector quant/PReLU parameters use Local CUBE_N8/U64; MX scales keep their operation-owned layouts.","Matrix computation does not modify Shared source values or descriptors; payload retention and retirement follow the bound B.IOS reuse and last-use contract.","C is a distinct read-only accumulator input snapshotted before multiplication; its payload lifetime follows its B.IOT source binding, and rejection does not complete last-use.","Always publish D; CCTRL[0]=1 publishes raw accumulator-type D and may hint cache replacement, while ACC CCTRL[1]=1 may hint cache use or prefetch of explicit C. Hint handling is not architecturally observable."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-COMMIT-VALIDATION"],"id":"PTO-BLOCK-BSTART-TMATMULMX-ACC","mnemonic":"BSTART.TMATMULMX.ACC","summary":"Starts CUBE Function 6 for the TMATMUL_MX_ACC Matrix-matrix complete-bundle operation.","surface":"block"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-BSTART-TMATMULMX-ACC-CONTRACT-001
// ndf: kind=contract level=L1 layer=block status=accepted
// BSTART.TMATMULMX.ACC MUST select CUBE Function 6 and TileOperation_TMATMUL_MX_ACC.
// Its encoded DataType is AType; omitted B.DATR MUST preserve AType as
// BType, omitted LB0/LB1/LB2 MUST default M/N/K independently to one,
// Local M, N, and K MUST be positive per-PE dimensions independent of TSize;
// cooperative LB0 MUST be Core-total group_M.
// For every cooperative Shared-input TMATMUL, LB0 MUST be Core-total group_M;
// Shared A MUST have exact physical valid shape [group_M,K] for TransA=0 or
// [K,group_M] for TransA=1.  Its physical index MUST be m*pitch+k (K-major)
// for TransA=0 or k*pitch+m (M-major) for TransA=1.  Shared B MUST have exact
// physical valid shape [N,K] for TransB=0 or [K,N] for TransB=1.  Its physical
// index MUST be n*pitch+k (K-major, ordinary dense column-major/DN-equivalent)
// for TransB=0 or k*pitch+n (N-major, ordinary dense row-major) for TransB=1.
// Physical columns MAY be padded only within legal descriptor capacity.
// Cooperative Shared forms MUST use group_M in 1..128 and N/K in 1..65535;
// cooperative N/K MUST not have power-of-two restrictions. Validate Local
// CUBE roles with existing descriptor/capacity rules and Shared roles against
// the original legal Shared descriptors. Internal read views MUST preserve
// original pitch and typed logical element/carrier/lane mapping without a
// transient Local descriptor or 64 KiB capacity limit.
// If a supported packed-four-bit Shared primary is present (E2M1X2,
// E1M2X2, HiF4X2 for Matrix-MX only, S4X2, or U4X2), K and each such
// original parent physical `columns` pitch MUST be even under every
// transpose combination. Valid M/group_M and N have no added parity rule.
// This restriction MUST not affect Local-only TMATMUL, TGEMV, generic Shared
// allocation, or Local packed A when Shared B is not packed.
// Each matrix side independently requires an E8M0 scale exactly when its MX
// input type is not FP16 or BF16. C is one explicit Local MxN accumulator
// source and D is a distinct newly published destination. C's encoded relative
// selector MUST differ from zero-extended DstTile before physical rename. Published Shared operands may replace the right
// group or both matrix groups; supplementary operands and destinations remain
// Local.
// Local A/B/C scales use one physical CUBE_M32 row block, so their valid major
// dimension is at most 32; a Local B-scale with N>32 is illegal without a
// replacement representation. Shared scales remain ordinary Tiles.
// For Shared Matrix-MX, ScaleA MUST have exact stored-valid shape
// [group_M,G_A] and ScaleB [N,G_B], where each G is ceil(K/group_size)
// for its own primary type (group-32 E8M0 or group-64 U32). Transpose MUST
// not change scale shape or indexing; each valid k selects floor(k/group_size).
// Shared primaries MUST satisfy parent-level whole_parent_ready and published
// readiness; producer and consumer masks remain independent.
// TransA/TransB MUST apply only to the corresponding Shared primary. Every
// cooperative nonzero PE mask MUST be 1111; zero-row PEs MUST have no Local effect.
// C and D MUST both be explicit; direct Tile calls MUST also use different
// destination and accumulator TileIndex values. C MUST remain a read-only
// accumulator input; its payload lifetime follows its B.IOT source binding.
// Exactly one B.FPATR MUST close postprocess defaults and operands.
// Complete schema, type, shape, capacity, definedness, readiness, alias,
// and allocation preflight MUST precede source snapshots and effects;
// successful outputs MUST publish atomically. Matrix computation MUST leave
// source values and descriptors unmodified. Source payload retention and
// retirement MUST follow the bound B.IOT/B.IOS reuse and last-use contracts;
// rejection MUST NOT complete last-use.
// CCTRL[0]=1 MUST publish raw accumulator-type D and MAY provide a
// non-binding transparent-cache replacement hint; D allocation and
// publication remain mandatory.
// CCTRL[1] MAY hint transparent-cache use or prefetch of explicit C;
// explicit C remains the architectural accumulator input.
// Cache behavior MUST NOT alter results, faults, source lifetime, or ordering.
// NDF-END: PTO-BSTART-TMATMULMX-ACC-CONTRACT-001


readonly func BSTARTTMATMULMXACCEncodingMatches(
    operation: CommandOperation) => boolean
begin
    return operation ==
        CommandOperation_bstart_tmatmulmx_acc_32_70fa59b0ab4c;
end;
readonly func BSTARTTMATMULMXACCTileOperation()
    => TileOperation
begin
    return TileOperation_TMATMUL_MX_ACC;
end;

readonly func BSTARTTMATMULMXACCCubeFunction()
    => integer {0..31}
begin
    return 6;
end;

readonly func BSTARTTMATMULMXACCSharedOperandsAllowed()
    => boolean
begin
    return TRUE;
end;

readonly func BSTARTTMATMULMXACCHandler()
    => CommandSemanticHandler
begin
    return CommandHandler_ExecuteBundleStart;
end;

func ExecuteBSTARTTMATMULMXACC(
    rules: NumericApplicabilityRuleSet, instruction: bits(64),
    length_bits: integer {16,32,48,64}, descriptor: BundleOperationDescriptor)
    => CommandExecutionStatus
begin
    // DOC-BEGIN: decode
    // The matched form binds the operation selector and DataType in descriptor.
    let kind = BundleKind_TileMatrix;
    let bytes = length_bits DIV 8;
    // DOC-END: decode

    // DOC-BEGIN: operation
    let start = ReadTPC();
    let next = start + (Zeros{PTO_XLEN} + bytes);
    return OpenBundleAfterPredecessor(rules, instruction, descriptor,
        kind, BundleTransfer_Fallthrough, start, next, next, next);
    // DOC-END: operation
end;
