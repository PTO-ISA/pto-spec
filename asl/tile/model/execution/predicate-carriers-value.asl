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
