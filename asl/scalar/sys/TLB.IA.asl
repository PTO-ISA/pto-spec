// PTO-INSTRUCTION: {"assembly":["tlb.ia SrcL"],"block":[],"catalog_indices":[452],"catalog_records":[{"asm":"tlb.ia SrcL","constraints":[],"encoding":[{"index":0,"mask":"0xfff07fff","match":"0x0000702b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"tlb_ia_32_e794d6bf347e","length_bits":32,"mnemonic":"TLB.IA","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ExecuteMaintenance","semantic_summary":"TLB.IA completes the 16-bit ASID token in bits 15:0 maintenance operation synchronously.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["TLB.IA executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["tlb.ia SrcL"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["tlb.ia SrcL"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"SrcL":"Encoded zero names the architectural zero GPR."},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics.","TLB maintenance is assigned only at ACR0 and rejects at every other ring before operand validation.","Operand bits 63:16 must be zero; bits 15:0 are the ASID token."],"memory_effects":["No ordinary scalar memory access is performed; success records the operation and operand and advances the selected maintenance epoch."],"operands":[{"field":"SrcL","role":"Reg5 source: R0..R23, T#1..T#4, or U#1..U#4"}],"ordering":["Check block placement and encoded legality before source reads or architectural effects.","Snapshot every scalar source before the selected system effect, then advance TPC only after success."],"standalone_opcode":true,"state_effects":["Success records Maintenance_TLB_IA and its exact operand token.","Success advances exactly one data-cache, instruction-cache, bundle-cache, or TLB epoch and then advances TPC."]},"depends_on":["PTO-SCALAR-MODEL-SYS-SEMANTICS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-REGISTERS"],"id":"PTO-SCALAR-TLB-IA","mnemonic":"TLB.IA","summary":"TLB.IA completes the 16-bit ASID token in bits 15:0 maintenance operation synchronously.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TLB-IA-ADR-CONTRACT-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// Decisions: ADR-0031.
// TLB.IA MUST enforce its mnemonic-owned system or maintenance access
// domain before effects and MUST preserve destination, queue, and system state
// on rejection except for the ordinary instruction-attempt trap envelope.
// NDF-END: PTO-TLB-IA-ADR-CONTRACT-001
readonly func TLBIAOperation()
    => ScalarOperation
begin
    return ScalarOperation_TLB_IA;
end;
readonly func TLBIAHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ExecuteMaintenance;
end;

pure func TLBIARequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func TLBIAMaintenanceOperation()
    => MaintenanceOperation
begin
    return Maintenance_TLB_IA;
end;

pure func TLBIAMaintenanceUsesOperand()
    => boolean
begin
    return TRUE;
end;

pure func TLBIAMaintenanceRequiresRootRing()
    => boolean
begin
    return TRUE;
end;

func ExecuteTLBIA(instruction: bits(48),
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
    if operand[63:16] != Zeros{48} then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return;
    end;

    _TLBEpoch = _TLBEpoch + 1;
    RecordMaintenance(Maintenance_TLB_IA, operand);
    // DOC-END: operation
end;
