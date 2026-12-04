// PTO-INSTRUCTION: {"assembly":["L.BSTOP"],"block":[],"catalog_indices":[72],"catalog_records":[{"asm":"L.BSTOP","constraints":[],"encoding":[{"index":0,"mask":"0xffffffff","match":"0x0000000f","width_bits":32},{"index":1,"mask":"0xffffffff","match":"0x00000001","width_bits":32}],"encoding_kind":"L64","fields":[],"form_id":"l_bstop_64_94c7f0a5e8b3","length_bits":64,"mnemonic":"L.BSTOP","semantic_family":"CMD","semantic_group":"Bundle Split","semantic_handler":"ExecuteBundleStop","semantic_summary":"Commits the current bundle and transfers to its selected continuation.","status":"accepted"}],"classification":["lifecycle"],"contract":{"block_composition":["none"],"canonical_assembly":["L.BSTOP"],"defaults":["The instruction has no encoded operand field and therefore no operand default."],"encoding_class":"standalone-encoded","examples":["L.BSTOP"],"exceptions":["No active block raises Fault_BundleControl.","Schema, applicability, execution, or final-PC faults reject before block-private state is cleared."],"field_contracts":{},"field_zero_meanings":{},"legality":["The low 32-bit word is exactly 0x0000000f and the high 32-bit word is exactly 0x00000001."],"memory_effects":["Commits every architecture-visible memory effect of the active block before selecting its continuation."],"operands":[],"ordering":["Validate the active block and final BARG continuation, execute the selected block operation, then select BARG.BPCN or the sequential PC and clear block-private state."],"standalone_opcode":true,"state_effects":["Commits the active block, selects BARG.BPCN for DIRECT/CALL/IND/ICALL/RET or taken COND, otherwise selects the sequential PC.","After successful commit, clears BARG, BPC, descriptor fields, dimensions, operand bindings, attributes, and active/body state."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-COMMIT-VALIDATION"],"id":"PTO-BLOCK-L-BSTOP","mnemonic":"L.BSTOP","summary":"Commits the current bundle and transfers to its selected continuation.","surface":"block"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-L-BSTOP-DECISION-BINDING-001
// ndf: kind=contract level=L1 layer=block status=accepted
// L.BSTOP MUST implement the mnemonic-local canonical assembly, encoded
// legality, defaults, state and memory effects, ordering, and fault boundaries
// declared in this owner. The operation region below is the executable binding
// for every accepted decision that names this mnemonic.
// NDF-END: PTO-L-BSTOP-DECISION-BINDING-001
readonly func LBSTOPEncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_l_bstop_64_94c7f0a5e8b3);
end;
readonly func LBSTOPHandler() => CommandSemanticHandler
begin
    return CommandHandler_ExecuteBundleStop;
end;

pure func LBSTOPCommitsActiveBundle()
    => boolean
begin
    return TRUE;
end;

pure func LBSTOPClearsHeaderState()
    => boolean
begin
    return TRUE;
end;

func ExecuteLBSTOP() => boolean
begin
    // DOC-BEGIN: decode
    let bytes = 8;
    // DOC-END: decode

    // DOC-BEGIN: operation
    let continuation = ReadTPC() + (Zeros{PTO_XLEN} + bytes);
    return CompleteBundleAt(continuation);
    // DOC-END: operation
end;
