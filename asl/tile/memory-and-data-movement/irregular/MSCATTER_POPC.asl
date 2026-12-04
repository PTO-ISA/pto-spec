// PTO-INSTRUCTION: {"arguments":[{"constant":"GMReduction_POPC"},{"operand":"address"},{"operand":"source0"}],"assembly":["MSCATTER_POPC <bundle operands>"],"block":["BSTART.MSCATTER.POPC DataType","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional, default 1)","B.DIM LB2=Col","B.IOT IndexTile, mask=PE_MASK, <last>","B.IOR BaseGPR, zero, zero, ->zero","BSTOP"],"catalog_indices":[116],"catalog_records":[{"arguments":[{"constant":"GMReduction_POPC"},{"operand":"address"},{"operand":"source0"}],"catalog_indices":[117],"command_mnemonic":"BSTART.MSCATTER.POPC","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"GM_RED_POPC","family":"TLSU","fault_contract":"ExecuteTileInstruction","function":27,"legality_handler":"GM_RED_POPC","name":"MSCATTER_POPC","operands":[{"field":"address","role":"base-address"},{"field":"source0","role":"indices"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","semantic_handler":"GM_RED_POPC","state_effects":["operand:address:base-address","operand:source0:indices"]}],"classification":["memory-and-data-movement","irregular"],"command_mnemonic":"BSTART.MSCATTER.POPC","contract":{"block_composition":["BSTART.MSCATTER.POPC DataType","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional, default 1)","B.DIM LB2=Col","B.IOT IndexTile, mask=PE_MASK, <last>","B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)","BSTOP","When a GPR ExecutionMask is combined with a descriptor: B.IOR MaskLoGPR, MaskHiGPR, zero, ->zero, ExecMaskPresent (final record only; one/two mask words as required)"],"canonical_assembly":["MSCATTER_POPC <bundle operands>"],"defaults":["LB0 supplies DataTile ValidCol, LB1 supplies ValidRow, and LB2 supplies the independent physical Col; canonical macros require Col and default ValidCol to Col. Physical B.DIM omission defaults remain owned by the B.DIM contract.","GM indexed operation uses byte-displacement addresses and complete preflight.","For indexed TLSU, RegSrc0 is the unsigned per-PE GM base. When the first B.IOR is not a legacy GPR ExecutionMask record, the selector pair (RegSrc1, RegSrc2)=(0,0) means no range descriptor; any other pair selects full-width S64 MinIndexGPR and MaxIndexGPR relative byte displacements. The one-record ExecMaskPresent form keeps its legacy Base-plus-mask meaning. A descriptor with a GPR ExecutionMask uses an unflagged Base/Min/Max first record and one final contiguous mask record with ExecMaskPresent=1."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.MSCATTER.POPC DataType","B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)"],"exceptions":["Legality and access faults occur before effects."],"field_contracts":{},"field_zero_meanings":{},"legality":["GM-only; Shared, vector, packed, and U128 forms are rejected.","The body binds one terminating Local B.IOT carrying only IndexTile; ValueTile and destination fields are forbidden.","ValidRow and ValidCol are nonzero and match every Tile source and any published destination; selected-layout legality requires ValidCol <= Col, with CUBE descriptor rules applied separately.","A present range descriptor supplies signed 64-bit relative byte-displacement bounds, read from the current participating PE. The current request faults with Fault_TileLegality when MinIndex > MaxIndex, before its indexed memory or Tile destination effects; committed peer effects remain. Software certifies that every participating active indexed access start byte is within the inclusive bounds and that [Base+Min, Base+Max+AccessBytes) is nonwrapping in the 64-bit GM address domain; hardware does not validate each IndexTile value against the certificate."],"memory_effects":["One intrinsic atomic RMW per valid request."],"operands":[{"field":"address","role":"base-address"},{"field":"source0","role":"indices"}],"ordering":["Duplicate-address events serialize in implementation-defined order.","The optional descriptor is a conservative indexed access-set summary only. Absence or incomparable/possibly aliased translated ranges retain conservative dependence handling; interval disjointness may remove only conflict edges permitted by the existing PTO memory model and never weakens independent ordering constraints."],"standalone_opcode":false,"state_effects":["Every valid index contributes one U32 increment; no ValueTile or destination is read or published."]},"contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"depends_on":["PTO-ARCH-MEMORY-MODEL-ORDERING","PTO-BLOCK-MODEL-DISPATCH-INDEXED-TLSU-RANGE-SCHEMA","PTO-TILE-MODEL-MEMORY-ADDRESSING","PTO-TILE-MODEL-MEMORY-ATOMICS","PTO-TILE-MODEL-MEMORY-GM-ATOM-RED-EXECUTION"],"disposition":"accepted-direct-operation","effect_contract":"GM_RED_POPC","engine":"TLSU","family":"TLSU","fault_contract":"ExecuteTileInstruction","function":27,"id":"PTO-TILE-MSCATTER-POPC","legality_handler":"GM_RED_POPC","mnemonic":"MSCATTER_POPC","name":"MSCATTER_POPC","operands":[{"field":"address","role":"base-address"},{"field":"source0","role":"indices"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","semantic_handler":"GM_RED_POPC","state_effects":["operand:address:base-address","operand:source0:indices"],"summary":"GM indexed mscatter.popc operation.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
readonly func MSCATTERPOPCEncodingMatches(operation: TileOperation) => boolean
begin
    return operation == TileOperation_MSCATTER_POPC;
end;
readonly func MSCATTERPOPCHandler() => TileSemanticHandler
begin
    return TileHandler_GM_RED_POPC;
end;
readonly func MSCATTERPOPCOperation() => TileOperation
begin
    return TileOperation_MSCATTER_POPC;
end;

func GM_RED_POPC(operation: GMReductionOperation, base_address: Word, indices: TileIndex)
begin
    // DOC-BEGIN: decode
    let data_type = TileDataType_U32;
    let index_tile = _Tiles[[indices]];
    // DOC-END: decode

    // DOC-BEGIN: operation
    var translated_addresses: TilePayload;
    var write_translated_addresses: TilePayload;
    var original_addresses: TilePayload;
    var lane_order: ScatterLaneOrder;
    var lane_count: integer {0..PTO_MODEL_TILE_ELEMENTS} = 0;
    assert IndexedTLSUExecutionMaskContentsDefined(indices);
    for row = 0 to index_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to index_tile.valid_columns - 1 looplimit 65536 do
            if BundleExecutionMaskActiveAt(
                   index_tile.layout, row as integer {0..65535},
                   column as integer {0..65535}) then
            let element = TileStorageIndex(index_tile,
                row as integer {0..65535}, column as integer {0..65535});
            let address = TileMemoryByteDisplacementAddress(base_address,
                index_tile.payload[[element]], index_tile.data_type);
            let read_probe = ProbeTileMemoryAccess(address, data_type, FALSE);
            if RaiseDataAccessFault(read_probe, address) then return; end;
            let write_probe = ProbeTileMemoryAccess(address, data_type, TRUE);
            if RaiseDataAccessFault(write_probe, address) then return; end;
            if read_probe.translated_address != write_probe.translated_address then
                SetFault(Fault_DataPage, address);
                return;
            end;
            original_addresses[[element]] = address;
            translated_addresses[[element]] = read_probe.translated_address;
            write_translated_addresses[[element]] = write_probe.translated_address;
            lane_order[[lane_count]] = NaturalToWord(element);
            lane_count = (lane_count + 1) as integer {0..PTO_MODEL_TILE_ELEMENTS};
            end;
        end;
    end;
    for position = 0 to lane_count - 1 looplimit PTO_MODEL_TILE_ELEMENTS do
        var selected_position: integer {0..PTO_MODEL_TILE_ELEMENTS-1} =
            position as integer {0..PTO_MODEL_TILE_ELEMENTS-1};
        var selected = FALSE;
        for candidate_position = position to lane_count - 1
            looplimit PTO_MODEL_TILE_ELEMENTS do
            if !selected && ARBITRARY: boolean then
                selected_position = candidate_position as
                    integer {0..PTO_MODEL_TILE_ELEMENTS-1};
                selected = TRUE;
            end;
        end;
        let selected_element = lane_order[[selected_position]];
        lane_order[[selected_position]] = lane_order[[position]];
        lane_order[[position]] = selected_element;
        let element = UInt(lane_order[[position]]) as ModelTileElementIndex;
        let old_raw = LoadTranslatedUnsigned(translated_addresses[[element]],
            TileMemoryElementBytes(data_type));
        let old = DecodeTileMemoryElementRaw(old_raw, data_type, FALSE);
        let new_value = old + Zeros{PTO_XLEN} + 1;
        - = StoreIndexedMemoryElement(original_addresses[[element]],
            write_translated_addresses[[element]], data_type, FALSE, new_value);
        RecordIndexedAtomicEvent(write_translated_addresses[[element]],
            TileMemoryElementBytes(data_type), old_raw,
            NormalizeMemoryAccessValue(new_value, TileMemoryElementBytes(data_type)),
            CurrentBundleMemoryOrder(), TRUE);
    end;
    // DOC-END: operation
end;
