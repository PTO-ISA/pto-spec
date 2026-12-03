// PTO-INSTRUCTION: {"assembly":["TAND <bundle operands>"],"block":["BSTART.VEC TAND, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"catalog_indices":[5],"catalog_records":[{"arguments":[{"constant":"TileBinary_AND"},{"operand":"destination0"},{"operand":"source0"},{"operand":"source1"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileBinary","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":6,"legality_handler":"TileOperandsLegal_ExecuteTileBinary","mode":0,"name":"TAND","operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source-left"},{"field":"source1","role":"source-right"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x006","semantic_handler":"ExecuteTileBinary","state_effects":["operand:destination0:destination","operand:source0:source-left","operand:source1:source-right"]}],"classification":["elementwise-tile-tile","logical"],"contract":{"block_composition":["BSTART.VEC TAND, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"canonical_assembly":["TAND <bundle operands>"],"defaults":["LB0 is required and supplies nonzero ValidCol; omitted LB1 defaults ValidRow to one and omitted LB2 defaults Col to ValidCol.","Omitted B.DATR selects PadValue=Null; explicit 00, 01, 10, and 11 select Zero, Max, Min, and Null.","Physical Rows derive from TSize, Col, and DataType; Rows and Col are powers of two and contain ValidRow x ValidCol."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.VEC TAND, U8; B.DIM LB0=ValidCol; B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP"],"exceptions":["Malformed bindings, missing or zero dimensions, undefined or mismatched sources, an unsupported layout, an unsupported DataType, or invalid destination capacity rejects before publication.","Explicit nondefault CMode, Sat, Canonicalize, secondary DataType, RMode, is illegal before source snapshots or destination allocation."],"field_contracts":{},"field_zero_meanings":{},"legality":["TAND is selected by TEPL carrier Mode 0 Function 6 and has no standalone opcode.","In the ordinary unmasked form one terminating Local B.IOT binds two ordered sources and the destination, with no B.IOR or B.IOS. Masked forms also bind the selected ExecutionMask carrier under the execution-mask schema.","DataType is exactly S64, S32, S16, S8, U64, U32, U16, or U8; packed and floating formats reject before effects.","B.DATR permits PadValueOrByteId and Layout; omitted Layout selects RowMajor, while an explicit Layout selects the operation Local layout; After fixed command checks, PE_MASK=0000 skips operand reads and allocation.","The selected DataType is the operation interpretation and the newly allocated destination backing DataType. Each ordinary source backing DataType may differ only when it is a non-packed type with the same element width; numeric source encodings are validated under the selected DataType, while raw logical and shift operations consume carrier bits.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage.","For U8 Local CUBE_M16/M32, PredicateCell operands are admitted; two PredicateCells select a U8-basis PredicateCell result and a mixed pair selects Numeric U8. Every active predicate byte must be defined and canonical."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"Local result destination"},{"field":"source0","role":"ordered left Local source"},{"field":"source1","role":"ordered right Local source"}],"ordering":["Both source payloads are snapshotted after complete preflight and before the first destination write."],"standalone_opcode":false,"state_effects":["Apply element-width bitwise AND to corresponding valid source elements; signedness does not change the bit operation and carrier bits above the selected width are zero.","Either source may alias the destination with read-old/write-new behavior, and both sources may name the same Tile.","Publish the complete valid result and selected physical padding definedness as one destination commit; rejection leaves descriptors, payloads, and allocation state unchanged.","PredicateCell results use predicate padding and the existing ExecutionMask ZERO/MERGE behavior."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-EXECUTION-ELEMENTWISE","PTO-TILE-MODEL-LEGALITY-OPERAND-SCHEMA"],"engine":"VEC","id":"PTO-TILE-TAND","mnemonic":"TAND","summary":"Compute the bitwise AND of corresponding integer elements.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TAND-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TAND MUST select VEC Mode 0 Function 6 and MUST compute the bitwise AND of
// corresponding integer elements. It MUST accept only S64/S32/S16/S8 and
// U64/U32/U16/U8. PadValue, shape defaults, source snapshots, and atomic
// destination publication MUST follow the closed Local binary Tile contract.
// The selected DataType MUST be the operation interpretation and new destination
// backing type. An ordinary source backing type MAY differ only for a same-width
// non-packed carrier; numeric validation MUST use the selected DataType.
// Omitted B.DATR or Layout=NORM MUST select RowMajor; Layout 29 MUST select CUBE_M32 and Layout 31 MUST select CUBE_M16. All numeric Local operands MUST use the selected layout; CUBE_N8, Shared and mixed layouts remain illegal.
// Local CUBE_M16/M32 U8 admits PredicateCell sources. Two PredicateCell
// sources produce a U8-basis PredicateCell; mixed sources produce Numeric U8.
// Every read active predicate byte MUST be defined and canonical. ZERO/MERGE
// and predicate padding MUST follow the existing ExecutionMask and writer rules.
// NDF-END: PTO-TAND-CONTRACT-001
readonly func TANDOperation() => TileOperation
begin
    return TileOperation_TAND;
end;
pure func TANDDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileVecScalarIntegerDataTypeSupported(data_type);
end;

readonly func TANDOperandsLegal(
    destination: TileIndex,
    source_left: TileIndex,
    source_right: TileIndex) => boolean
begin
    return TileOperandsLegal_ExecuteTileBinary(
        TileBinary_AND,
        destination,
        source_left,
        source_right);
end;

readonly func TANDHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileBinary;
end;

func ExecuteTANDToValue(target: TileOutputValueTarget,
    source_left: TileIndex, source_right: TileIndex) => TileInfo
begin
    // DOC-BEGIN: decode
    // Shared dispatch has checked the closed bundle and prepared the target.
    let left = _Tiles[[source_left]];
    let right = _Tiles[[source_right]];
    let destination = target.value;
    AssertTileBinaryValueOperands(TileBinary_AND, destination, left, right);
    let data_type = destination.data_type;
    let rows = left.valid_rows;
    let columns = left.valid_columns;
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
                value = TileRawElementValue(left_value AND right_value, data_type);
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

func ExecuteTAND(destination: TileIndex,
    source_left: TileIndex, source_right: TileIndex)
begin
    assert TANDOperandsLegal(destination, source_left, source_right);
    let target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = ExecuteTANDToValue(target, source_left, source_right);
end;
