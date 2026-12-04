// PTO-INSTRUCTION: {"assembly":["dc.isw SrcL"],"block":[],"catalog_indices":[78],"catalog_records":[{"asm":"dc.isw SrcL","constraints":[],"encoding":[{"index":0,"mask":"0xfff07fff","match":"0x0040602b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"dc_isw_32_7940273560b2","length_bits":32,"mnemonic":"DC.ISW","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ExecuteMaintenance","semantic_summary":"DC.ISW completes the data-cache set/way scope token maintenance operation synchronously.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["DC.ISW executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["dc.isw SrcL"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["dc.isw SrcL"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"SrcL":"Encoded zero names the architectural zero GPR."},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics.","Cache maintenance is a local synchronous hint completion at every ACR."],"memory_effects":["No ordinary scalar memory access is performed; success records the operation and operand and advances the selected maintenance epoch."],"operands":[{"field":"SrcL","role":"Reg5 source: R0..R23, T#1..T#4, or U#1..U#4"}],"ordering":["Check block placement and encoded legality before source reads or architectural effects.","Snapshot every scalar source before the selected system effect, then advance TPC only after success."],"standalone_opcode":true,"state_effects":["Success records Maintenance_DC_ISW and its exact operand token.","Success advances exactly one data-cache, instruction-cache, bundle-cache, or TLB epoch and then advances TPC."]},"depends_on":["PTO-SCALAR-MODEL-SYS-SEMANTICS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-REGISTERS"],"id":"PTO-SCALAR-DC-ISW","mnemonic":"DC.ISW","summary":"DC.ISW completes the data-cache set/way scope token maintenance operation synchronously.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
readonly func DCISWOperation()
    => ScalarOperation
begin
    return ScalarOperation_DC_ISW;
end;
readonly func DCISWHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ExecuteMaintenance;
end;

pure func DCISWRequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func DCISWMaintenanceOperation()
    => MaintenanceOperation
begin
    return Maintenance_DC_ISW;
end;

pure func DCISWMaintenanceUsesOperand()
    => boolean
begin
    return TRUE;
end;

pure func DCISWMaintenanceRequiresRootRing()
    => boolean
begin
    return FALSE;
end;

func ExecuteDCISW(instruction: bits(48),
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
    RecordMaintenance(Maintenance_DC_ISW, operand);
    // DOC-END: operation
end;
