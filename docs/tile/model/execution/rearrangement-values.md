<!-- GENERATED FROM: asl/tile/model/execution/rearrangement-values.asl -->
# Rearrangement Values

**Normative ASL source:** `asl/tile/model/execution/rearrangement-values.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-TILE-MODEL-EXECUTION-REARRANGEMENT-VALUES}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-model-execution-rearrangement-values-purpose role=purpose-scope -->
## Purpose and scope

This unit implements value-returning forms of `TPERMUTE`, `TSHUF`, `TPACK`, and `TUNPACK` for CUBE cell rearrangement.

<!-- PTO-READER-BLOCK: tile-model-execution-rearrangement-values-concepts role=concepts-state -->
## Concepts and state

The operations work in cell bytes or raw 32-bit planes while retaining the destination descriptor. Execution-mask inactive coordinates use zero or the selected merge base.

<!-- PTO-READER-BLOCK: tile-model-execution-rearrangement-values-rules role=rules-interactions -->
## Rules and interactions

`TPERMUTEToValue` validates every index before its first write. `TSHUFToValue` selects rows by segment controls, while `TPACKToValue` and `TUNPACKToValue` assemble or extract configured byte ranges.

<!-- PTO-READER-BLOCK: tile-model-execution-rearrangement-values-boundaries role=boundaries -->
## Architectural boundaries

Operand and control legality is owned by the rearrangement legality units. These helpers preserve the valid-region contract and use `TilePad_Null`; they do not perform instruction decode or destination commit.

<!-- PTO-READER-BLOCK: tile-model-execution-rearrangement-values-example role=example-usage -->
## Non-normative reading example

A `TPACKToValue` control that selects two bytes from each source joins those byte ranges into each active destination word, leaving inactive groups at zero or their merge-base value.

<!-- PTO-READER-BLOCK: tile-model-execution-rearrangement-values-related role=related-owners-navigation -->
## Related owners

- [Related owner](rearrangement.md) defines the shared byte, row, and control interpretation used by these value builders.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/tile/model/execution/rearrangement-values.asl -->
```asl
// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-REARRANGEMENT-VALUES","surface":"tile","classification":["model","execution","rearrangement-values"],"depends_on":["PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-EXECUTION-REARRANGEMENT","PTO-TILE-MODEL-LEGALITY-LAYOUT-REARRANGEMENT","PTO-TILE-MODEL-STATE-TYPES","PTO-TILE-TPACK","PTO-TILE-TUNPACK","PTO-TILE-TPERMUTE","PTO-TILE-TSHUF"]}

func TPERMUTEToValue(destination: TileOutputValueTarget,
                     source0: TileIndex, source1: TileIndex,
                     indices: TileIndex) => TileInfo
begin
    return ExecuteTPERMUTEToValue(destination, source0, source1, indices);
end;

func TSHUFToValue(destination: TileOutputValueTarget,
                  source: TileIndex, controls: TileIndex,
                  control: Word) => TileInfo
begin
    return ExecuteTSHUFToValue(destination, source, controls, control);
end;

func TPACKToValue(destination: TileOutputValueTarget,
                  source0: TileIndex, source1: TileIndex,
                  control: Word) => TileInfo
begin
    return ExecuteTPACKToValue(destination, source0, source1, control);
end;

func TUNPACKToValue(destination: TileOutputValueTarget,
                    source: TileIndex, control: Word) => TileInfo
begin
    return ExecuteTUNPACKToValue(destination, source, control);
end;
```
<!-- GENERATED-ASL-END: unit -->
