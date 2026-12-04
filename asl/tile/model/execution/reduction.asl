// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-REDUCTION","surface":"tile","classification":["model","execution","reduction"],"depends_on":["PTO-TILE-MODEL-EXECUTION-ELEMENTWISE","PTO-TILE-MODEL-STATE-TYPES"]}
// PTO-REQ-TEPL-REDUCE-001: exact row, column, and index reductions.

// NDF-BEGIN: PTO-TILE-ARG-REDUCTION-NAN-001
// ndf: kind=executable level=L3 layer=tile status=accepted
// When every element of a floating-point ARGMIN or ARGMAX axis is NaN, the
// result MUST be U32 index zero. The ordinary typed MIN/MAX steps and the
// accumulation of their numeric flags MUST still execute.
// NDF-END: PTO-TILE-ARG-REDUCTION-NAN-001

pure func TileReductionOneEncoding(
    data_type: TileDataType) => Word
begin
    case data_type of
        when TileDataType_FP64 =>
            return Zeros{PTO_XLEN} + 0x3ff0000000000000;
        when TileDataType_FP32, TileDataType_TF32,
             TileDataType_HF32 =>
            return Zeros{PTO_XLEN} + 0x3f800000;
        when TileDataType_FP16 =>
            return Zeros{PTO_XLEN} + 0x3c00;
        when TileDataType_BF16 =>
            return Zeros{PTO_XLEN} + 0x3f80;
        when TileDataType_E4M3 =>
            return Zeros{PTO_XLEN} + 0x38;
        when TileDataType_E5M2 =>
            return Zeros{PTO_XLEN} + 0x3c;
        when TileDataType_S64, TileDataType_S32,
             TileDataType_S16, TileDataType_S8,
             TileDataType_U64, TileDataType_U32,
             TileDataType_U16, TileDataType_U8 =>
            return Zeros{PTO_XLEN} + 1;
        otherwise =>
            unreachable;
    end;
end;

pure func TileReductionInitialValue(
    operation: TileReductionOperation,
    data_type: TileDataType,
    first: Word) => Word
begin
    case operation of
        when TileReduction_SUM =>
            return Zeros{PTO_XLEN};
        when TileReduction_PRODUCT =>
            return TileReductionOneEncoding(data_type);
        when TileReduction_MIN, TileReduction_MAX,
             TileReduction_ARGMIN, TileReduction_ARGMAX =>
            return first;
    end;
end;

func TileProfileReductionInitial(
    operation: TileReductionOperation,
    data_type: TileDataType,
    first: Word) => Word
begin
    return TileReductionInitialValue(
        operation,
        data_type,
        first);
end;

func TileReductionStepWithFlags(
    operation: TileReductionOperation,
    data_type: TileDataType,
    accumulator: Word,
    value: Word) => (Word, boolean, bits(5))
begin
    var binary_operation: TileBinaryOperation;
    case operation of
        when TileReduction_SUM =>
            binary_operation = TileBinary_ADD;
        when TileReduction_PRODUCT =>
            binary_operation = TileBinary_MUL;
        when TileReduction_MIN, TileReduction_ARGMIN =>
            binary_operation = TileBinary_MIN;
        when TileReduction_MAX, TileReduction_ARGMAX =>
            binary_operation = TileBinary_MAX;
    end;

    let (result, flags) = TileProfileBinaryWithFlags(
        binary_operation,
        data_type,
        accumulator,
        value);
    let selected =
        result == value && result != accumulator;
    return (result, selected, flags);
end;

func TileProfileReductionStep(
    operation: TileReductionOperation,
    data_type: TileDataType,
    accumulator: Word, value: Word) => (Word, boolean)
begin
    let (result, selected, -) = TileReductionStepWithFlags(
        operation,
        data_type,
        accumulator,
        value);
    return (result, selected);
end;

func ExecuteTileReductionToValue(
    operation: TileReductionOperation,
    axis: TileAxis,
    destination: TileOutputValueTarget,
    source: TileIndex) => TileInfo
begin
    let source_tile = _Tiles[[source]];
    let (operation_type_valid, operation_type) =
        ResolveTileSelectedOperationType(source_tile.data_type);
    assert operation_type_valid;
    var result_tile = destination.value;
    var accumulated_flags = Zeros{5};
    let outer_count =
        if axis == TileAxis_Row then
            source_tile.valid_rows
        else
            source_tile.valid_columns;
    let inner_count =
        if axis == TileAxis_Row then
            source_tile.valid_columns
        else
            source_tile.valid_rows;

    for outer = 0 to outer_count - 1 looplimit 65536 do
        let first_row =
            if axis == TileAxis_Row then outer else 0;
        let first_column =
            if axis == TileAxis_Row then 0 else outer;
        let first_element = TileLogicalLinearIndex(
            source_tile,
            first_row as integer {0..65535},
            first_column as integer {0..65535});
        var accumulator = TileProfileReductionInitial(
            operation,
            operation_type,
            TileReadLogicalElement(source_tile, first_element));
        var selected_index: integer {0..65535} = 0;
        let identity_reduction =
            operation == TileReduction_SUM ||
            operation == TileReduction_PRODUCT;
        let first_inner =
            if identity_reduction then 0 else 1;
        let index_reduction =
            operation == TileReduction_ARGMIN ||
            operation == TileReduction_ARGMAX;

        if first_inner < inner_count then
            for inner = first_inner to inner_count - 1
                looplimit 65536 do
                let row =
                    if axis == TileAxis_Row then outer else inner;
                let column =
                    if axis == TileAxis_Row then inner else outer;
                let element = TileLogicalLinearIndex(
                    source_tile,
                    row as integer {0..65535},
                    column as integer {0..65535});
                let (next, selected, element_flags) =
                    TileReductionStepWithFlags(
                        operation,
                        operation_type,
                        accumulator,
                        TileReadLogicalElement(source_tile, element));
                accumulator = next;
                accumulated_flags =
                    accumulated_flags OR element_flags;
                // Canonicalizing a NaN does not select a new index.
                if index_reduction && selected &&
                   (!TileDataTypeIsFloating(operation_type) ||
                    !NumericValueClassIsNaN(
                        TileNumericValueClass(operation_type, next))) then
                    selected_index =
                        inner as integer {0..65535};
                end;
            end;
        end;

        let destination_row =
            if axis == TileAxis_Row then outer else 0;
        let destination_column =
            if axis == TileAxis_Row then 0 else outer;
        let destination_element = TileLogicalLinearIndex(
            result_tile,
            destination_row as integer {0..65535},
            destination_column as integer {0..65535});
        if index_reduction then
            result_tile = TileInfoWithLogicalElement(result_tile,
                destination_element, NaturalToWord(
                    selected_index as integer {0..262144}));
        else
            result_tile = TileInfoWithLogicalElement(result_tile,
                destination_element, accumulator);
        end;
    end;

    result_tile = TileWithValidRegionDefined(result_tile);
    result_tile = TileWithPadding(
        result_tile,
        CurrentBundlePadValue());
    RecordNumericStatusFlags(accumulated_flags);
    return result_tile;
end;

func ExecuteTileReduction(
    operation: TileReductionOperation,
    axis: TileAxis,
    destination: TileIndex,
    source: TileIndex)
begin
    assert TileOperandsLegal_ExecuteTileReduction(
        operation, axis, destination, source);
    let destination_target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = ExecuteTileReductionToValue(
        operation, axis, destination_target, source);
end;
