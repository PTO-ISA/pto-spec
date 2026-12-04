// PTO-UNIT: {"id":"PTO-BLOCK-MODEL-DISPATCH-NUMERIC-CONTROL","surface":"block","classification":["model","dispatch","numeric-control"],"depends_on":["PTO-BLOCK-MODEL-DISPATCH-TILE-SCHEMA","PTO-TILE-TCVT"]}
readonly func ResolveTileNumericExecutionControl(
    operation: integer {0..PTO_TILE_OPERATION_COUNT-1},
    operands: TileInstructionOperands) => NumericExecutionControl
begin
    var result = NumericExecutionControl {
        rounding_mode = operands.numeric_control.rounding_mode,
        saturating = operands.numeric_control.saturating
    };
    if operands.numeric_control.use_operation_default then
        result.rounding_mode = NumericRound_RNE;
        if TileOperationOfIndex(operation) == TileOperation_TCVT then
            let source_operation_type = if BundleTileOperationSelected() &&
                _BundleOperation.data_type_valid then TileDataTypeFromEncoding(
                    _BundleOperation.data_type as TileDataTypeEncoding)
                else _Tiles[[operands.source0]].data_type;
            result.rounding_mode = TCVTDefaultRounding(
                source_operation_type, _Tiles[[operands.destination0]].data_type);
        end;
    end;
    return result;
end;
