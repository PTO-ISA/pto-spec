// PTO-INSTRUCTION: {"assembly":["B.HINT {BR.{likely, unlikely}, TEMP.{hot, warm, cool, none}, PRFSIZE}","B.HINT TRACE.{begin, end}","B.HINT BR.LIKELY <simm16>"],"block":[],"catalog_indices":[5,6,105],"catalog_records":[{"asm":"B.HINT {BR.{likely, unlikely}, TEMP.{hot, warm, cool, none}, PRFSIZE}","constraints":[],"encoding":[{"index":0,"mask":"0x00087fff","match":"0x00000033","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"L/UL","pieces":[{"instruction_lsb":16,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"V","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"prefetch_size","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":12}],"signedness":"encoding-defined","width":12},{"name":"temp","pieces":[{"instruction_lsb":17,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2}],"form_id":"b_hint_32_69d942ff1583","length_bits":32,"mnemonic":"B.HINT","semantic_family":"CMD","semantic_group":"Bundle Hint","semantic_handler":"SetBundleHint","semantic_summary":"Records one optional per-block branch, temperature, prefetch-size, or trace-boundary hint without changing functional results.","status":"accepted"},{"asm":"B.HINT TRACE.{begin, end}","constraints":[],"encoding":[{"index":0,"mask":"0xffff7fff","match":"0x00001033","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"B/E","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1}],"form_id":"b_hint_32_f7d01d734925","length_bits":32,"mnemonic":"B.HINT","semantic_family":"CMD","semantic_group":"Bundle Hint","semantic_handler":"SetBundleHint","semantic_summary":"Records one optional per-block branch, temperature, prefetch-size, or trace-boundary hint without changing functional results.","status":"accepted"},{"asm":"B.HINT BR.LIKELY <simm16>","constraints":[],"encoding":[{"index":0,"mask":"0x00007fff","match":"0x00002033","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"simm16","pieces":[{"instruction_lsb":16,"value_lsb":0,"width":16}],"signedness":"signed","width":16},{"name":"V","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1}],"form_id":"b_hint_32_br_likely","length_bits":32,"mnemonic":"B.HINT","semantic_family":"CMD","semantic_group":"Bundle Hint","semantic_handler":"SetBundleHint","semantic_summary":"Predicts the indirect block target relative to the block BPC without changing the functional target.","status":"accepted"}],"classification":["lifecycle"],"contract":{"block_composition":["Ordinary form: optional once after BSTART and before the block body.","TRACE form: acts as a block start only when predecessor commit selects the fetched TRACE PC, and an installed trace block must later be terminated by BSTOP or the next block start.","BR.LIKELY form: optional once in an ordinary block header; its target prediction is meaningful only for an indirect transfer."],"canonical_assembly":["B.HINT {BR.{likely, unlikely}, TEMP.{hot, warm, cool, none}, PRFSIZE}","B.HINT TRACE.{begin, end}","B.HINT BR.LIKELY <simm16>"],"defaults":["An ordinary block may omit B.HINT; omission supplies no branch, temperature, or prefetch guidance.","For the ordinary form V=0 disables branch guidance, L/UL=0 denotes unlikely/fallthrough, temp=0 denotes none, and prefetch_size=0 requests no cache-line prefetch.","For TRACE, B/E=0 denotes begin and B/E=1 denotes end.","For BR.LIKELY, V=0 makes the target prediction unusable and simm16=0 predicts the block BPC."],"encoding_class":"standalone-encoded","examples":["B.HINT {BR.likely, TEMP.hot, 64}","B.HINT TRACE.begin","B.HINT BR.LIKELY 8"],"exceptions":["An ordinary B.HINT outside an active block header or a duplicate ordinary B.HINT raises Illegal Block Exception before hint state changes.","If TRACE cannot retire an active predecessor block, the predecessor fault is preserved and the trace block is not opened. If predecessor commit selects another PC, TRACE changes no hint or trace state."],"field_contracts":{},"field_zero_meanings":{"V":"branch hint invalid; implementation predicts normally","L/UL":"unlikely branch / likely fallthrough when V is one","temp":"none","prefetch_size":"no cache-line prefetch","B/E":"TRACE.begin","simm16":"predicted target equals the block BPC"},"legality":["An ordinary B.HINT is legal only after BSTART and before the block body, and at most one B.HINT may belong to that block header.","A second ordinary B.HINT raises Illegal Block Exception before replacing the first hint.","B.HINT TRACE is a special block-start operation. It first retires any active predecessor block and opens a new empty fallthrough block only when the committed TPC equals the fetched TRACE PC.","BR.LIKELY is legal only in an ordinary block header and shares the one-hint limit. Its target is advisory: an unavailable, unaligned, or non-selected target changes only prediction, never a functional target or fault."],"memory_effects":["none"],"operands":[{"field":"V","role":"branch-hint validity: 0 invalid, 1 valid"},{"field":"L/UL","role":"when V=1, 0 unlikely/fallthrough and 1 likely/taken"},{"field":"temp","role":"temperature: 0 none, 1 cool, 2 warm, 3 hot"},{"field":"prefetch_size","role":"number of cache lines to prefetch beginning with the cache line containing the current block instruction"},{"field":"B/E","role":"trace boundary: 0 begin, 1 end"},{"field":"simm16","role":"advisory signed halfword target displacement from the block BPC"}],"ordering":["Ordinary hints update the active header in place. TRACE first commits any active predecessor, verifies that its selected TPC is the fetched TRACE PC, and only then installs and records the empty trace block.","BR.LIKELY records only pending prediction state; it does not affect decode, legality, control flow, or commit."],"standalone_opcode":true,"state_effects":["Decode and retain the selected hint fields as pending state of the active block and increment the non-functional hint epoch.","TRACE.begin or TRACE.end opens an empty block and records its boundary kind only at a predecessor-selected boundary; skipped TRACE changes no hint state. An installed TRACE does not complete its new block.","BR.LIKELY retains V and simm16 as advisory per-block target-prediction state."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING"],"id":"PTO-BLOCK-B-HINT","mnemonic":"B.HINT","summary":"Records one optional per-block branch, temperature, prefetch-size, or trace-boundary hint without changing functional results.","surface":"block"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-B-HINT-LIFECYCLE-001
// ndf: kind=contract level=L1 layer=block status=accepted
// An ordinary B.HINT MUST occur at most once in an active block header and
// MUST NOT change functional results. The BR.LIKELY form MUST record only an
// advisory signed halfword target displacement from the block BPC; it MUST NOT
// constrain or replace the functional indirect target. B.HINT TRACE MUST begin
// an empty block only when predecessor commit selects the fetched TRACE PC;
// otherwise TRACE MUST preserve the selected TPC and MUST NOT change hint
// state. An installed trace block MUST remain active until BSTOP or a
// following block start.
// NDF-END: PTO-B-HINT-LIFECYCLE-001
readonly func BHINTEncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_b_hint_32_69d942ff1583) ||
           (operation == CommandOperation_b_hint_32_f7d01d734925) ||
           (operation == CommandOperation_b_hint_32_br_likely);
end;
readonly func BHINTHandler() => CommandSemanticHandler
begin
    return CommandHandler_SetBundleHint;
end;

pure func BHINTIsBundleHint()
    => boolean
begin
    return TRUE;
end;

pure func BHINTTraceFormMayTerminate()
    => boolean
begin
    return TRUE;
end;

func ExecuteBHINT(instruction: bits(64),
                  form: integer {0..PTO_COMMAND_FORM_COUNT-1},
                  length_bits: integer {16,32,48,64}) => CommandExecutionStatus
begin
    // DOC-BEGIN: decode
    let trace = CommandOperandPresent(form, CommandField_B_E);
    let target = !trace && CommandOperandPresent(form, CommandField_simm16);
    let trace_end = trace && CommandDecodedBool(instruction, form, CommandField_B_E);
    let valid = !trace && !target && CommandDecodedBool(instruction, form, CommandField_V);
    let likely = !trace && !target && CommandDecodedBool(instruction, form, CommandField_L_UL);
    let temperature = if trace || target then Zeros{2}
        else DecodeCommandOperandRaw(instruction, form, CommandField_temp)[1:0];
    let lines = if trace || target then Zeros{12}
        else DecodeCommandOperandRaw(instruction, form, CommandField_prefetch_size)[11:0];
    let target_valid = target && CommandDecodedBool(instruction, form, CommandField_V);
    let target_offset = if target_valid then
        DecodeCommandOperandRaw(instruction, form, CommandField_simm16)[15:0]
    else Zeros{16};
    let payload = instruction;
    // DOC-END: decode

    // DOC-BEGIN: operation
    if LinxTraceBoundaryHintApplies(trace, instruction, form) then
        return ExecuteLinxTraceBoundaryHint(instruction, form);
    end;

    let start = ReadTPC();
    let bytes = Zeros{PTO_XLEN} + (length_bits DIV 8);
    if trace then
        let next = start + bytes;
        if _BundleActive then
            if !CompleteBundleAt(start) then
                if _LastFault != Fault_None then return CommandExecution_Rejected; end;
                if CurrentAtomicTStoreDrainPending() then return CommandExecution_Blocked; end;
                return CommandExecution_Rejected;
            end;
            if ReadTPC() != start then return CommandExecution_Executed; end;
        end;
        ClearBundleHeaderState();
        BeginBundle(BundleKind_Standard, BundleTransfer_Fallthrough,
            next, next, next, TRUE);
        if _LastFault != Fault_None then return CommandExecution_Rejected; end;
    elsif !_BundleActive || _BundleBodyActive || _BundleHint.present then
        SetFault(Fault_BundleControl, start);
        return CommandExecution_Rejected;
    end;

    _LastBundleHintPayload = payload;
    _BundleHint.present = TRUE;
    _BundleHint.trace = trace;
    _BundleHint.trace_end = trace_end;
    _BundleHint.branch_valid = valid;
    _BundleHint.branch_likely = likely;
    _BundleHint.temperature = temperature;
    _BundleHint.prefetch_size = lines;
    _BundleHint.target_valid = target_valid;
    _BundleHint.target_offset = target_offset;
    BundleTransformHint();

    if _LastFault != Fault_None then return CommandExecution_Rejected; end;
    if !trace then WriteTPC(ReadTPC() + bytes); end;
    return CommandExecution_Executed;
    // DOC-END: operation
end;
