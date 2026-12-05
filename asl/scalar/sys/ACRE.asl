// PTO-INSTRUCTION: {"assembly":["acre rra_type"],"block":[],"catalog_indices":[1],"catalog_records":[{"asm":"acre rra_type","constraints":[{"field":"RRA_Type","operator":"one-of","values":[0,1]}],"encoding":[{"index":0,"mask":"0xff0fffff","match":"0x0100302b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RRA_Type","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4}],"form_id":"acre_32_54b80944d32d","length_bits":32,"mnemonic":"ACRE","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ArchitectureEnterRequest","semantic_summary":"ACRE atomically commits the active SYS block and recovers one validated architecture context.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["ACRE executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["acre rra_type"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["acre rra_type"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"RRA_Type":"Encoded zero selects value zero of the return-address record type."},"legality":["Request values 0 and 1 are exact aliases; values 2 through 15 are reserved.","ACRE is the implicit stop and terminating scalar instruction of the active SYS block."],"memory_effects":["none"],"operands":[{"field":"RRA_Type","role":"return-address record type"}],"ordering":["Validate the complete recovery context without mutation before committing the current SYS block.","Commit the block successfully, then consume and restore the saved context atomically."],"standalone_opcode":true,"state_effects":["On success, retire the SYS block, restore the complete validated context, consume its validity, record the request type, and increment the request epoch.","Failed validation or commit preserves the saved context and performs no partial recovery."]},"depends_on":["PTO-SCALAR-MODEL-SYS-SEMANTICS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-REGISTERS"],"id":"PTO-SCALAR-ACRE","mnemonic":"ACRE","summary":"ACRE atomically commits the active SYS block and recovers one validated architecture context.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-ACRE-IMPLICIT-STOP-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// ACRE MUST be the terminating scalar operation of an active SYS block and
// MUST act as that block's implicit stop. Request values zero and one are
// aliases; values two through fifteen MUST reject before recovery effects.
// ACRE MUST validate recovery without mutation, commit the SYS block, and only
// then consume and restore the complete saved context atomically.
// NDF-END: PTO-ACRE-IMPLICIT-STOP-001
readonly func ACREOperation()
    => ScalarOperation
begin
    return ScalarOperation_ACRE;
end;
readonly func ACREHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ArchitectureEnterRequest;
end;

pure func ACRERequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func ACRERequestTypeLegal(
    request_type: bits(4)) => boolean
begin
    return request_type == '0000' || request_type == '0001';
end;

pure func ACREIsImplicitBlockStop()
    => boolean
begin
    return TRUE;
end;

func ExecuteACRE(instruction: bits(48),
                 form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RRA_Type: bits(4) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RRA_Type)[3:0];

    // DOC-BEGIN: decode
    let request = RRA_Type;
    // Shared decode admits 0000 and 0001, which select the same recovery operation.
    // DOC-END: decode

    // DOC-BEGIN: operation
    // Request types 0 and 1 are architectural aliases in PTO v0. Both restore
    // the same complete visible snapshot; a future profile must use a distinct
    // identity before assigning different recovery behavior.
    if request != '0000' && request != '0001' then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return;
    end;
    let target = CurrentACR();
    let recovery_context = _TrapContexts[[target]];
    let recovery_registers = ReadTrapContextRegisterImage(target);
    if !TrapContextRecoverable(target) then
        SetFault(Fault_ExecutionStateCheck, ReadPC());
    elsif CompleteBundleAt(_BundleSequentialPC) then
        let recovered = RecoverTrapContext(target);
        assert recovered;
        _ArchitectureRequestEpoch = _ArchitectureRequestEpoch + 1;
        _ControlRequestOperand[3:0] = request;
        return;
    end;
    // Fault entry may use the same ring as the recovery image. Preserve that
    // image while leaving the new fault code, argument and vector entry live.
    if recovery_context.valid && _LastFault != Fault_None &&
       CurrentACR() == target then
        _TrapContexts[[target]] = recovery_context;
        WriteTrapContextRegisterImage(target, recovery_registers);
    end;
    // DOC-END: operation
end;
