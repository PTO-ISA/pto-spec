// PTO-INSTRUCTION: {"assembly":["TRELU <bundle operands>"],"block":["BSTART.VEC TRELU, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT Src, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"catalog_indices":[21],"catalog_records":[{"arguments":[{"constant":"TileUnary_RELU"},{"operand":"destination0"},{"operand":"source0"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileUnary","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":23,"legality_handler":"TileOperandsLegal_ExecuteTileUnary","mode":0,"name":"TRELU","operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x017","semantic_handler":"ExecuteTileUnary","state_effects":["operand:destination0:destination","operand:source0:source"]}],"classification":["elementwise-tile-tile","logical"],"contract":{"block_composition":["BSTART.VEC TRELU, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT Src, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"canonical_assembly":["TRELU <bundle operands>"],"defaults":["LB0 is required and supplies nonzero ValidCol; omitted LB1 defaults ValidRow to one and omitted LB2 defaults Col to ValidCol.","Omitted B.DATR selects PadValue=Null; explicit 00, 01, 10, and 11 select Zero, Max, Min, and Null.","Signed negative integers become zero and unsigned integers are unchanged. Floating negative finite values, negative infinity, and both signed zeros become positive zero; positive values and positive infinity are preserved; NaNs become the profile quiet NaN and signaling NaN reports invalid."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.VEC TRELU, U64; B.DIM LB0=ValidCol; B.IOT Src, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP"],"exceptions":["Malformed bindings, missing or zero dimensions, undefined or mismatched source state, unsupported DataType, non-selected layout, or invalid floating source encoding raises Fault_TileLegality before effects; an unrepresentable destination shape or insufficient TSize capacity raises Fault_TileAllocation before allocation.","For TRELU, a signaling NaN publishes the profile quiet NaN and records the selected numeric-profile invalid condition only after complete legality preflight."],"field_contracts":{},"field_zero_meanings":{},"legality":["TRELU is BSTART.VEC Mode 0 Function 23 and has no standalone opcode.","Exactly one terminating Local B.IOT supplies one Local source and one new Local destination; B.IOR and B.IOS are illegal.","DataType is one of FP64, S64, U64, FP16, BF16, FP32, or S32.","Source and destination match physical shape, valid shape, selected layout, DataType, and PE_MASK; the source valid region is fully defined.","B.DATR permits PadValueOrByteId and Layout; omitted Layout selects RowMajor, while an explicit Layout selects the operation Local layout; nondefault CMode, Sat, Canonicalize, secondary DataType, RMode, is illegal.","Floating source encodings invalid for the selected DataType reject before allocation or destination effects; PE_MASK zero is a strict no-op.","The selected DataType is the operation interpretation and the newly allocated destination backing DataType. Each ordinary source backing DataType may differ only when it is a non-packed type with the same element width; numeric source encodings are validated under the selected DataType, while raw logical and shift operations consume carrier bits.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"new Local destination"},{"field":"source0","role":"rectifier source"}],"ordering":["The source payload is snapshotted after complete schema, dimension, DataType, layout, definedness, encoding, mask, and destination-capacity preflight and before destination writes.","Source-to-destination aliasing therefore observes the complete pre-operation source payload."],"standalone_opcode":false,"state_effects":["For every valid coordinate, apply the same-type integer or floating rectifier selected by DataType.","Publish the complete valid result and selected physical padding atomically; rejection has no architectural effect."]},"depends_on":["PTO-TILE-MODEL-EXECUTION-UNARY","PTO-TILE-MODEL-LEGALITY-OPERAND-SCHEMA"],"engine":"VEC","id":"PTO-TILE-TRELU","mnemonic":"TRELU","summary":"Same-type elementwise rectifier over one Local Tile source.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TRELU-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TRELU MUST select VEC Mode 0 Function 23 and MUST compute a same-type
// rectifier over one ordered Local source. Integer signedness, floating NaN
// and invalid status, supported types, closed unary schema, PadValue,
// complete preflight, source snapshot, and atomic publication MUST follow
// ADR-0080 and NDF clause PTO-TRELU-CONTRACT-001. Rejection MUST precede all
// architectural effects.
// The selected DataType MUST be the operation interpretation and new destination
// backing type. An ordinary source backing type MAY differ only for a same-width
// non-packed carrier; numeric validation MUST use the selected DataType.
// Omitted B.DATR or Layout=NORM MUST select RowMajor; Layout 29 MUST select CUBE_M32 and Layout 31 MUST select CUBE_M16. All numeric Local operands MUST use the selected layout; CUBE_N8, Shared and mixed layouts remain illegal.
// NDF-END: PTO-TRELU-CONTRACT-001
readonly func TRELUOperation() => TileOperation
begin
    return TileOperation_TRELU;
end;
pure func TRELUDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileTReluDataTypeSupported(data_type);
end;

readonly func TRELUOperandsLegal(
    destination: TileIndex,
    source: TileIndex) => boolean
begin
    return TileOperandsLegal_ExecuteTileUnary(
        TileUnary_RELU,
        destination,
        source);
end;

pure func TRELUValue(
    data_type: TileDataType,
    source: Word) => (Word, boolean)
begin
    return TileFixedUnaryValue(
        TileUnary_RELU,
        data_type,
        source);
end;

readonly func TRELUHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileUnary;
end;

func ExecuteTRELUToValue(target: TileOutputValueTarget, source: TileIndex)
    => TileInfo
begin
    // DOC-BEGIN: decode
    // Shared dispatch has checked the closed bundle and prepared the target.
    let input = _Tiles[[source]];
    let destination = target.value;
    let data_type = destination.data_type;
    assert input.allocated;
    assert TileCarrierWidthCompatible(input.data_type, data_type);
    let rows = input.valid_rows;
    let columns = input.valid_columns;
    // DOC-END: decode

    // DOC-BEGIN: operation
    var result = destination;
    var flags = Zeros{5};
    for row = 0 to rows - 1 looplimit 65536 do
        for column = 0 to columns - 1 looplimit 65536 do
            let r = row as integer {0..65535};
            let c = column as integer {0..65535};
            let element = TileLogicalLinearIndex(input, r, c);
            if BundleExecutionMaskActiveAt(input.layout, r, c) then
                let x = TileReadLogicalElement(input, element);
                let (value, invalid) = TileFixedUnaryValue(TileUnary_RELU, data_type, x);
                result = TileInfoWithLogicalElement(result, element, value);
                if invalid then flags = flags OR (Zeros{5} + 1); end;
            else
                let value = BundleExecutionMaskDestinationValue(input.layout, r, c, Zeros{PTO_XLEN});
                result = TileInfoWithLogicalElement(result, element, value);
            end;
        end;
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, CurrentBundlePadValue());
    ScalarFPRecordFlags(flags);
    return result;
    // DOC-END: operation
end;

func ExecuteTRELU(destination: TileIndex, source: TileIndex)
begin
    assert TRELUOperandsLegal(destination, source);
    let target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = ExecuteTRELUToValue(target, source);
end;
