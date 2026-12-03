// PTO-INSTRUCTION: {"assembly":["FRET.STK [ra ~ RegDstn], sp!, uimm"],"block":[],"catalog_indices":[65],"catalog_records":[{"asm":"FRET.STK [ra ~ RegDstn], sp!, uimm","constraints":[{"field":"DstBegin","operator":"one-of","values":[10]},{"field":"DstEnd","operator":"one-of","values":[2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23]}],"encoding":[{"index":0,"mask":"0x0000707f","match":"0x00003041","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"DstBegin","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"DstEnd","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"uimm","pieces":[{"instruction_lsb":25,"value_lsb":0,"width":7},{"instruction_lsb":7,"value_lsb":7,"width":5}],"signedness":"unsigned","width":12}],"form_id":"fret_stk_32_4fe246bd8241","length_bits":32,"mnemonic":"FRET.STK","semantic_family":"CMD","semantic_group":"Bundle Split","semantic_handler":"ExecuteFrameReturnStack","semantic_summary":"Restores a restartable stack frame whose first stack slot supplies the validated return target.","status":"accepted"}],"classification":["lifecycle"],"contract":{"block_composition":["none"],"canonical_assembly":["FRET.STK [ra ~ RegDstn], sp!, uimm"],"defaults":["The inclusive register range is the ring R2..R23. Singleton, full-ring, and wraparound ranges are assigned.","uimm is always present and encodes the frame byte count scaled by eight: the semantic byte count is the encoded value shifted left by three, so the encoding supplies only multiples of eight; encoded zero is real zero and is illegal because every assigned range contains at least one register.","The range must begin at architectural ra (R10); stack slot zero supplies both restored ra and the return target."],"encoding_class":"standalone-encoded","examples":["FRET.STK [ra ~ RegDstn], sp!, uimm"],"exceptions":["Reserved endpoints or an insufficient frame size raise Fault_IllegalInstruction before sp, register, memory, target, progress, or TPC effects.","Each eight-byte stack access is a restart boundary. A recoverable access fault preserves earlier committed events and retries exactly the first uncommitted event from trap-preserved template state.","An odd slot-zero value raises Fault_InstructionPC before ra, target, slot-zero progress, or later-register effects; an earlier committed sp adjustment remains restart-visible."],"field_contracts":{},"field_zero_meanings":{"DstBegin":"Encoded zero is outside the callee-save ring and is reserved.","DstEnd":"Encoded zero is outside the callee-save ring and is reserved.","uimm":"Encoded zero is a real zero-byte frame size and is illegal for every nonempty range."},"legality":["DstBegin and DstEnd select the inclusive R2..R23 callee-save ring; every endpoint outside 2..23 is reserved before effects.","If the range contains N registers, uimm must be at least 8*N bytes. The encoding supplies only multiples of eight.","DstBegin must encode R10 exactly; other otherwise legal ring endpoints are reserved for FRET.STK."],"memory_effects":["Load one aligned eight-byte value per selected destination; slot zero is the return-target load and remains an exact restart boundary."],"operands":[{"field":"DstBegin","role":"first register in the inclusive R2..R23 ring range"},{"field":"DstEnd","role":"last register in the inclusive R2..R23 ring range"},{"field":"uimm","role":"frame byte count, encoded in multiples of eight"}],"ordering":["Add uimm to sp, load and validate slot zero before restoring ra, then restore the remaining selected registers in ring order.","After the final restore, publish the validated slot-zero target to TPC; the command does not perform a sequential TPC increment."],"standalone_opcode":true,"state_effects":["Slot zero updates both architectural ra and the retained return-address state; subsequent slots restore the rest of the inclusive range.","Completion decrements nonzero frame depth, publishes the last-frame tuple, clears progress, and transfers to the validated target."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-DISPATCH-DECODE","PTO-BLOCK-MODEL-LIFECYCLE-LIFETIME"],"id":"PTO-BLOCK-FRET-STK","mnemonic":"FRET.STK","summary":"Restores a restartable stack frame whose first stack slot supplies the validated return target.","surface":"block"}
// NDF-BEGIN: PTO-FRET-STK-RESTARTABLE-FRAME-001
// ndf: kind=contract level=L1 layer=block status=accepted
// FRET.STK MUST begin its inclusive ring at ra, load and validate stack slot
// zero as the target, then restore remaining slots and publish that target.
// NDF-END: PTO-FRET-STK-RESTARTABLE-FRAME-001
readonly func FRETSTKEncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_fret_stk_32_4fe246bd8241);
end;
readonly func FRETSTKHandler() => CommandSemanticHandler
begin
    return CommandHandler_ExecuteFrameReturnStack;
end;

func ExecuteFRETSTK(instruction: bits(64),
                 form: integer {0..PTO_COMMAND_FORM_COUNT-1})
begin
    // DOC-BEGIN: decode
    let first = CommandDecodedReg5(instruction, form, CommandField_DstBegin);
    let last = CommandDecodedReg5(instruction, form, CommandField_DstEnd);
    let size = LSL(CommandDecodedWord(instruction, form, CommandField_uimm), 3);
    let kind = FrameTemplate_ReturnStack;
    // DOC-END: decode

    // DOC-BEGIN: operation
    ExecuteFrameTemplate(kind, first, last, size);
    // DOC-END: operation
end;

pure func FRETSTKUsesInclusiveRegisterRange()
    => boolean
begin
    return TRUE;
end;

pure func FRETSTKRejectsInvalidFrameRange()
    => boolean
begin
    return TRUE;
end;
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
