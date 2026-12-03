<!-- GENERATED FROM: asl/tile/model/memory/gather-scatter-values.asl -->
# Gather Scatter Values

**Normative ASL source:** `asl/tile/model/memory/gather-scatter-values.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-TILE-MODEL-MEMORY-GATHER-SCATTER-VALUES}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-model-memory-gather-scatter-values-purpose role=purpose-scope -->
## Purpose and scope

This unit builds detached results for indexed gather operations, including the predicate-masked form.

<!-- PTO-READER-BLOCK: tile-model-memory-gather-scatter-values-concepts role=concepts-state -->
## Concepts and state

The index Tile supplies byte displacements from the base address. Execution-mask-inactive destinations take zero or a merge-base value, while active but predicate-disabled lanes retain the selected pad initialization.

<!-- PTO-READER-BLOCK: tile-model-memory-gather-scatter-values-rules role=rules-interactions -->
## Rules and interactions

`MGATHERToValue` and `MGATHER_MASKToValue` preflight every active access before loading. They record indexed-load events and decode four-bit transfers into two logical destination columns.

<!-- PTO-READER-BLOCK: tile-model-memory-gather-scatter-values-boundaries role=boundaries -->
## Architectural boundaries

Source and destination layouts, index types, shape, and definedness are asserted from prior legality checks. A data-access fault returns the original destination value before any load result is installed.

<!-- PTO-READER-BLOCK: tile-model-memory-gather-scatter-values-example role=example-usage -->
## Non-normative reading example

For a four-bit destination, one active index loads one byte and writes its low and high nibbles into two adjacent logical columns.

<!-- PTO-READER-BLOCK: tile-model-memory-gather-scatter-values-related role=related-owners-navigation -->
## Related owners

- [Related owner](load-store.md) defines translated loads, event recording, and memory-element decoding reused by indexed gathers.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/tile/model/memory/gather-scatter-values.asl -->
```asl
// PTO-UNIT: {"id":"PTO-TILE-MODEL-MEMORY-GATHER-SCATTER-VALUES","surface":"tile","classification":["model","memory","gather-scatter-values"],"depends_on":["PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-MEMORY-LOAD-STORE","PTO-TILE-MODEL-LEGALITY-INDEXED-LAYOUT","PTO-TILE-MODEL-LEGALITY-MEMORY-SCHEMA","PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT-TYPES","PTO-TILE-MODEL-STATE-TYPES"]}
readonly func IndexedGatherInactiveDestinationValueForOutput(
    destination: TileOutputValueTarget,
    row: integer {0..65535}, column: integer {0..65535}) => Word
begin
    if _BundleExecutionMask.zero_inactive then
        return Zeros{PTO_XLEN};
    end;
    assert _BundleExecutionMask.merge_base_valid;
    if _BundleExecutionMask.merge_base == destination.destination then
        let element = TileLogicalLinearIndex(destination.value, row, column);
        return TileReadLogicalElement(destination.value, element);
    end;
    let base = _Tiles[[_BundleExecutionMask.merge_base]];
    let element = TileLogicalLinearIndex(base, row, column);
    return TileReadLogicalElement(base, element);
end;
```
<!-- GENERATED-ASL-END: unit -->
