// PTO-INSTRUCTION: {"assembly":["MCOPY [RegSrc0, RegSrc1, RegSrc2]"],"block":[],"catalog_indices":[69],"catalog_records":[{"asm":"MCOPY [RegSrc0, RegSrc1, RegSrc2]","constraints":[{"field":"RegSrc0","operator":"one-of","values":[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23]},{"field":"RegSrc1","operator":"one-of","values":[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23]},{"field":"RegSrc2","operator":"one-of","values":[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23]}],"encoding":[{"index":0,"mask":"0x06007fff","match":"0x00000031","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RegSrc0","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"RegSrc1","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"RegSrc2","pieces":[{"instruction_lsb":27,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"mcopy_32_4fc4a803e995","length_bits":32,"mnemonic":"MCOPY","semantic_family":"CMD","semantic_group":"Bundle Split","semantic_handler":"ExecuteMemoryCopy","semantic_summary":"Copies a non-overlapping byte range in restartable forward memory steps.","status":"accepted"}],"classification":["lifecycle"],"contract":{"block_composition":["MCOPY is one standalone template block. It retires only after the complete byte range has copied or after a legal zero-length no-op."],"canonical_assembly":["MCOPY [RegSrc0, RegSrc1, RegSrc2]"],"defaults":["No operand is omitted. RegSrc0, RegSrc1, and RegSrc2 are absolute GPR selectors 0..23; selector zero reads architectural zero.","RegSrc2 supplies the complete unsigned XLEN byte count. Zero length is legal and performs no memory access."],"encoding_class":"standalone-encoded","examples":["MCOPY [a0, a1, a2]"],"exceptions":["Selector codes 24..31, a wrapping source or destination interval, or overlapping nonempty intervals raise Fault_IllegalInstruction before register-dependent memory, event, reservation, progress, last-command, or TPC effects.","A source or destination access fault is precise to the current memory step. Earlier completed steps remain visible; the rejected step has no read, write, event, reservation, or progress effect."],"field_contracts":{},"field_zero_meanings":{"RegSrc0":"Encoded zero reads destination byte address zero.","RegSrc1":"Encoded zero reads source byte address zero.","RegSrc2":"Encoded zero reads length zero and selects the legal memory-free no-op."},"legality":["Each RegSrc field accepts exactly absolute GPR selectors 0..23. Relative T/U selector codes 24..31 are reserved for MCOPY.","For nonzero length, both half-open intervals must be non-wrapping and disjoint."],"memory_effects":["Copy forward from source to destination in 8-, 4-, 2-, or 1-byte steps. Each step probes source and destination before reading, then records the source load and destination store in program order.","The step write invalidates an overlapping local reservation. A successful zero-length command performs no access and does not change reservation state."],"operands":[{"field":"RegSrc0","role":"absolute GPR containing destination byte address"},{"field":"RegSrc1","role":"absolute GPR containing source byte address"},{"field":"RegSrc2","role":"absolute GPR containing complete unsigned XLEN byte count"}],"ordering":["Each source read precedes its corresponding destination write. The write and progress advance commit together at one restart boundary.","On recovery the template resumes from its saved operand snapshot and first uncommitted byte without rereading GPRs or repeating earlier memory events."],"standalone_opcode":true,"state_effects":["At accepted start, snapshot destination, source, length, instruction PC, and zero progress into trap-preserved MemoryCopyTemplateState.","After the final step, clear active progress, record the original destination and full length as the last memory command, and retire exactly once."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-COMMIT-EFFECTS","PTO-BLOCK-MODEL-DISPATCH-DECODE"],"id":"PTO-BLOCK-MCOPY","mnemonic":"MCOPY","summary":"Copies a non-overlapping byte range in restartable forward memory steps.","surface":"block"}
// NDF-BEGIN: PTO-MCOPY-RESTART-001
// ndf: kind=contract level=L1 layer=block status=accepted
// MCOPY MUST snapshot absolute GPR destination, source, and complete XLEN
// length, reject wrapping or overlapping nonempty ranges, and copy forward.
// Each memory step MUST be an exact restart boundary and MUST NOT be repeated.
// NDF-END: PTO-MCOPY-RESTART-001
readonly func MCOPYEncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_mcopy_32_4fc4a803e995);
end;
readonly func MCOPYHandler() => CommandSemanticHandler
begin
    return CommandHandler_ExecuteMemoryCopy;
end;

pure func MCOPYMemoryStepRestartable()
    => boolean
begin
    return TRUE;
end;

pure func MCOPYForbidsOverlap()
    => boolean
begin
    return TRUE;
end;
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}

func ExecuteMCOPY(instruction: bits(64),
                  form: integer {0..PTO_COMMAND_FORM_COUNT-1})
begin
    // DOC-BEGIN: decode
    // Shared decode restricts selectors to absolute GPRs.
    let d = CommandDecodedReg5(instruction, form, CommandField_RegSrc0);
    let s = CommandDecodedReg5(instruction, form, CommandField_RegSrc1);
    let n = CommandDecodedReg5(instruction, form, CommandField_RegSrc2);
    // DOC-END: decode

    // DOC-BEGIN: operation
    if _MemoryCopyTemplate.active then
        // Retry from the saved operands and exact committed progress.
        ExecuteMemoryCopyTemplate(_MemoryCopyTemplate.destination,
            _MemoryCopyTemplate.source, _MemoryCopyTemplate.length);
    else
        let destination = ReadGPR(d as GPRIndex);
        let source = ReadGPR(s as GPRIndex);
        let length = ReadGPR(n as GPRIndex);
        ExecuteMemoryCopyTemplate(destination, source, length);
    end;
    // DOC-END: operation
end;

pure func MemoryCopyRangesOverlap(destination: Word,
                                  source: Word,
                                  length: Word) => boolean
begin
    if length == Zeros{PTO_XLEN} then
        return FALSE;
    end;
    let destination_end = destination + length;
    let source_end = source + length;
    return UInt(destination) < UInt(source_end) &&
           UInt(source) < UInt(destination_end);
end;

pure func MemoryCopyStepSize(remaining: Word) => integer {1,2,4,8}
begin
    assert remaining != Zeros{PTO_XLEN};
    if UInt(remaining) >= 8 then
        return 8;
    elsif UInt(remaining) >= 4 then
        return 4;
    elsif UInt(remaining) >= 2 then
        return 2;
    else
        return 1;
    end;
end;

func StartMemoryCopyTemplate(destination: Word,
                             source: Word,
                             length: Word) => boolean
begin
    if MemoryRangeWraps(destination, length) ||
       MemoryRangeWraps(source, length) ||
       MemoryCopyRangesOverlap(destination, source, length) then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return FALSE;
    end;

    _MemoryCopyTemplate.active = TRUE;
    _MemoryCopyTemplate.instruction_pc = ReadTPC();
    _MemoryCopyTemplate.destination = destination;
    _MemoryCopyTemplate.source = source;
    _MemoryCopyTemplate.length = length;
    _MemoryCopyTemplate.progress = Zeros{PTO_XLEN};
    return TRUE;
end;

func CompleteMemoryCopyTemplate()
begin
    _LastMemoryCommandAddress = _MemoryCopyTemplate.destination;
    _LastMemoryCommandSize = _MemoryCopyTemplate.length;
    _MemoryCopyTemplate.active = FALSE;
end;

func ExecuteMemoryCopyStep()
begin
    let progress = _MemoryCopyTemplate.progress;
    let remaining = _MemoryCopyTemplate.length - progress;
    let step_size = MemoryCopyStepSize(remaining);
    let step_word = NaturalToWord(
        step_size as integer {0..262144});
    let source_address = _MemoryCopyTemplate.source + progress;
    let destination_address = _MemoryCopyTemplate.destination + progress;

    // Both accesses are probed before the source value is observed.  A
    // rejected destination therefore cannot leave a source read or event.
    let source_probe = ProbeDataAccess(
        source_address,
        step_size,
        1,
        FALSE);
    let destination_probe = ProbeDataAccess(
        destination_address,
        step_size,
        1,
        TRUE);
    if RaiseDataAccessFault(source_probe, source_address) then
        return;
    elsif RaiseDataAccessFault(destination_probe, destination_address) then
        return;
    end;

    let value = LoadTranslatedUnsigned(
        source_probe.translated_address,
        step_size);
    RecordLegacyExcludedLoadEvent(
        source_probe.translated_address,
        step_size,
        value,
        MemoryOrder_Relaxed);
    StoreTranslatedForMemoryRequest(
        destination_address,
        destination_probe.translated_address,
        step_size,
        value,
        MemoryShareability_Private,
        MemoryRequestClass_LegacyExcluded);
    RecordLegacyExcludedStoreEvent(
        destination_probe.translated_address,
        step_size,
        value,
        MemoryOrder_Relaxed);
    _MemoryCopyTemplate.progress = progress + step_word;
end;

func ExecuteMemoryCopyTemplate(destination: Word,
                               source: Word,
                               length: Word)
begin
    if !_MemoryCopyTemplate.active then
        if !StartMemoryCopyTemplate(destination, source, length) then
            return;
        end;
    end;

    if _MemoryCopyTemplate.instruction_pc != ReadTPC() then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return;
    end;

    for step = 0 to PTO_MODEL_MEMORY_BYTES - 1
        looplimit PTO_MODEL_MEMORY_BYTES do
        if _MemoryCopyTemplate.active &&
           _LastFault == Fault_None then
            if _MemoryCopyTemplate.progress ==
               _MemoryCopyTemplate.length then
                CompleteMemoryCopyTemplate();
            else
                ExecuteMemoryCopyStep();
            end;
        end;
    end;

    if _MemoryCopyTemplate.active &&
       _LastFault == Fault_None &&
       _MemoryCopyTemplate.progress == _MemoryCopyTemplate.length then
        CompleteMemoryCopyTemplate();
    end;
end;
