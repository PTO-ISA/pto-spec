// PTO-INSTRUCTION: {"assembly":["isb"],"block":[],"catalog_indices":[95],"catalog_records":[{"asm":"isb","constraints":[],"encoding":[{"index":0,"mask":"0xffffffff","match":"0x1000202b","width_bits":32}],"encoding_kind":"L32","fields":[],"form_id":"fence_i_32_a321a2a186b1","length_bits":32,"mnemonic":"ISB","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"FenceInstruction","semantic_summary":"ISB establishes instruction visibility, invalidates the reservation, and advances the instruction-cache epoch.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["ISB executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["isb"],"defaults":["The instruction has no operand or mask field."],"encoding_class":"standalone-encoded","examples":["isb"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics."],"memory_effects":["none"],"operands":[],"ordering":["Check block placement and encoded legality before architectural effects.","Invalidate the local reservation and advance the instruction-cache epoch exactly once; ISB emits no data-memory event."],"standalone_opcode":true,"state_effects":["Invalidate the local reservation, advance the instruction-cache epoch exactly once, and advance TPC."],"assembly_aliases":["fence.i"]},"depends_on":["PTO-SCALAR-MODEL-SYS-SEMANTICS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-REGISTERS"],"id":"PTO-SCALAR-ISB","mnemonic":"ISB","summary":"ISB establishes instruction visibility, invalidates the reservation, and advances the instruction-cache epoch.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-ISB-DECISION-BINDING-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// ISB MUST implement the mnemonic-local canonical assembly, encoded
// legality, defaults, state and memory effects, ordering, and fault boundaries
// declared in this owner. The operation region below is the executable binding
// for every accepted decision that names this mnemonic.
// NDF-END: PTO-ISB-DECISION-BINDING-001
readonly func ISBOperation()
    => ScalarOperation
begin
    return ScalarOperation_ISB;
end;
readonly func ISBHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_FenceInstruction;
end;

pure func ISBRequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func ISBFenceInvalidatesReservation()
    => boolean
begin
    return TRUE;
end;

pure func ISBAdvancesInstructionEpoch()
    => boolean
begin
    return TRUE;
end;

func ExecuteISB(instruction: bits(48),
                   form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin

    // DOC-BEGIN: decode
    // The fixed encoding has no operand.
    // DOC-END: decode

    // DOC-BEGIN: operation
    _ReservationValid = FALSE;
    _InstructionCacheEpoch = _InstructionCacheEpoch + 1;
    // DOC-END: operation
end;
