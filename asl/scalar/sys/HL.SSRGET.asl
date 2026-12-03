// PTO-INSTRUCTION: {"assembly":["hl.ssrget SSR_ID, ->{t, u, Rd}"],"block":[],"catalog_indices":[283],"catalog_records":[{"asm":"hl.ssrget SSR_ID, ->{t, u, Rd}","constraints":[],"encoding":[{"index":0,"mask":"0x000ff07f000f","match":"0x0000003b000e","width_bits":48}],"encoding_kind":"HL48","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":23,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SSR_ID","pieces":[{"instruction_lsb":36,"value_lsb":0,"width":12},{"instruction_lsb":4,"value_lsb":12,"width":12}],"signedness":"encoding-defined","width":24}],"form_id":"hl_ssrget_48_fde37e58a3c4","length_bits":48,"mnemonic":"HL.SSRGET","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ExecuteSystemRegisterGet","semantic_summary":"HL.SSRGET reads the complete encoded system-register address.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["HL.SSRGET executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["hl.ssrget SSR_ID, ->{t, u, Rd}"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["hl.ssrget SSR_ID, ->{t, u, Rd}"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero names the architectural zero GPR.","SSR_ID":"Encoded zero selects value zero of the system-register identifier."},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics.","The complete encoded address is checked against its RO, WO, RW, unknown-address, and current-ACR access rules before effects.","MSGB addresses additionally obey the context, privilege, snapshot and side-effect rules of PTO-ARCH-MSGB-SSR-001."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"Reg5 destination: discard, R1..R23, push U, or push T"},{"field":"SSR_ID","role":"system-register identifier"}],"ordering":["Check block placement and encoded legality before source reads or architectural effects.","Snapshot every scalar source before the selected system effect, then advance TPC only after success.","A blocked MSGB access performs no destination or TPC update; its state owner supplies the exact retry boundary."],"standalone_opcode":true,"state_effects":["Read the complete XLEN system-register value and publish it through the common Reg5 destination mapping.","A rejected read preserves the destination and queue state except for ordinary trap entry."]},"depends_on":["PTO-SCALAR-MODEL-SYS-REGISTERS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-SEMANTICS"],"id":"PTO-SCALAR-HL-SSRGET","mnemonic":"HL.SSRGET","summary":"HL.SSRGET reads the complete encoded system-register address.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-HL-SSRGET-DECISION-BINDING-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// HL.SSRGET MUST implement the mnemonic-local canonical assembly, encoded
// legality, defaults, state and memory effects, ordering, and fault boundaries
// declared in this owner. The operation region below is the executable binding
// for every accepted decision that names this mnemonic.
// NDF-END: PTO-HL-SSRGET-DECISION-BINDING-001
readonly func HLSSRGETOperation()
    => ScalarOperation
begin
    return ScalarOperation_HL_SSRGET;
end;
readonly func HLSSRGETHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ExecuteSystemRegisterGet;
end;

pure func HLSSRGETRequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func HLSSRGETSystemTransferKind()
    => bits(2)
begin
    return '00';
end;

pure func HLSSRGETSystemAddressWidth()
    => integer {5,12,24}
begin
    return 24;
end;

pure func HLSSRGETPushesTemporaryT()
    => boolean
begin
    return FALSE;
end;

func ExecuteHLSSRGET(instruction: bits(48),
                     form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let SSR_ID: bits(24) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SSR_ID)[23:0];

    // DOC-BEGIN: decode
    let address = SSR_ID;
    let d = UInt(RegDst);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let value = ReadSystemRegisterAddress(address);
    if _LastFault == Fault_None && !_ScalarExecutionBlocked then
        Reg5(d) = value;
    end;
    // DOC-END: operation
end;
