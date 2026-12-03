// PTO-INSTRUCTION: {"assembly":["dc.iva SrcL"],"block":[],"catalog_indices":[79],"catalog_records":[{"asm":"dc.iva SrcL","constraints":[],"encoding":[{"index":0,"mask":"0xfff07fff","match":"0x0000602b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"dc_iva_32_0131d0cf364f","length_bits":32,"mnemonic":"DC.IVA","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ExecuteMaintenance","semantic_summary":"DC.IVA completes the data-cache virtual-address scope token maintenance operation synchronously.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["DC.IVA executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["dc.iva SrcL"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["dc.iva SrcL"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"SrcL":"Encoded zero names the architectural zero GPR."},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics.","Cache maintenance is a local synchronous hint completion at every ACR."],"memory_effects":["No ordinary scalar memory access is performed; success records the operation and operand and advances the selected maintenance epoch."],"operands":[{"field":"SrcL","role":"Reg5 source: R0..R23, T#1..T#4, or U#1..U#4"}],"ordering":["Check block placement and encoded legality before source reads or architectural effects.","Snapshot every scalar source before the selected system effect, then advance TPC only after success."],"standalone_opcode":true,"state_effects":["Success records Maintenance_DC_IVA and its exact operand token.","Success advances exactly one data-cache, instruction-cache, bundle-cache, or TLB epoch and then advances TPC."]},"depends_on":["PTO-SCALAR-MODEL-SYS-SEMANTICS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-REGISTERS"],"id":"PTO-SCALAR-DC-IVA","mnemonic":"DC.IVA","summary":"DC.IVA completes the data-cache virtual-address scope token maintenance operation synchronously.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
readonly func DCIVAOperation()
    => ScalarOperation
begin
    return ScalarOperation_DC_IVA;
end;
readonly func DCIVAHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ExecuteMaintenance;
end;

pure func DCIVARequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func DCIVAMaintenanceOperation()
    => MaintenanceOperation
begin
    return Maintenance_DC_IVA;
end;

pure func DCIVAMaintenanceUsesOperand()
    => boolean
begin
    return TRUE;
end;

pure func DCIVAMaintenanceRequiresRootRing()
    => boolean
begin
    return FALSE;
end;

func ExecuteDCIVA(instruction: bits(48),
                  form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];

    // DOC-BEGIN: decode
    let n = UInt(SrcL);
    // DOC-END: decode

    // DOC-BEGIN: operation
    let operand = Reg5(n);

    _DataCacheEpoch = _DataCacheEpoch + 1;
    RecordMaintenance(Maintenance_DC_IVA, operand);
    // DOC-END: operation
end;
