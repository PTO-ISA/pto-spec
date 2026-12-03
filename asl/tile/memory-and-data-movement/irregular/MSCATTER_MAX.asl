// PTO-INSTRUCTION: {"arguments":[{"constant":"GMReduction_MAX"},{"operand":"address"},{"operand":"source0"},{"operand":"source1"},{"runtime":"CurrentBundlePadValue"}],"assembly":["MSCATTER_MAX <bundle operands>"],"block":["BSTART.MSCATTER.MAX DataType","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional, default 1)","B.DIM LB2=Col","B.IOT IndexTile, ValueTile, mask=PE_MASK, <last>","B.IOR BaseGPR, zero, zero, ->zero","BSTOP"],"catalog_indices":[108],"catalog_records":[{"arguments":[{"constant":"GMReduction_MAX"},{"operand":"address"},{"operand":"source0"},{"operand":"source1"},{"runtime":"CurrentBundlePadValue"}],"catalog_indices":[109],"command_mnemonic":"BSTART.MSCATTER.MAX","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"GM_RED_VALUE","family":"TLSU","fault_contract":"ExecuteTileInstruction","function":19,"legality_handler":"GM_RED_VALUE","name":"MSCATTER_MAX","operands":[{"field":"address","role":"base-address"},{"field":"source0","role":"indices"},{"field":"source1","role":"value"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","semantic_handler":"GM_RED_VALUE","state_effects":["operand:address:base-address","operand:source0:indices","operand:source1:value"]}],"classification":["memory-and-data-movement","irregular"],"command_mnemonic":"BSTART.MSCATTER.MAX","contract":{"block_composition":["BSTART.MSCATTER.MAX DataType","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional, default 1)","B.DIM LB2=Col","B.IOT IndexTile, ValueTile, mask=PE_MASK, <last>","B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)","BSTOP","When a GPR ExecutionMask is combined with a descriptor: B.IOR MaskLoGPR, MaskHiGPR, zero, ->zero, ExecMaskPresent (final record only; one/two mask words as required)"],"canonical_assembly":["MSCATTER_MAX <bundle operands>"],"defaults":["LB0 supplies DataTile ValidCol, LB1 supplies ValidRow, and LB2 supplies the independent physical Col; canonical macros require Col and default ValidCol to Col. Physical B.DIM omission defaults remain owned by the B.DIM contract.","GM indexed operation uses byte-displacement addresses and complete preflight.","For indexed TLSU, RegSrc0 is the unsigned per-PE GM base. When the first B.IOR is not a legacy GPR ExecutionMask record, the selector pair (RegSrc1, RegSrc2)=(0,0) means no range descriptor; any other pair selects full-width S64 MinIndexGPR and MaxIndexGPR relative byte displacements. The one-record ExecMaskPresent form keeps its legacy Base-plus-mask meaning. A descriptor with a GPR ExecutionMask uses an unflagged Base/Min/Max first record and one final contiguous mask record with ExecMaskPresent=1."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.MSCATTER.MAX DataType","B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)"],"exceptions":["Legality and access faults occur before effects."],"field_contracts":{},"field_zero_meanings":{},"legality":["GM-only; Shared, vector, packed, and U128 forms are rejected.","ValidRow and ValidCol are nonzero and match every Tile source and any published destination; selected-layout legality requires ValidCol <= Col, with CUBE descriptor rules applied separately.","A present range descriptor supplies signed 64-bit relative byte-displacement bounds, read from the current participating PE. The current request faults with Fault_TileLegality when MinIndex > MaxIndex, before its indexed memory or Tile destination effects; committed peer effects remain. Software certifies that every participating active indexed access start byte is within the inclusive bounds and that [Base+Min, Base+Max+AccessBytes) is nonwrapping in the 64-bit GM address domain; hardware does not validate each IndexTile value against the certificate."],"memory_effects":["One intrinsic atomic RMW per valid request."],"operands":[{"field":"address","role":"base-address"},{"field":"source0","role":"indices"},{"field":"source1","role":"value"}],"ordering":["Duplicate-address events serialize in implementation-defined order.","The optional descriptor is a conservative indexed access-set summary only. Absence or incomparable/possibly aliased translated ranges retain conservative dependence handling; interval disjointness may remove only conflict edges permitted by the existing PTO memory model and never weakens independent ordering constraints."],"standalone_opcode":false,"state_effects":["All valid requests take effect; atom forms publish observed old values."]},"contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"depends_on":["PTO-ARCH-MEMORY-MODEL-ORDERING","PTO-BLOCK-MODEL-DISPATCH-INDEXED-TLSU-RANGE-SCHEMA","PTO-TILE-MODEL-MEMORY-ADDRESSING","PTO-TILE-MODEL-MEMORY-ATOMICS","PTO-TILE-MODEL-MEMORY-GM-ATOM-RED"],"disposition":"accepted-direct-operation","effect_contract":"GM_RED_VALUE","engine":"TLSU","family":"TLSU","fault_contract":"ExecuteTileInstruction","function":19,"id":"PTO-TILE-MSCATTER-MAX","legality_handler":"GM_RED_VALUE","mnemonic":"MSCATTER_MAX","name":"MSCATTER_MAX","operands":[{"field":"address","role":"base-address"},{"field":"source0","role":"indices"},{"field":"source1","role":"value"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","semantic_handler":"GM_RED_VALUE","state_effects":["operand:address:base-address","operand:source0:indices","operand:source1:value"],"summary":"GM indexed mscatter.max operation.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
readonly func MSCATTERMAXEncodingMatches(operation: TileOperation) => boolean
begin
    return operation == TileOperation_MSCATTER_MAX;
end;
readonly func MSCATTERMAXHandler() => TileSemanticHandler
begin
    return TileHandler_GM_RED_VALUE;
end;
readonly func MSCATTERMAXOperation() => TileOperation
begin
    return TileOperation_MSCATTER_MAX;
end;

readonly func MSCATTERMAXLaneResult(data_type: TileDataType, old: Word, input: Word) => Word
begin
    // DOC-BEGIN: decode
    let element_bytes = TileMemoryElementBytes(data_type);
    let signed = TileDataTypeIsSigned(data_type);
    let normalized_old = GMReductionOperand(old, element_bytes, signed);
    let normalized_input = GMReductionOperand(input, element_bytes, signed);
    // DOC-END: decode

    // DOC-BEGIN: operation
    if signed then
        if SInt(normalized_old) > SInt(normalized_input) then
            return NormalizeMemoryAccessValue(
                normalized_old, element_bytes);
        else
            return NormalizeMemoryAccessValue(
                normalized_input, element_bytes);
        end;
    end;
    if UInt(normalized_old) > UInt(normalized_input) then
        return NormalizeMemoryAccessValue(normalized_old, element_bytes);
    else
        return NormalizeMemoryAccessValue(normalized_input, element_bytes);
    end;
    // DOC-END: operation
end;
