// PTO-INSTRUCTION: {"assembly":["TSUB <bundle operands>"],"block":["BSTART.VEC TSUB, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"catalog_indices":[1],"catalog_records":[{"arguments":[{"constant":"TileBinary_SUB"},{"operand":"destination0"},{"operand":"source0"},{"operand":"source1"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileBinary","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":1,"legality_handler":"TileOperandsLegal_ExecuteTileBinary","mode":0,"name":"TSUB","operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source-left"},{"field":"source1","role":"source-right"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x001","semantic_handler":"ExecuteTileBinary","state_effects":["operand:destination0:destination","operand:source0:source-left","operand:source1:source-right"]}],"classification":["elementwise-tile-tile","arithmetic"],"contract":{"block_composition":["BSTART.VEC TSUB, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"canonical_assembly":["TSUB <bundle operands>"],"defaults":["LB0 is required and supplies nonzero ValidCol; omitted LB1 defaults ValidRow to one and omitted LB2 defaults Col to ValidCol.","Omitted B.DATR selects PadValue=Null; explicit 00, 01, 10, and 11 select Zero, Max, Min, and Null."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.VEC TSUB, U64; B.DIM LB0=ValidCol; B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP"],"exceptions":["Malformed bindings, missing or zero dimensions, undefined or mismatched sources, unsupported DataType, or invalid destination capacity raises Fault_TileLegality before effects."],"field_contracts":{},"field_zero_meanings":{},"legality":["TSUB is BSTART.VEC Mode 0 Function 1 and has no standalone opcode.","Exactly one terminating Local B.IOT supplies two ordered Local sources and one new Local destination; B.IOR and B.IOS are illegal.","DataType is one of FP64, S64, U64, S32, U32, FP32, S16, U16, FP16, BF16, S8, or U8.","Only B.DATR PadValueOrByteId is applicable.","The selected DataType is the operation interpretation and the newly allocated destination backing DataType. Each ordinary source backing DataType may differ only when it is a non-packed type with the same element width; numeric source encodings are validated under the selected DataType, while raw logical and shift operations consume carrier bits.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"new Local destination"},{"field":"source0","role":"minuend"},{"field":"source1","role":"subtrahend"}],"ordering":["Both sources are snapshotted before destination writes."],"standalone_opcode":false,"state_effects":["Publish source-left minus source-right for each valid coordinate after complete preflight.","Pad the remaining physical region using the selected PadValue; Null padding is undefined."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-EXECUTION-ELEMENTWISE","PTO-TILE-MODEL-LEGALITY-OPERAND-SCHEMA","PTO-TILE-MODEL-NUMERIC-FORMATS"],"engine":"VEC","id":"PTO-TILE-TSUB","mnemonic":"TSUB","summary":"Subtract corresponding right-source elements from left-source elements.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TSUB-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TSUB MUST select VEC Mode 0 Function 1 and MUST subtract the ordered
// right Local source from the ordered left Local source. The closed binary
// Tile schema, shape defaults, arithmetic DataType set, PadValue behavior,
// complete preflight, source snapshot, and atomic destination publication
// MUST match the TADD family contract. Rejection MUST precede all effects.
// Floating subtraction MUST negate the effective right operand sign before
// applying IEEE-754 exact-zero sign selection. Equal effective signs MUST be
// preserved; opposite-sign exact cancellation MUST produce negative zero only
// for roundTowardNegative and positive zero for every other accepted rounding
// mode. Exact-zero subtraction MUST set no numeric exception flag; a format
// without negative zero MUST retain its representable zero.
// The selected DataType MUST be the operation interpretation and new destination
// backing type. An ordinary source backing type MAY differ only for a same-width
// non-packed carrier; numeric validation MUST use the selected DataType.
// Omitted B.DATR or Layout=NORM MUST select RowMajor; Layout 29 MUST select CUBE_M32 and Layout 31 MUST select CUBE_M16. All numeric Local operands MUST use the selected layout; CUBE_N8, Shared and mixed layouts remain illegal.
// NDF-END: PTO-TSUB-CONTRACT-001
readonly func TSUBOperation() => TileOperation
begin
    return TileOperation_TSUB;
end;
pure func TSUBDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileVecArithmeticDataTypeSupported(data_type);
end;

readonly func TSUBOperandsLegal(
    destination: TileIndex,
    source_left: TileIndex,
    source_right: TileIndex) => boolean
begin
    return TileOperandsLegal_ExecuteTileBinary(
        TileBinary_SUB,
        destination,
        source_left,
        source_right);
end;

readonly func TSUBHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileBinary;
end;

func ExecuteTSUBToValue(target: TileOutputValueTarget,
    source_left: TileIndex, source_right: TileIndex) => TileInfo
begin
    // DOC-BEGIN: decode
    // Shared dispatch has checked the closed bundle and prepared the target.
    let left = _Tiles[[source_left]];
    let right = _Tiles[[source_right]];
    let destination = target.value;
    AssertTileBinaryValueOperands(TileBinary_SUB, destination, left, right);
    let data_type = destination.data_type;
    let rows = left.valid_rows;
    let columns = left.valid_columns;
    let rounding = DefaultNumericExecutionControl().rounding_mode;
    // DOC-END: decode

    // DOC-BEGIN: operation
    var result = destination;
    for row = 0 to rows - 1 looplimit 65536 do
        for column = 0 to columns - 1 looplimit 65536 do
            let r = row as integer {0..65535};
            let c = column as integer {0..65535};
            let left_element = TileLogicalLinearIndex(left, r, c);
            let right_element = TileLogicalLinearIndex(right, r, c);
            let element = TileLogicalLinearIndex(result, r, c);
            var value: Word;
            if BundleExecutionMaskActiveAt(left.layout, r, c) then
                let left_value = TileReadLogicalElement(left, left_element);
                let right_value = TileReadLogicalElement(right, right_element);
                if TileDataTypeIsInteger(data_type) then
                    let x = TileIntegerOperandValue(left_value, data_type);
                    let y = TileIntegerOperandValue(right_value, data_type);
                    value = NormalizeTileInteger(x - y, data_type);
                else
                    // This binary execution path publishes the rounded value.
                    let (rounded, -) = ScalarFPBinaryProfile(
                        FloatingBinary_SUB, rounding, TileDataTypeToEncoding(data_type),
                        left_value, right_value);
                    value = rounded;
                end;
            else
                value = BundleExecutionMaskDestinationValue(left.layout, r, c, Zeros{PTO_XLEN});
            end;
            result = TileInfoWithLogicalElement(result, element, value);
        end;
    end;
    result = TileWithValidRegionDefined(result);
    let pad = CurrentBundlePadValue();
    return if result.storage_kind == TileStorage_PredicateCell then
        PredicateCellWithPadding(result, pad) else TileWithPadding(result, pad);
    // DOC-END: operation
end;

func ExecuteTSUB(destination: TileIndex,
    source_left: TileIndex, source_right: TileIndex)
begin
    assert TSUBOperandsLegal(destination, source_left, source_right);
    let target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = ExecuteTSUBToValue(target, source_left, source_right);
end;
