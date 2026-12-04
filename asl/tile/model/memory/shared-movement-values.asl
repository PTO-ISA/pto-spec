// PTO-UNIT: {"id":"PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT-VALUES","surface":"tile","classification":["model","memory","shared-movement-values"],"depends_on":["PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT-TYPES","PTO-TILE-MODEL-STATE-SHARED-REGISTERS","PTO-TILE-MODEL-STATE-TYPES","PTO-TILE-MODEL-LEGALITY-DTYPE-LAYOUT"]}
readonly func SharedTileElementRegion(tile: TileInfo,
                                  element: PackedTileElementIndex)
                                  => integer {0..3}
begin
    let bit_offset: integer = element * TileElementBits(tile.data_type);
    let byte_offset: integer = bit_offset DIVRM 8;
    assert byte_offset < tile.capacity_bytes;
    return ((byte_offset * 4) DIVRM tile.capacity_bytes)
        as integer {0..3};
end;

readonly func CopySharedTilePackedRowSlack(
    destination: TileInfo, source: TileInfo,
    source_offset: PackedTileElementIndex) => TileInfo
begin
    if !TilePackedRowsHavePhysicalSlack(destination) then
        return destination;
    end;
    var result = destination;
    for row = 0 to destination.rows - 1 looplimit 65536 do
        let index = TilePackedRowSlackIndex(destination,
            row as integer {0..65535});
        let source_index = (source_offset + index) as PackedTileElementIndex;
        result = TileInfoWithPackedRowSlack(result,
            row as integer {0..65535},
            TileReadLogicalElement(source, source_index),
            TileLogicalElementDefined(source, source_index));
    end;
    return result;
end;

readonly func SharedTileValidDefinedCount(tile: TileInfo)
    => integer {0..524288}
begin
    var count: integer {0..524288} = 0;
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(tile,
                row as integer {0..65535}, column as integer {0..65535});
            if TileLogicalElementDefined(tile, element) then
                count = (count + 1) as integer {0..524288};
            end;
        end;
    end;
    return count;
end;
