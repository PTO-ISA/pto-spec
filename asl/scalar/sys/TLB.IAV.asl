// PTO-INSTRUCTION: {"assembly":["tlb.iav SrcL"],"block":[],"catalog_indices":[459],"catalog_records":[{"asm":"tlb.iav SrcL","constraints":[],"encoding":[{"index":0,"mask":"0xfff07fff","match":"0x0020702b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"tlb_iav_32_95f4937d2917","length_bits":32,"mnemonic":"TLB.IAV","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ExecuteMaintenance","semantic_summary":"TLB.IAV completes the canonical 48-bit virtual address with ASID scope maintenance operation synchronously.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["TLB.IAV executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["tlb.iav SrcL"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["tlb.iav SrcL"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"SrcL":"Encoded zero names the architectural zero GPR."},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics.","TLB maintenance is assigned only at ACR0 and rejects at every other ring before operand validation.","The operand must be a canonical 48-bit virtual address."],"memory_effects":["No ordinary scalar memory access is performed; success records the operation and operand and advances the selected maintenance epoch."],"operands":[{"field":"SrcL","role":"Reg5 source: R0..R23, T#1..T#4, or U#1..U#4"}],"ordering":["Check block placement and encoded legality before source reads or architectural effects.","Snapshot every scalar source before the selected system effect, then advance TPC only after success."],"standalone_opcode":true,"state_effects":["Success records Maintenance_TLB_IAV and its exact operand token.","Success advances exactly one data-cache, instruction-cache, bundle-cache, or TLB epoch and then advances TPC."]},"depends_on":["PTO-SCALAR-MODEL-SYS-SEMANTICS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-REGISTERS"],"id":"PTO-SCALAR-TLB-IAV","mnemonic":"TLB.IAV","summary":"TLB.IAV completes the canonical 48-bit virtual address with ASID scope maintenance operation synchronously.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TLB-IAV-ADR-CONTRACT-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// Decisions: ADR-0031.
// TLB.IAV MUST enforce its mnemonic-owned system or maintenance access
// domain before effects and MUST preserve destination, queue, and system state
// on rejection except for the ordinary instruction-attempt trap envelope.
// NDF-END: PTO-TLB-IAV-ADR-CONTRACT-001
readonly func TLBIAVOperation()
    => ScalarOperation
begin
    return ScalarOperation_TLB_IAV;
end;
readonly func TLBIAVHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ExecuteMaintenance;
end;

pure func TLBIAVRequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func TLBIAVMaintenanceOperation()
    => MaintenanceOperation
begin
    return Maintenance_TLB_IAV;
end;

pure func TLBIAVMaintenanceUsesOperand()
    => boolean
begin
    return TRUE;
end;

pure func TLBIAVMaintenanceRequiresRootRing()
    => boolean
begin
    return TRUE;
end;

func ExecuteTLBIAV(instruction: bits(48),
                   form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];

    // DOC-BEGIN: decode
    let n = UInt(SrcL);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let operand = Reg5(n);
    if CurrentACR() != 0 then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return;
    end;
    if operand != SignExtend{PTO_XLEN}(operand[47:0]) then
        SetFault(Fault_DataPage, operand);
        return;
    end;

    _TLBEpoch = _TLBEpoch + 1;
    RecordMaintenance(Maintenance_TLB_IAV, operand);
    // DOC-END: operation
end;
