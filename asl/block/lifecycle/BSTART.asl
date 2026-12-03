// PTO-INSTRUCTION: {"assembly":["BSTART DIRECT, <label>","BSTART COND, <label>"],"block":[],"catalog_indices":[13,14],"catalog_records":[{"asm":"BSTART DIRECT, <label>","constraints":[],"encoding":[{"index":0,"mask":"0x0000007f","match":"0x00000011","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"simm25","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":25}],"signedness":"signed","width":25}],"form_id":"bstart_32_7eb93b649748","length_bits":32,"mnemonic":"BSTART","semantic_family":"CMD","semantic_group":"Bundle Split","semantic_handler":"ExecuteBundleStart","semantic_summary":"Initializes the single BARG continuation record after any retiring block commits successfully.","status":"accepted"},{"asm":"BSTART COND, <label>","constraints":[],"encoding":[{"index":0,"mask":"0x0000007f","match":"0x00000021","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"simm25","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":25}],"signedness":"signed","width":25}],"form_id":"bstart_32_e11e678a32ac","length_bits":32,"mnemonic":"BSTART","semantic_family":"CMD","semantic_group":"Bundle Split","semantic_handler":"ExecuteBundleStart","semantic_summary":"Initializes the single BARG continuation record after any retiring block commits successfully.","status":"accepted"}],"classification":["lifecycle"],"contract":{"block_composition":["none"],"canonical_assembly":["BSTART DIRECT, <label>","BSTART COND, <label>"],"defaults":["simm25 zero is a real zero displacement, so BARG.BPCN equals the BSTART address P."],"encoding_class":"standalone-encoded","examples":["BSTART DIRECT, <label>"],"exceptions":["An odd computed BARG.BPCN raises Fault_InstructionPC before changing BARG.","A failed retiring-block commit preserves the retiring BARG and does not install the candidate BARG."],"field_contracts":{},"field_zero_meanings":{"simm25":"Encoded zero supplies a zero displacement or zero immediate value."},"legality":["The low-seven-bit 0010001 form is DIRECT only; CALL is not an alias.","The low-seven-bit 0100001 form is COND only."],"memory_effects":["Any memory effects of the retiring block complete before the new BARG is installed; BSTART itself performs no memory access."],"operands":[{"field":"simm25","role":"25-bit signed bundle target displacement"}],"ordering":["Decode and candidate-target validation precede retiring-block commit; successful commit precedes atomic publication of the new BARG."],"standalone_opcode":true,"state_effects":["DIRECT installs BARG.BPC=P, BlockType=STD, BPCN=P+(SignExtend(simm25)<<1), TYPE=DIRECT, TAKEN=1.","COND installs the same BPC/BlockType/BPCN fields with TYPE=COND and TAKEN=0; SETC.* may update TAKEN and SETC.TGT may update BPCN before commit.","Neither form selects BPCN at decode; BSTOP or the next BSTART is the continuation boundary."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-COMMIT-VALIDATION","PTO-BLOCK-MODEL-DISPATCH-DECODE"],"id":"PTO-BLOCK-BSTART","mnemonic":"BSTART","summary":"Initializes the single BARG continuation record after any retiring block commits successfully.","surface":"block"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-BSTART-DECISION-BINDING-001
// ndf: kind=contract level=L1 layer=block status=accepted
// BSTART MUST implement the mnemonic-local canonical assembly, encoded
// legality, defaults, state and memory effects, ordering, and fault boundaries
// declared in this owner. The operation region below is the executable binding
// for every accepted decision that names this mnemonic.
// NDF-END: PTO-BSTART-DECISION-BINDING-001
readonly func BSTARTEncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_bstart_32_7eb93b649748) ||
           (operation == CommandOperation_bstart_32_e11e678a32ac);
end;
readonly func BSTARTHandler() => CommandSemanticHandler
begin
    return CommandHandler_ExecuteBundleStart;
end;

readonly func BSTARTBundleKind()
    => BundleKind
begin
    return BundleKind_Standard;
end;

pure func BSTARTStartsBundle()
    => boolean
begin
    return TRUE;
end;

func ExecuteBSTART(
    rules: NumericApplicabilityRuleSet, instruction: bits(64),
    form: integer {0..PTO_COMMAND_FORM_COUNT-1},
    length_bits: integer {16,32,48,64}, descriptor: BundleOperationDescriptor)
    => CommandExecutionStatus
begin
    // DOC-BEGIN: decode
    let transfer = CommandBundleTransferOfForm(form);
    let displacement = LSL(CommandSignedOffsetOfForm(instruction, form), 1);
    let bytes = length_bits DIV 8;
    // DOC-END: decode

    // DOC-BEGIN: operation
    let start = ReadTPC();
    let next = start + (Zeros{PTO_XLEN} + bytes);
    let target = start + displacement;
    return OpenBundleAfterPredecessor(rules, instruction, descriptor,
        BundleKind_Standard, transfer, start, target, next, next);
    // DOC-END: operation
end;
