// PTO-UNIT: {"id":"PTO-TILE-MODEL-MEMORY-GATHER-SCATTER","surface":"tile","classification":["model","memory","gather-scatter"],"depends_on":["PTO-TILE-MODEL-MEMORY-LOAD-STORE","PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT-TYPES","PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-MEMORY-GATHER-SCATTER-VALUES","PTO-TILE-MODEL-STATE-TYPES","PTO-TILE-MODEL-LEGALITY-INDEXED-LAYOUT"]}
readonly func IndexedGatherInactiveDestinationValue(
    row: integer {0..65535}, column: integer {0..65535}) => Word
begin
    if _BundleExecutionMask.zero_inactive then
        return Zeros{PTO_XLEN};
    end;
    assert _BundleExecutionMask.merge_base_valid;
    let base = _Tiles[[_BundleExecutionMask.merge_base]];
    let element = TileLogicalLinearIndex(base, row, column);
    return TileReadLogicalElement(base, element);
end;

func CommitIndexedScatterTransactions(
    data_type: TileDataType, lane_order: ScatterLaneOrder,
    lane_count: integer {0..PTO_MODEL_TILE_ELEMENTS},
    original_addresses: TilePayload,
    translated_addresses: TilePayload, values: TilePayload)
begin
    // Duplicate-address lanes have an implementation-defined winner.  B.CATR
    // atomic makes the whole block non-interleavable, but does not select an
    // internal lane order or a duplicate-address winner.
    var commit_order = lane_order;
    if lane_count > 0 then
        for position = 0 to lane_count - 1
            looplimit PTO_MODEL_TILE_ELEMENTS do
            var selected_position:
                integer {0..PTO_MODEL_TILE_ELEMENTS-1} =
                    position as integer {0..PTO_MODEL_TILE_ELEMENTS-1};
            var selected = FALSE;
            for candidate_position = position to lane_count - 1
                looplimit PTO_MODEL_TILE_ELEMENTS do
                if !selected then
                    if ARBITRARY: boolean then
                        selected_position = candidate_position as
                            integer {0..PTO_MODEL_TILE_ELEMENTS-1};
                        selected = TRUE;
                    end;
                end;
            end;
            let selected_element = commit_order[[selected_position]];
            commit_order[[selected_position]] = commit_order[[position]];
            commit_order[[position]] = selected_element;
            let element = UInt(commit_order[[position]]) as
                ModelTileElementIndex;
            var stored_value = values[[element]];
            if TileDataTypeIsFourBit(data_type) then
                StoreTranslatedForMemoryRequest(
                    original_addresses[[element]],
                    translated_addresses[[element]], 1, stored_value,
                    MemoryShareability_IntraCore,
                    MemoryRequestClass_IndexedGenerated);
            else
                stored_value = StoreIndexedMemoryElement(
                    original_addresses[[element]],
                    translated_addresses[[element]], data_type, FALSE,
                    values[[element]]);
            end;
            RecordIndexedStoreEvent(translated_addresses[[element]],
                TileMemoryElementBytes(data_type), stored_value,
                CurrentBundleMemoryOrder());
        end;
    end;
end;

// The generated direct-operation dispatcher carries one decoded base and
// stride value.  Its wrapper applies those values to all four PEs; complete
// architectural bundles use ExecuteBundleTPREFETCHOperation below to read the
// same selectors independently from each PE-private GPR file.
