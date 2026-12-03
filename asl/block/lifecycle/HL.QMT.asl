// PTO-INSTRUCTION: {"assembly":["hl.qmt SrcL, ->RegDst","hl.qmt.e SrcL, ->RegDst","hl.qmt.s SrcL, ->RegDst","hl.qmt.r SrcL, ->RegDst","hl.qmt.es SrcL, ->RegDst","hl.qmt.er SrcL, ->RegDst","hl.qmt.i SrcL, SrcR, ->RegDst","hl.qmt.ie SrcL, SrcR, ->RegDst","hl.qmt.is SrcL, SrcR, ->RegDst","hl.qmt.ir SrcL, SrcR, ->RegDst","hl.qmt.ies SrcL, SrcR, ->RegDst","hl.qmt.ier SrcL, SrcR, ->RegDst"],"block":[],"catalog_indices":[66],"catalog_records":[{"asm":"hl.qmt[.{i,e,s,r,ie,is,ir,es,er,ies,ier}] SrcL[, SrcR when i], ->RegDst","constraints":[],"encoding":[{"index":0,"mask":"0xe000707fffff","match":"0x0000007d000e","width_bits":48}],"encoding_kind":"HL48","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":23,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcL","pieces":[{"instruction_lsb":31,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcR","pieces":[{"instruction_lsb":36,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"e","pieces":[{"instruction_lsb":41,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"i","pieces":[{"instruction_lsb":44,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"r","pieces":[{"instruction_lsb":42,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"s","pieces":[{"instruction_lsb":43,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1}],"form_id":"hl_qmt_48_eb9e41958045","length_bits":48,"mnemonic":"HL.QMT","semantic_family":"CMD","semantic_group":"General","semantic_handler":"ExecuteQueueMove","semantic_summary":"Queries, initializes, notifies, suspends, or restores one General Queue Management queue.","status":"accepted"}],"classification":["lifecycle"],"contract":{"block_composition":["none"],"canonical_assembly":["hl.qmt SrcL, ->RegDst","hl.qmt.e SrcL, ->RegDst","hl.qmt.s SrcL, ->RegDst","hl.qmt.r SrcL, ->RegDst","hl.qmt.es SrcL, ->RegDst","hl.qmt.er SrcL, ->RegDst","hl.qmt.i SrcL, SrcR, ->RegDst","hl.qmt.ie SrcL, SrcR, ->RegDst","hl.qmt.is SrcL, SrcR, ->RegDst","hl.qmt.ir SrcL, SrcR, ->RegDst","hl.qmt.ies SrcL, SrcR, ->RegDst","hl.qmt.ier SrcL, SrcR, ->RegDst"],"defaults":["The bare form clears i, e, s, and r and queries the remaining number of 64-bit entries.","When i=0, the encoded SrcR field is ignored and is not read; canonical assembly omits it.","When i=1, SrcR[9:0] supplies capacity 0..1023 and higher source bits are ignored."],"encoding_class":"standalone-encoded","examples":["hl.qmt a0, ->a1","hl.qmt.ie t#1, u#1, ->t#2","hl.qmt.s sp, ->u#1"],"exceptions":["s+r and selector failures raise Fault_IllegalInstruction before source reads, queue observation, events, destination writes, or TPC advance.","Missing, corrupt, suspend, and restore runtime conditions are reported only in the result status and do not trap."],"field_contracts":{},"field_zero_meanings":{"SrcL":"Encoded zero names R0; reads produce zero and writes are discarded.","SrcR":"Encoded zero names R0; reads produce zero and writes are discarded.","RegDst":"Encoded zero names R0; reads produce zero and writes are discarded.","i":"Zero selects query rather than initialization.","e":"Zero suppresses event notification.","s":"Zero suppresses suspension.","r":"Zero suppresses restoration."},"legality":["Reg5 values 0..23 select absolute R0..R23 and 24..31 select the block-relative T#1..T#4 or U#1..U#4 entries; unavailable relative sources and invalid relative destinations reject before queue state changes.","Every flag combination is assigned except s+r, including combinations that also set i or e; s+r raises Fault_IllegalInstruction before operand reads or effects.","The event suffix is e; b is not an alias."],"memory_effects":["No direct memory access. Non-relaxed queue operations carry only the GQM ordering edges defined by push and pop."],"operands":[{"field":"SrcL","role":"Reg5 source of the queue address"},{"field":"SrcR","role":"Reg5 capacity source, read only when i=1"},{"field":"RegDst","role":"Reg5 destination for the operation result"},{"field":"i","role":"initialize-or-replace selector"},{"field":"e","role":"post-primary-operation event selector"},{"field":"s","role":"post-event suspend selector"},{"field":"r","role":"post-event restore selector"}],"ordering":["For a valid queue, the primary query or initialization occurs first, then e notification, then s suspension or r restoration.","Initialization replacement, optional event/state action, and result publication form one instruction effect."],"standalone_opcode":true,"state_effects":["i=0 reports remaining 64-bit entries; i=1 atomically creates or replaces the queue and returns allocated bytes.","A successful initialization clears prior entries, corruption, and suspension. Zero capacity creates a valid empty writable queue.","Result bits [12:0] hold the primary value and [63:62] hold status; unused bits are zero. Status 0 is success, status 1 is missing/corrupt runtime state, and 2..3 are reserved."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-ARCH-GQM"],"id":"PTO-BLOCK-HL-QMT","mnemonic":"HL.QMT","summary":"Queries, initializes, notifies, suspends, or restores one General Queue Management queue.","surface":"block"}
// NDF-BEGIN: PTO-HL-QMT-GQM-001
// ndf: kind=contract level=L1 layer=block status=accepted
// HL.QMT MUST query or atomically initialize one GQM queue, then apply event
// and suspend-or-restore actions in order. The s+r flag combination MUST reject
// before reads or effects; SrcR MUST be read only when initialization is selected.
// NDF-END: PTO-HL-QMT-GQM-001
readonly func HLQMTEncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_hl_qmt_48_eb9e41958045);
end;
readonly func HLQMTHandler() => CommandSemanticHandler
begin
    return CommandHandler_ExecuteQueueMove;
end;

func ExecuteHLQMT(instruction: bits(64),
                  form: integer {0..PTO_COMMAND_FORM_COUNT-1})
begin
    // DOC-BEGIN: decode
    let d = CommandDecodedReg5(instruction, form, CommandField_RegDst);
    let n = CommandDecodedReg5(instruction, form, CommandField_SrcL);
    let m = CommandDecodedReg5(instruction, form, CommandField_SrcR);
    let flags = CommandDecodedQueueMoveFlags(instruction, form);
    let initialize = flags[3] == '1';
    let notify = flags[2] == '1';
    let suspend = flags[1] == '1';
    let restore = flags[0] == '1';
    if suspend && restore then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return;
    end;
    if !ScalarSourceSelectorLegal(n) ||
       (initialize && !ScalarSourceSelectorLegal(m)) then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return;
    end;
    // DOC-END: decode

    // DOC-BEGIN: operation
    let capacity_source = if initialize then ReadReg5(m) else Zeros{PTO_XLEN};
    let address = ReadReg5(n);
    var result = GQMResult(0, '01');
    var succeeded = FALSE;
    if initialize then
        let capacity = UInt(capacity_source[9:0]) as GQMQueueCapacity;
        - = InitializeGQMQueue(address, capacity);
        result = GQMResult((capacity * 8) as integer {0..8191}, '00');
        succeeded = TRUE;
    else
        let found = FindGQMQueue(address);
        if found != PTO_MODEL_GQM_QUEUE_SLOTS then
            let slot = found as GQMQueueSlot;
            if !_GQMQueueCorrupt[[slot]] then
                result = GQMResult(GQMQueueRemaining(address), '00');
                succeeded = TRUE;
            end;
        end;
    end;
    if succeeded then
        if notify then BroadcastGQMEvent(address); end;
        if suspend || restore then SetGQMQueueSuspended(address, suspend); end;
    end;

    _LastQueueLeft = address;
    _LastQueueRight = capacity_source;
    _LastQueueFlags = flags;
    WriteReg5(d, result);
    // DOC-END: operation
end;

pure func HLQMTChangesQueueManagerState()
    => boolean
begin
    return TRUE;
end;

pure func HLQMTSnapshotsSourcesBeforeWrite()
    => boolean
begin
    return TRUE;
end;
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
