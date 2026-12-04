// PTO-INSTRUCTION: {"assembly":["ic.iva SrcL"],"block":[],"catalog_indices":[302],"catalog_records":[{"asm":"ic.iva SrcL","constraints":[],"encoding":[{"index":0,"mask":"0xfff07fff","match":"0x0000502b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"ic_iva_32_11b9a61dd8b5","length_bits":32,"mnemonic":"IC.IVA","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ExecuteMaintenance","semantic_summary":"IC.IVA completes the instruction-cache virtual-address scope token maintenance operation synchronously.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["IC.IVA executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["ic.iva SrcL"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["ic.iva SrcL"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"SrcL":"Encoded zero names the architectural zero GPR."},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics.","Cache maintenance is a local synchronous hint completion at every ACR."],"memory_effects":["No ordinary scalar memory access is performed; success records the operation and operand and advances the selected maintenance epoch."],"operands":[{"field":"SrcL","role":"Reg5 source: R0..R23, T#1..T#4, or U#1..U#4"}],"ordering":["Check block placement and encoded legality before source reads or architectural effects.","Snapshot every scalar source before the selected system effect, then advance TPC only after success."],"standalone_opcode":true,"state_effects":["Success records Maintenance_IC_IVA and its exact operand token.","Success advances exactly one data-cache, instruction-cache, bundle-cache, or TLB epoch and then advances TPC."]},"depends_on":["PTO-SCALAR-MODEL-SYS-SEMANTICS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-REGISTERS"],"id":"PTO-SCALAR-IC-IVA","mnemonic":"IC.IVA","summary":"IC.IVA completes the instruction-cache virtual-address scope token maintenance operation synchronously.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
readonly func ICIVAOperation()
    => ScalarOperation
begin
    return ScalarOperation_IC_IVA;
end;
readonly func ICIVAHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ExecuteMaintenance;
end;

pure func ICIVARequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func ICIVAMaintenanceOperation()
    => MaintenanceOperation
begin
    return Maintenance_IC_IVA;
end;

pure func ICIVAMaintenanceUsesOperand()
    => boolean
begin
    return TRUE;
end;

pure func ICIVAMaintenanceRequiresRootRing()
    => boolean
begin
    return FALSE;
end;

func ExecuteICIVA(instruction: bits(48),
                  form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];

    // DOC-BEGIN: decode
    let n = UInt(SrcL);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let operand = Reg5(n);

    _InstructionCacheEpoch = _InstructionCacheEpoch + 1;
    RecordMaintenance(Maintenance_IC_IVA, operand);
    // DOC-END: operation
end;
