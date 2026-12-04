// PTO-INSTRUCTION: {"assembly":["dc.cisw SrcL"],"block":[],"catalog_indices":[73],"catalog_records":[{"asm":"dc.cisw SrcL","constraints":[],"encoding":[{"index":0,"mask":"0xfff07fff","match":"0x0060602b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"dc_cisw_32_166b7135e3c1","length_bits":32,"mnemonic":"DC.CISW","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ExecuteMaintenance","semantic_summary":"DC.CISW completes the data-cache clean-and-invalidate set/way token maintenance operation synchronously.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["DC.CISW executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["dc.cisw SrcL"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["dc.cisw SrcL"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"SrcL":"Encoded zero names the architectural zero GPR."},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics.","Cache maintenance is a local synchronous hint completion at every ACR."],"memory_effects":["No ordinary scalar memory access is performed; success records the operation and operand and advances the selected maintenance epoch."],"operands":[{"field":"SrcL","role":"Reg5 source: R0..R23, T#1..T#4, or U#1..U#4"}],"ordering":["Check block placement and encoded legality before source reads or architectural effects.","Snapshot every scalar source before the selected system effect, then advance TPC only after success."],"standalone_opcode":true,"state_effects":["Success records Maintenance_DC_CISW and its exact operand token.","Success advances exactly one data-cache, instruction-cache, bundle-cache, or TLB epoch and then advances TPC."]},"depends_on":["PTO-SCALAR-MODEL-SYS-SEMANTICS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-REGISTERS"],"id":"PTO-SCALAR-DC-CISW","mnemonic":"DC.CISW","summary":"DC.CISW completes the data-cache clean-and-invalidate set/way token maintenance operation synchronously.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
readonly func DCCISWOperation()
    => ScalarOperation
begin
    return ScalarOperation_DC_CISW;
end;
readonly func DCCISWHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ExecuteMaintenance;
end;

pure func DCCISWRequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func DCCISWMaintenanceOperation()
    => MaintenanceOperation
begin
    return Maintenance_DC_CISW;
end;

pure func DCCISWMaintenanceUsesOperand()
    => boolean
begin
    return TRUE;
end;

pure func DCCISWMaintenanceRequiresRootRing()
    => boolean
begin
    return FALSE;
end;

func ExecuteDCCISW(instruction: bits(48),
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
    RecordMaintenance(Maintenance_DC_CISW, operand);
    // DOC-END: operation
end;
