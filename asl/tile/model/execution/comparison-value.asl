// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-COMPARISON-VALUE","surface":"tile","classification":["model","execution","comparison-value"],"depends_on":["PTO-TILE-MODEL-EXECUTION-COMPARISON","PTO-TILE-MODEL-EXECUTION-MASK-COMPARISON","PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS","PTO-TILE-MODEL-STATE-TYPES","PTO-TILE-TCMP","PTO-TILE-TCMPS"]}

func ExecuteTileCompareToValue(
    destination: TileOutputValueTarget, source_left: TileIndex,
    source_right: TileIndex, comparison: TileComparison) => TileInfo
begin
    let (operation_type_valid, operation_type) =
        ResolveTileCarrierOperationType(_Tiles[[source_left]].data_type);
    assert operation_type_valid;
    return ExecuteTileCompareAsToValue(destination, source_left, source_right,
        comparison, operation_type);
end;

func ExecuteTileCompareScalarToValue(
    destination: TileOutputValueTarget, source: TileIndex, scalar: Word,
    comparison: TileComparison) => TileInfo
begin
    let (operation_type_valid, operation_type) =
        ResolveTileCarrierOperationType(_Tiles[[source]].data_type);
    assert operation_type_valid;
    return ExecuteTileCompareScalarAsToValue(destination, source, scalar,
        comparison, operation_type);
end;
