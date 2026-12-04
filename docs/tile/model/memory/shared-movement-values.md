<!-- GENERATED FROM: asl/tile/model/memory/shared-movement-values.asl -->
# Shared Movement Values

**Normative ASL source:** `asl/tile/model/memory/shared-movement-values.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT-VALUES}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-purpose role=purpose-scope -->
## Purpose and scope

This unit builds detached Local values from Shared Tiles, per-PE Tile snapshots, or a GMOV source snapshot.

<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-concepts role=concepts-state -->
## Concepts and state

`SharedTileElementRegion` maps an element to one of four capacity regions. Shared-to-Local paths preserve descriptor shape and copy payload values into a caller-provided output target.

<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-rules role=rules-interactions -->
## Rules and interactions

`TMOVSharedToLocalToValue` reads a published Shared Tile. Without a valid current PE context, the per-PE form scans all four PE snapshots selected by the mask. With a valid current PE context, it narrows the scan to the current PE and copies that snapshot only when its mask bit is set. In both cases, mask `1111` marks the result contents and valid region defined; `GMOVFromSourceTileToValue` copies payload and definedness.

<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-boundaries role=boundaries -->
## Architectural boundaries

A zero PE mask returns the unchanged destination value. Callers establish allocation, publication, matching descriptors, and legal source generations before these helpers run.

<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-example role=example-usage -->
## Non-normative reading example

Without a current PE context, mask `1111` incorporates all four matching snapshots. With current PE context PE2, the same mask copies only the PE2 snapshot and still marks the result defined; the current-context selection has already narrowed execution to that PE.

<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-related role=related-owners-navigation -->
## Related owners

- [Related owner](shared-movement-types.md) defines the container types used for per-PE snapshots.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/tile/model/memory/shared-movement-values.asl -->
```asl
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
```
<!-- GENERATED-ASL-END: unit -->
