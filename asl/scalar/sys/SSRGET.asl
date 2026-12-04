// PTO-INSTRUCTION: {"assembly":["ssrget SSR_ID, ->{t, u, Rd}"],"block":[],"catalog_indices":[428],"catalog_records":[{"asm":"ssrget SSR_ID, ->{t, u, Rd}","constraints":[],"encoding":[{"index":0,"mask":"0x000ff07f","match":"0x0000003b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SSR_ID","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":12}],"signedness":"encoding-defined","width":12}],"form_id":"ssrget_32_959957ab6b75","length_bits":32,"mnemonic":"SSRGET","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ExecuteSystemRegisterGet","semantic_summary":"SSRGET reads the complete encoded system-register address.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["SSRGET executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["ssrget SSR_ID, ->{t, u, Rd}"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["ssrget SSR_ID, ->{t, u, Rd}"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero names the architectural zero GPR.","SSR_ID":"Encoded zero selects value zero of the system-register identifier."},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics.","The complete encoded address is checked against its RO, WO, RW, unknown-address, and current-ACR access rules before effects.","MSGB addresses additionally obey the context, privilege, snapshot and side-effect rules of PTO-ARCH-MSGB-SSR-001."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"Reg5 destination: discard, R1..R23, push U, or push T"},{"field":"SSR_ID","role":"system-register identifier"}],"ordering":["Check block placement and encoded legality before source reads or architectural effects.","Snapshot every scalar source before the selected system effect, then advance TPC only after success.","A blocked MSGB access performs no destination or TPC update; its state owner supplies the exact retry boundary."],"standalone_opcode":true,"state_effects":["Read the complete XLEN system-register value and publish it through the common Reg5 destination mapping.","A rejected read preserves the destination and queue state except for ordinary trap entry."]},"depends_on":["PTO-SCALAR-MODEL-SYS-REGISTERS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-SEMANTICS"],"id":"PTO-SCALAR-SSRGET","mnemonic":"SSRGET","summary":"SSRGET reads the complete encoded system-register address.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-SSRGET-ADR-CONTRACT-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// Decisions: ADR-0031.
// SSRGET MUST enforce its mnemonic-owned system or maintenance access
// domain before effects and MUST preserve destination, queue, and system state
// on rejection except for the ordinary instruction-attempt trap envelope.
// NDF-END: PTO-SSRGET-ADR-CONTRACT-001
readonly func SSRGETOperation()
    => ScalarOperation
begin
    return ScalarOperation_SSRGET;
end;
readonly func SSRGETHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ExecuteSystemRegisterGet;
end;

pure func SSRGETRequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func SSRGETSystemTransferKind()
    => bits(2)
begin
    return '00';
end;

pure func SSRGETSystemAddressWidth()
    => integer {5,12,24}
begin
    return 12;
end;

pure func SSRGETPushesTemporaryT()
    => boolean
begin
    return FALSE;
end;

func ExecuteSSRGET(instruction: bits(48),
                   form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let SSR_ID: bits(12) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SSR_ID)[11:0];

    // DOC-BEGIN: decode
    let address = ZeroExtend{24}(SSR_ID);
    let d = UInt(RegDst);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let value = ReadSystemRegisterAddress(address);
    if _LastFault == Fault_None && !_ScalarExecutionBlocked then
        Reg5(d) = value;
    end;
    // DOC-END: operation
end;
