// PTO-TEST: {"id":"PTO-AVS-TILE-TMOV-SHARED-DEFINED-PADDING-001","source":"asl/tile/layout-and-rearrangement/layout/TMOV.asl","requirements":["PTO-TMOV-CONTRACT-001"],"kind":"execution","summary":"NORM Shared extraction preserves physical padding, packed physical-row mapping, and selected valid-region definedness","pass_condition":"U64 padding retains value and definedness, and both extraction helpers preserve the final row and slack lane of an odd-width packed tile","related_sources":["asl/tile/model/memory/shared-movement-values.asl","asl/tile/model/definedness/elements.asl","asl/tile/model/definedness/packed-boundary.asl"]}
func main() => integer
begin
    ResetProfileState();
    ConfigureTile(0, 512, 4, 16, 1, 2, TileDataType_U64, TileLayout_RowMajor);
    ConfigureTile(1, 512, 4, 16, 1, 2, TileDataType_U64, TileLayout_RowMajor);
    var source = _Tiles[[0]];
    source = TileInfoWithLogicalElementAndDefined(source, 0, Zeros{PTO_XLEN} + 1, TRUE);
    source = TileInfoWithLogicalElementAndDefined(source, 1, Zeros{PTO_XLEN} + 2, TRUE);
    source = TileInfoWithLogicalElementAndDefined(source, 2, Zeros{PTO_XLEN} + 99, TRUE);
    source = TileInfoWithLogicalElementAndDefined(source, 3, Zeros{PTO_XLEN} + 77, FALSE);
    let target = TileOutputValueTarget { destination = 1, value = _Tiles[[1]] };
    let result = TMOVSharedToLocalToValue(target, Zeros{6} as SharedTileID, source, '1000');
    assert result.contents_defined && result.defined_valid_elements == 2;
    assert TileLogicalElementDefined(result, 2) && TileReadLogicalElement(result, 2) == Zeros{PTO_XLEN} + 99;
    assert !TileLogicalElementDefined(result, 3);
    var sources: CorePETileInfos;
    sources[[0 as MemoryAgentId]] = source;
    let selected = TMOVSharedToLocalPerPEToValue(target, sources, '1000');
    assert selected.contents_defined && selected.defined_valid_elements == 2;
    assert TileLogicalElementDefined(selected, 2) && TileReadLogicalElement(selected, 2) == Zeros{PTO_XLEN} + 99;
    assert !TileLogicalElementDefined(selected, 3);

    ConfigureTile(0, 512, 64, 15, 64, 15, TileDataType_E2M1X2,
        TileLayout_RowMajor);
    ConfigureTile(1, 512, 64, 15, 64, 15, TileDataType_E2M1X2,
        TileLayout_RowMajor);
    for row = 0 to 63 looplimit 64 do
        for column = 0 to 14 looplimit 15 do
            WriteTileElement(0, row, column,
                Zeros{PTO_XLEN} + ((row + column) MOD 16));
        end;
    end;
    _Tiles[[0]] = TileInfoWithPackedRowSlack(_Tiles[[0]], 63,
        Zeros{PTO_XLEN} + 13, TRUE);
    let packed_target = TileOutputValueTarget {
        destination = 1, value = _Tiles[[1]]
    };
    let packed_result = TMOVSharedToLocalToValue(packed_target,
        Zeros{6} as SharedTileID, _Tiles[[0]], '1000');
    let last_row_first = TileLogicalLinearIndex(packed_result, 63, 0);
    let last_slack = TilePackedRowSlackIndex(packed_result, 63);
    assert last_row_first == 1008;
    assert TileLogicalElementDefined(packed_result, last_row_first);
    assert TileReadLogicalElement(packed_result, last_row_first) ==
        Zeros{PTO_XLEN} + 15;
    assert TileLogicalElementDefined(packed_result, last_slack);
    assert TileReadLogicalElement(packed_result, last_slack) ==
        Zeros{PTO_XLEN} + 13;
    sources[[0 as MemoryAgentId]] = _Tiles[[0]];
    let packed_selected = TMOVSharedToLocalPerPEToValue(packed_target,
        sources, '1000');
    assert TileLogicalElementDefined(packed_selected, last_row_first);
    assert TileReadLogicalElement(packed_selected, last_row_first) ==
        Zeros{PTO_XLEN} + 15;
    assert TileLogicalElementDefined(packed_selected, last_slack);
    assert TileReadLogicalElement(packed_selected, last_slack) ==
        Zeros{PTO_XLEN} + 13;
    return 0;
end;
