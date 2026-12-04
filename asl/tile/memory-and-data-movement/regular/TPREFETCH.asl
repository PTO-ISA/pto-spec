// PTO-INSTRUCTION: {"assembly":["TPREFETCH <bundle operands>"],"block":["BSTART.TPREFETCH DataType","B.DATR Layout (optional)","B.DIM LB0/ValidCol, LB1/ValidRow, LB2/Col (optional)","B.IOR base,row_stride (optional)","BSTOP"],"catalog_indices":[75],"catalog_records":[{"arguments":[{"operand":"address"},{"operand":"scalar0"},{"operand":"positive0"},{"operand":"positive1"},{"operand":"positive2"}],"command_mnemonic":"BSTART.TPREFETCH","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["Layout"],"pad_union":"must-zero"},"disposition":"accepted-direct-operation","effect_contract":"TPREFETCH","family":"TLSU","fault_contract":"ExecuteTileInstruction","function":3,"legality_handler":"TileOperandsLegal_TPREFETCH","name":"TPREFETCH","operands":[{"field":"address","role":"base-address"},{"field":"scalar0","role":"row-stride-elements"},{"field":"positive0","role":"valid-columns"},{"field":"positive1","role":"valid-rows"},{"field":"positive2","role":"physical-columns"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","semantic_handler":"TPREFETCH","state_effects":["operand:address:base-address","operand:scalar0:row-stride-elements","operand:positive0:valid-columns","operand:positive1:valid-rows","operand:positive2:physical-columns"]}],"classification":["memory-and-data-movement","regular"],"contract":{"block_composition":["BSTART.TPREFETCH DataType","B.DATR Layout (optional)","B.DIM LB0/ValidCol, LB1/ValidRow, LB2/Col (optional)","B.IOR base,row_stride (optional)","BSTOP"],"canonical_assembly":["TPREFETCH <bundle operands>"],"defaults":["Omitted B.DATR selects NORM; omitted LB0 and LB1 each select one, and omitted LB2 selects resolved ValidCol.","Omitted B.IOR supplies base zero and dense row stride equal to resolved Col for every PE. Explicit zero selectors remain actual zero values."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.TPREFETCH U8; B.DIM zero, 16, ->LB0; B.DIM zero, 4, ->LB1; B.DIM zero, 32, ->LB2; B.IOR zero, a0; BSTOP"],"exceptions":["Malformed dimensions, unsupported data attributes, any B.IOT or B.IOS, or any memory fault in the combined four-PE footprint rejects before the first request or event.","A rejected or faulting attempt changes no Tile, Shared, descriptor, payload, definedness, or allocation state."],"field_contracts":{},"field_zero_meanings":{"address":"An explicitly selected zero GPR supplies base address zero.","scalar0":"An explicitly selected zero GPR supplies row stride zero."},"legality":["TPREFETCH is selected only by BSTART.TPREFETCH at TLSU Function 3 and has no standalone opcode.","It has implicit participation 1111 and accepts no Local or Shared Tile binding.","ValidCol and ValidRow are positive; Col is a nonzero power of two and is at least ValidCol.","B.DATR permits only Layout as a nonzero operation attribute and requires the pad union to remain zero.","The non-packed raw carrier domain includes B64; prefetch addressing remains the existing explicit element-stride contract."],"memory_effects":["For each PE, prefetch the same typed, strided ValidRow x ValidCol GM footprint that TLOAD would read from that PE's private base and row-stride GPR values.","The operation records TLOAD-equivalent typed-element load events but produces no destination. Cache placement and retention are not architecturally visible."],"operands":[{"field":"address","role":"per-PE GM base"},{"field":"scalar0","role":"per-PE logical row stride in elements"},{"field":"positive0","role":"ValidCol"},{"field":"positive1","role":"ValidRow"},{"field":"positive2","role":"physical Col"}],"ordering":["Preflight all addresses and permissions for all four PEs before any event.","Use CurrentBundleMemoryOrder so aq/rl and PTO-RC behavior match TLOAD."],"standalone_opcode":false,"state_effects":["No destination Tile exists and no Tile or Shared state changes.","A successful attempt contributes only its typed memory-access and ordering events."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-MEMORY-GATHER-SCATTER"],"engine":"TLSU","id":"PTO-TILE-TPREFETCH","mnemonic":"TPREFETCH","summary":"Prefetches a typed, strided GM rectangle for all four PEs without producing a Tile destination.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TPREFETCH-FOOTPRINT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TPREFETCH MUST use TLOAD-equivalent typed address generation and events for
// all four PE-private base/stride inputs and MUST NOT allocate or write a Tile.
// NDF-END: PTO-TPREFETCH-FOOTPRINT-001
readonly func TPREFETCHOperation() => TileOperation
begin
    return TileOperation_TPREFETCH;
end;
pure func TPREFETCHDataTypeLegal(
    code: bits(5)) => boolean
begin
    if !TileDataTypeEncodingValid(code as TileDataTypeEncoding) then
        return FALSE;
    end;
    let data_type = TileDataTypeFromEncoding(code as TileDataTypeEncoding);
    return TileCarrierOrPackedBaselineDataTypeSupported(data_type);
end;

readonly func TPREFETCHHandler() => TileSemanticHandler
begin
    return TileHandler_TPREFETCH;
end;

pure func TPREFETCHPublishesTileDestination()
    => boolean
begin
    return FALSE;
end;

pure func TPREFETCHUsesTLOADFootprint()
    => boolean
begin
    return TRUE;
end;

type CorePEPrefetchAddresses of array [[PTO_MODEL_MEMORY_AGENTS]] of TilePayload;

func TPREFETCHCore(base_addresses: CorePEWords,
                   row_stride_elements: CorePEWords,
                   valid_columns: integer {1..65535},
                   valid_rows: integer {1..65535},
                   columns: integer {1..65535},
                   data_type: TileDataType)
begin
    // DOC-BEGIN: decode
    assert valid_columns <= columns;
    assert IsNonzeroPowerOfTwo(columns);
    assert valid_rows * valid_columns <= PTO_MODEL_TILE_ELEMENTS;
    // DOC-END: decode

    // DOC-BEGIN: operation
    var translated_addresses: CorePEPrefetchAddresses;
    // TPREFETCH is one four-PE block attempt.  Probe every typed element of
    // every PE before recording the first event so a fault cannot expose a
    // partial request or event prefix from an earlier PE.
    for pe = 0 to PTO_MODEL_MEMORY_AGENTS - 1 do
        let agent = pe as MemoryAgentId;
        for row = 0 to valid_rows - 1 looplimit 65536 do
            for column = 0 to valid_columns - 1 looplimit 65536 do
                let element = (row * valid_columns + column) as
                    ModelTileElementIndex;
                let memory_index = TileMemoryStridedIndex(
                    row as integer {0..65535},
                    column as integer {0..65535},
                    row_stride_elements[[agent]]);
                let address = TileMemoryIndexedAddress(
                    base_addresses[[agent]], memory_index, data_type);
                let probe = ProbeTileMemoryAccess(address, data_type, FALSE);
                if RaiseDataAccessFault(probe, address) then return; end;
                translated_addresses[[agent]][[element]] =
                    probe.translated_address;
            end;
        end;
    end;
    for pe = 0 to PTO_MODEL_MEMORY_AGENTS - 1 do
        let agent = pe as MemoryAgentId;
        for row = 0 to valid_rows - 1 looplimit 65536 do
            for column = 0 to valid_columns - 1 looplimit 65536 do
                let element = (row * valid_columns + column) as
                    ModelTileElementIndex;
                let translated_address =
                    translated_addresses[[agent]][[element]];
                let value = LoadTranslatedUnsigned(translated_address,
                    TileMemoryElementBytes(data_type));
                RecordPrefetchLoadEventForAgent(agent, translated_address,
                    TileMemoryElementBytes(data_type), value,
                    CurrentBundleMemoryOrder());
            end;
        end;
    end;
    // DOC-END: operation
end;

func TPREFETCHAllPEs(base_address: Word, row_stride_elements: Word,
                     valid_columns: integer {1..65535},
                     valid_rows: integer {1..65535},
                     columns: integer {1..65535},
                     data_type: TileDataType)
begin
    var base_addresses: CorePEWords;
    var row_strides: CorePEWords;
    for pe = 0 to PTO_MODEL_MEMORY_AGENTS - 1 do
        let agent = pe as MemoryAgentId;
        base_addresses[[agent]] = base_address;
        row_strides[[agent]] = row_stride_elements;
    end;
    TPREFETCHCore(base_addresses, row_strides, valid_columns, valid_rows,
        columns, data_type);
end;

func TPREFETCH(base_address: Word, row_stride_elements: Word,
               valid_columns: integer {1..65535},
               valid_rows: integer {1..65535},
               columns: integer {1..65535})
begin
    TPREFETCHAllPEs(base_address, row_stride_elements, valid_columns,
        valid_rows, columns, TileDataTypeFromEncoding(
            CurrentBundleTileOperationDataTypeCode()
                as TileDataTypeEncoding));
end;
