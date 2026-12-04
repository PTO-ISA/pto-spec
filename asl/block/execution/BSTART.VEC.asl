// PTO-INSTRUCTION: {"alias_engine":"VEC","alias_of":"BSTART.TEPL","assembly":["BSTART.VEC TileOp, DataType"],"block":[],"catalog_indices":[],"catalog_records":[],"classification":["execution"],"contract":{"block_composition":["TileOp resolves to one assigned TEPL Mode:Function selector whose execution engine is VEC; the alias adds no encoding bits or ownership.","The resulting block uses the same descriptor, header composition, commit, and rollback rules as BSTART.TEPL."],"canonical_assembly":["BSTART.VEC TileOp, DataType"],"defaults":["BSTART.VEC is a canonical engine alias for BSTART.TEPL; it owns no separate encoding or default."],"encoding_class":"encoding-alias","examples":["BSTART.VEC TADD, FP32"],"exceptions":["An unknown TileOp, selector hole, SFU/TLSU/CUBE operation, reserved DataType, or invalid descriptor raises before predecessor retirement or new BARG effects."],"field_contracts":{"DataType":{"ref":"PTO-FIELD-BLOCK-DATATYPE"}},"field_zero_meanings":{},"legality":["TileOp must name an assigned direct operation carried by BSTART.TEPL and assigned to VEC.","The spelling owns no separate encoding; the resolved Mode:Function and DataType bits are exactly the BSTART.TEPL carrier bits.","Canonical assembly and disassembly use BSTART.VEC for every VEC operation."],"memory_effects":["none"],"operands":[{"field":"TileOp","role":"assigned VEC operation mnemonic that resolves the Mode:Function selector"},{"field":"DataType","role":"tile element data type selector"}],"ordering":["Alias resolution, VEC-engine match, carrier fields, and descriptor legality precede predecessor retirement and BARG publication."],"standalone_opcode":false,"state_effects":["Installs exactly the BSTART.TEPL descriptor resolved from TileOp and DataType; this alias has no additional state.","The selected VEC operation executes only when the block commits."]},"depends_on":["PTO-BLOCK-BSTART-TEPL"],"id":"PTO-BLOCK-BSTART-VEC","mnemonic":"BSTART.VEC","summary":"Canonical Block-start spelling for an operation assigned to the VEC execution engine.","surface":"block"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-BSTART-VEC-DECISION-BINDING-001
// ndf: kind=contract level=L1 layer=block status=accepted
// BSTART.VEC MUST implement the mnemonic-local canonical assembly, encoded
// legality, defaults, state and memory effects, ordering, and fault boundaries
// declared in this owner. The operation region below is the executable binding
// for every accepted decision that names this mnemonic.
// NDF-END: PTO-BSTART-VEC-DECISION-BINDING-001
readonly func BSTARTVECEncodingMatches(
    operation: CommandOperation) => boolean
begin
    return BSTARTTEPLEncodingMatches(operation);
end;
readonly func BSTARTVECHandler() => CommandSemanticHandler
begin
    return BSTARTTEPLHandler();
end;

pure func BSTARTVECAliasEngine() => TileExecutionEngine
begin
    return TileEngine_VEC;
end;

pure func BSTARTVECAcceptsTileOperation(
    operation: integer {0..PTO_TILE_OPERATION_COUNT-1}) => boolean
begin
    return TileTEPLAliasAcceptsOperation(TileTEPLAlias_VEC, operation);
end;

func ExecuteBSTARTVEC(
    rules: NumericApplicabilityRuleSet, instruction: bits(64),
    length_bits: integer {16,32,48,64}, carrier: BundleOperationDescriptor)
    => CommandExecutionStatus
begin
    // DOC-BEGIN: decode
    // The assigned VEC alias is encoded by the BSTART.TEPL carrier.
    let descriptor = carrier;
    // DOC-END: decode

    // DOC-BEGIN: operation
    return ExecuteBSTARTTEPL(rules, instruction, length_bits, descriptor);
    // DOC-END: operation
end;
