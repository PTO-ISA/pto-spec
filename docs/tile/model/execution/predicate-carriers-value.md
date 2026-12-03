<!-- GENERATED FROM: asl/tile/model/execution/predicate-carriers-value.asl -->
# Predicate Carriers Value

**Normative ASL source:** `asl/tile/model/execution/predicate-carriers-value.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS-VALUE}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-model-execution-predicate-carriers-value-purpose role=purpose-scope -->
## Purpose and scope

This unit converts GPR predicate carriers into detached CUBE values and applies GPR-carried predicates to CUBE select operations.

<!-- PTO-READER-BLOCK: tile-model-execution-predicate-carriers-value-concepts role=concepts-state -->
## Concepts and state

`TGPR2TToValue` accepts four GPR sources and a `U8` CUBE destination. `CUBE_M32` uses a 32-by-4 shape, while `CUBE_M16` uses a 16-by-8 shape; the rounding-mode field selects the byte offset.

<!-- PTO-READER-BLOCK: tile-model-execution-predicate-carriers-value-rules role=rules-interactions -->
## Rules and interactions

The helper initializes padding, writes only execution-mask-active coordinates, and marks the valid region defined. The select helpers validate numeric CUBE sources before applying the low and high GPR mask words.

<!-- PTO-READER-BLOCK: tile-model-execution-predicate-carriers-value-boundaries role=boundaries -->
## Architectural boundaries

Only the accepted CUBE layouts, exact shapes, pad setting, and rounding-mode values are legal. These functions return values and do not allocate or commit destination state.

<!-- PTO-READER-BLOCK: tile-model-execution-predicate-carriers-value-example role=example-usage -->
## Non-normative reading example

With a `CUBE_M32` destination and byte offset 2, `TGPR2TToValue` places one packed predicate byte from the four GPRs into column 2 of each active row.

<!-- PTO-READER-BLOCK: tile-model-execution-predicate-carriers-value-related role=related-owners-navigation -->
## Related owners

- [Related owner](predicate-carriers.md) defines the predicate packing and CUBE GPR-mask interpretation used here.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/tile/model/execution/predicate-carriers-value.asl -->
```asl
// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS-VALUE","surface":"tile","classification":["model","execution","predicate-carriers-value"],"depends_on":["PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS","PTO-TILE-MODEL-STATE-TYPES"]}

readonly func TileOperandsLegal_TGPR2TToValue(
    destination: TileOutputValueTarget,
    source0: TileIndex, source1: TileIndex,
    source2: TileIndex, source3: TileIndex) => boolean
begin
    let tile = destination.value;
    if source0 >= PTO_ABSOLUTE_GPR_COUNT ||
       source1 >= PTO_ABSOLUTE_GPR_COUNT ||
       source2 >= PTO_ABSOLUTE_GPR_COUNT ||
       source3 >= PTO_ABSOLUTE_GPR_COUNT ||
       !TileCubeDescriptorLegal(tile) ||
       tile.storage_kind != TileStorage_Numeric ||
       tile.data_type != TileDataType_U8 ||
       !TileLayoutIsCube(tile.layout) ||
       !TileTGPR2TRModeLegal(_BundleDataAttributes.rounding_mode) ||
       !TileTGPR2TPadLegal() then
        return FALSE;
    end;
    return (tile.layout == TileLayout_CUBE_M32 &&
            tile.valid_rows == 32 && tile.valid_columns == 4) ||
           (tile.layout == TileLayout_CUBE_M16 &&
            tile.valid_rows == 16 && tile.valid_columns == 8);
end;

readonly func TileOperandsLegal_ExecuteTileSelectCUBEGPRAsToValue(
    destination: TileOutputValueTarget,
    source_true: TileIndex, source_false: TileIndex,
    operation_type: TileDataType) => boolean
begin
    let output = destination.value;
    let true_tile = _Tiles[[source_true]];
    let false_tile = _Tiles[[source_false]];
    return TileSelectDataTypeSupported(operation_type) &&
           TileCubePredicateGPRShapeLegalAs(source_true, operation_type) &&
           TileCubeNumericShapeMatch(source_true, source_false) &&
           TileCubeNumericContentsDefined(source_true) &&
           TileCubeNumericContentsDefined(source_false) &&
           TileCarrierWidthCompatible(true_tile.data_type, operation_type) &&
           TileCarrierWidthCompatible(false_tile.data_type, operation_type) &&
           TileCubeDescriptorLegal(output) &&
           output.storage_kind == TileStorage_Numeric &&
           output.data_type == operation_type &&
           TileCubeDescriptorLegal(true_tile) &&
           output.rows == true_tile.rows &&
           output.valid_rows == true_tile.valid_rows &&
           output.valid_columns == true_tile.valid_columns &&
           output.layout == true_tile.layout;
end;

readonly func TileOperandsLegal_ExecuteTileSelectScalarCUBEGPRAsToValue(
    destination: TileOutputValueTarget,
    source_true: TileIndex, scalar_false: Word,
    operation_type: TileDataType) => boolean
begin
    let output = destination.value;
    let true_tile = _Tiles[[source_true]];
    return TileSelectDataTypeSupported(operation_type) &&
           TileCubePredicateGPRShapeLegalAs(source_true, operation_type) &&
           TileCubeNumericContentsDefined(source_true) &&
           TileCarrierWidthCompatible(true_tile.data_type, operation_type) &&
           TileCubeDescriptorLegal(output) &&
           output.storage_kind == TileStorage_Numeric &&
           output.data_type == operation_type &&
           TileCubeDescriptorLegal(true_tile) &&
           output.rows == true_tile.rows &&
           output.valid_rows == true_tile.valid_rows &&
           output.valid_columns == true_tile.valid_columns &&
           output.layout == true_tile.layout;
end;
```
<!-- GENERATED-ASL-END: unit -->
