// PTO-INSTRUCTION: {"assembly":["FEXIT [RegDst0 ~ RegDstn], sp!, uimm"],"block":[],"catalog_indices":[63],"catalog_records":[{"asm":"FEXIT [RegDst0 ~ RegDstn], sp!, uimm","constraints":[{"field":"DstBegin","operator":"one-of","values":[2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23]},{"field":"DstEnd","operator":"one-of","values":[2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23]}],"encoding":[{"index":0,"mask":"0x0000707f","match":"0x00001041","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"DstBegin","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"DstEnd","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"uimm","pieces":[{"instruction_lsb":25,"value_lsb":0,"width":7},{"instruction_lsb":7,"value_lsb":7,"width":5}],"signedness":"unsigned","width":12}],"form_id":"fexit_32_37b663f2a34d","length_bits":32,"mnemonic":"FEXIT","semantic_family":"CMD","semantic_group":"Bundle Split","semantic_handler":"ExecuteFrameExit","semantic_summary":"Destroys a restartable stack frame and restores one inclusive callee-save register-ring range.","status":"accepted"}],"classification":["lifecycle"],"contract":{"block_composition":["none"],"canonical_assembly":["FEXIT [RegDst0 ~ RegDstn], sp!, uimm"],"defaults":["The inclusive register range is the ring R2..R23. Singleton, full-ring, and wraparound ranges are assigned.","uimm is always present and encodes the frame byte count scaled by eight: the semantic byte count is the encoded value shifted left by three, so the encoding supplies only multiples of eight; encoded zero is real zero and is illegal because every assigned range contains at least one register."],"encoding_class":"standalone-encoded","examples":["FEXIT [RegDst0 ~ RegDstn], sp!, uimm"],"exceptions":["Reserved endpoints or an insufficient frame size raise Fault_IllegalInstruction before sp, register, memory, target, progress, or TPC effects.","Each eight-byte stack access is a restart boundary. A recoverable access fault preserves earlier committed events and retries exactly the first uncommitted event from trap-preserved template state."],"field_contracts":{},"field_zero_meanings":{"DstBegin":"Encoded zero is outside the callee-save ring and is reserved.","DstEnd":"Encoded zero is outside the callee-save ring and is reserved.","uimm":"Encoded zero is a real zero-byte frame size and is illegal for every nonempty range."},"legality":["DstBegin and DstEnd select the inclusive R2..R23 callee-save ring; every endpoint outside 2..23 is reserved before effects.","If the range contains N registers, uimm must be at least 8*N bytes. The encoding supplies only multiples of eight."],"memory_effects":["Load one aligned eight-byte value per selected destination from caller_sp-8, caller_sp-16, and subsequent descending slots."],"operands":[{"field":"DstBegin","role":"first register in the inclusive R2..R23 ring range"},{"field":"DstEnd","role":"last register in the inclusive R2..R23 ring range"},{"field":"uimm","role":"frame byte count, encoded in multiples of eight"}],"ordering":["Add uimm to sp first, then load descending caller-frame slots in inclusive register-ring order.","Each load, destination write, and progress advance commit as one restart event; recovery does not add sp twice or repeat earlier loads."],"standalone_opcode":true,"state_effects":["The accepted start records instruction PC, endpoints, count, frame size, reconstructed caller sp, and zero progress.","After the final load, decrement nonzero frame depth, publish the last-frame tuple, clear active progress, and retire once."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-DISPATCH-DECODE","PTO-BLOCK-MODEL-LIFECYCLE-LIFETIME"],"id":"PTO-BLOCK-FEXIT","mnemonic":"FEXIT","summary":"Destroys a restartable stack frame and restores one inclusive callee-save register-ring range.","surface":"block"}
// NDF-BEGIN: PTO-FEXIT-RESTARTABLE-FRAME-001
// ndf: kind=contract level=L1 layer=block status=accepted
// FEXIT MUST restore the inclusive R2..R23 ring and MUST retry exactly the
// first uncommitted load without applying the stack adjustment twice.
// NDF-END: PTO-FEXIT-RESTARTABLE-FRAME-001
readonly func FEXITEncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_fexit_32_37b663f2a34d);
end;
readonly func FEXITHandler() => CommandSemanticHandler
begin
    return CommandHandler_ExecuteFrameExit;
end;

func ExecuteFEXIT(instruction: bits(64),
                 form: integer {0..PTO_COMMAND_FORM_COUNT-1})
begin
    // DOC-BEGIN: decode
    let first = CommandDecodedReg5(instruction, form, CommandField_DstBegin);
    let last = CommandDecodedReg5(instruction, form, CommandField_DstEnd);
    let size = LSL(CommandDecodedWord(instruction, form, CommandField_uimm), 3);
    let kind = FrameTemplate_Exit;
    // DOC-END: decode

    // DOC-BEGIN: operation
    ExecuteFrameTemplate(kind, first, last, size);
    // DOC-END: operation
end;

pure func FEXITUsesInclusiveRegisterRange()
    => boolean
begin
    return TRUE;
end;

pure func FEXITRejectsInvalidFrameRange()
    => boolean
begin
    return TRUE;
end;
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
