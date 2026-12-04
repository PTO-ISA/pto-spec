// PTO-INSTRUCTION: {"assembly":["c.ssrget SSR-ID, ->t"],"block":[],"catalog_indices":[44],"catalog_records":[{"asm":"c.ssrget SSR-ID, ->t","constraints":[{"field":"SSRID","operator":"one-of","values":[0,1,16]}],"encoding":[{"index":0,"mask":"0xf83f","match":"0x802c","width_bits":16}],"encoding_kind":"C16","fields":[{"name":"SSRID","pieces":[{"instruction_lsb":6,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"c_ssrget_16_9d83a6f2749a","length_bits":16,"mnemonic":"C.SSRGET","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ExecuteCompressedSystemRegisterGet","semantic_summary":"C.SSRGET reads the complete encoded system-register address.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["C.SSRGET executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["c.ssrget SSR-ID, ->t"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["c.ssrget SSR-ID, ->t"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"SSRID":"Encoded zero selects value zero of the short system-register identifier."},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics.","The complete encoded address is checked against its RO, WO, RW, unknown-address, and current-ACR access rules before effects.","Only direct IDs 0, 1, and 16 are assigned; every other five-bit ID is reserved."],"memory_effects":["none"],"operands":[{"field":"SSRID","role":"short system-register identifier"}],"ordering":["Check block placement and encoded legality before source reads or architectural effects.","Snapshot every scalar source before the selected system effect, then advance TPC only after success."],"standalone_opcode":true,"state_effects":["Read THREAD_PTR, GLOBAL_PTR, or TIME for direct IDs 0, 1, or 16 and push the complete XLEN value to T.","A rejected access preserves T queue order and contents except for ordinary trap entry."]},"depends_on":["PTO-SCALAR-MODEL-SYS-REGISTERS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-SEMANTICS"],"id":"PTO-SCALAR-C-SSRGET","mnemonic":"C.SSRGET","summary":"C.SSRGET reads the complete encoded system-register address.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-C-SSRGET-DIRECT-IDS-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// C.SSRGET MUST assign only direct system-register IDs 0, 1, and 16.
// Every other five-bit ID MUST reject before the implicit T destination effect.
// NDF-END: PTO-C-SSRGET-DIRECT-IDS-001
readonly func CSSRGETOperation()
    => ScalarOperation
begin
    return ScalarOperation_C_SSRGET;
end;
readonly func CSSRGETHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ExecuteCompressedSystemRegisterGet;
end;

pure func CSSRGETRequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func CSSRGETSystemTransferKind()
    => bits(2)
begin
    return '00';
end;

pure func CSSRGETSystemAddressWidth()
    => integer {5,12,24}
begin
    return 5;
end;

pure func CSSRGETPushesTemporaryT()
    => boolean
begin
    return TRUE;
end;

pure func CSSRGETDirectSystemIDLegal(
    identifier: bits(5)) => boolean
begin
    return identifier == '00000' ||
           identifier == '00001' ||
           identifier == '10000';
end;

func ExecuteCSSRGET(instruction: bits(48),
                    form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let SSRID: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SSRID)[4:0];

    // DOC-BEGIN: decode
    let address = ZeroExtend{24}(SSRID);
    let d = 31;
    // Shared decode accepts direct IDs 0 (THREAD_PTR), 1 (GLOBAL_PTR), and 16 (TIME).
    // DOC-END: decode

    // DOC-BEGIN: operation
    let value = ReadSystemRegisterAddress(address);
    if _LastFault == Fault_None && !_ScalarExecutionBlocked then
        Reg5(d) = value;
    end;
    // DOC-END: operation
end;
