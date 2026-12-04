// PTO-INSTRUCTION: {"assembly":["dsb pred_imm, succ_imm"],"block":[],"catalog_indices":[94],"catalog_records":[{"asm":"dsb pred_imm, succ_imm","constraints":[],"encoding":[{"index":0,"mask":"0xf00fffff","match":"0x0000202b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"PRED_IMM","pieces":[{"instruction_lsb":24,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4},{"name":"SUCC_IMM","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4}],"form_id":"fence_d_32_f4783f17d84d","length_bits":32,"mnemonic":"DSB","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"FenceData","semantic_summary":"DSB records predecessor/successor ordering masks and invalidates the local reservation.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["DSB executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["dsb pred_imm, succ_imm"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["dsb pred_imm, succ_imm"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"PRED_IMM":"Encoded zero selects value zero of the fence predecessor access-class mask.","SUCC_IMM":"Encoded zero selects value zero of the fence successor access-class mask."},"legality":["All sixteen values of each four-bit predecessor and successor mask are assigned."],"memory_effects":["none"],"operands":[{"field":"PRED_IMM","role":"fence predecessor access-class mask"},{"field":"SUCC_IMM","role":"fence successor access-class mask"}],"ordering":["Record the exact predecessor and successor masks as one data-fence event.","If either mask carries the instruction-visibility bit, advance the instruction-cache epoch."],"standalone_opcode":true,"state_effects":["Invalidate the local reservation, record both masks, emit the fence event, and advance TPC."],"assembly_aliases":["fence.d pred_imm, succ_imm"]},"depends_on":["PTO-SCALAR-MODEL-SYS-SEMANTICS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-REGISTERS"],"id":"PTO-SCALAR-DSB","mnemonic":"DSB","summary":"DSB records predecessor/successor ordering masks and invalidates the local reservation.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-DSB-DECISION-BINDING-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// DSB MUST implement the mnemonic-local canonical assembly, encoded
// legality, defaults, state and memory effects, ordering, and fault boundaries
// declared in this owner. The operation region below is the executable binding
// for every accepted decision that names this mnemonic.
// NDF-END: PTO-DSB-DECISION-BINDING-001
readonly func DSBOperation()
    => ScalarOperation
begin
    return ScalarOperation_DSB;
end;
readonly func DSBHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_FenceData;
end;

pure func DSBRequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func DSBFenceMaskWidth()
    => integer {4}
begin
    return 4;
end;

pure func DSBFenceInvalidatesReservation()
    => boolean
begin
    return TRUE;
end;

func ExecuteDSB(instruction: bits(48),
                   form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let PRED_IMM: bits(4) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_PRED_IMM)[3:0];
    let SUCC_IMM: bits(4) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SUCC_IMM)[3:0];

    // DOC-BEGIN: decode
    let predecessor = PRED_IMM;
    let successor = SUCC_IMM;
    // DOC-END: decode

    // DOC-BEGIN: operation
    _ReservationValid = FALSE;
    _LastFencePredecessor = predecessor;
    _LastFenceSuccessor = successor;
    if predecessor[3] == '1' || successor[3] == '1' then
        _InstructionCacheEpoch = _InstructionCacheEpoch + 1;
    end;
    RecordDataFenceEvent(predecessor, successor);
    // DOC-END: operation
end;
