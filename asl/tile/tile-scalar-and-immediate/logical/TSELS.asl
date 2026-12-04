// PTO-INSTRUCTION: {"assembly":["TSELS <bundle operands>"],"block":["BSTART.VEC TSELS, DataType","B.DATR PadValue (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT PredicateCell, SrcTrue, mask=PE_MASK, <last>, ->DstTile<TSize> OR GPR predicate form without PredicateCell","B.IOR predicate-GPR source and optional scalar-false source","BSTOP"],"catalog_indices":[38],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"source0"},{"operand":"source1"},{"operand":"scalar0"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileSelectScalar","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":26,"legality_handler":"TileOperandsLegal_ExecuteTileSelectScalar","mode":1,"name":"TSELS","operands":[{"field":"destination0","role":"new Local numeric destination"},{"field":"source0","role":"legacy Predicate, CUBE PredicateCell, or GPR mask role"},{"field":"source1","role":"persistent Local source selected by one"},{"field":"scalar0","role":"per-participating-PE scalar selected by zero"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x03A","semantic_handler":"ExecuteTileSelectScalar","state_effects":["operand:destination0:new-local-numeric-destination","operand:source0:variant-predicate-mask-carrier","operand:source1:persistent-local-source-true","operand:scalar0:private-gpr-scalar-false","runtime:CurrentBundlePadValue:numeric-padding"]}],"classification":["tile-scalar-and-immediate","logical"],"contract":{"block_composition":["BSTART.VEC TSELS, DataType","B.DATR PadValue (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT PredicateCell, SrcTrue, mask=PE_MASK, <last>, ->DstTile<TSize> OR GPR predicate form without PredicateCell","B.IOR predicate-GPR source and optional scalar-false source","BSTOP"],"canonical_assembly":["TSELS <bundle operands>"],"defaults":["LB0 is required and supplies nonzero ValidCol. Omitted LB1 selects ValidRow=1. Omitted LB2 selects Col=ValidCol.","Omitted B.IOR supplies the selected operation DataType all-zero false scalar; explicit all-zero is distinct but supplies the same value. TSELS is a raw-carrier operation: predicate-one copies SrcTrue backing bits, predicate-zero copies the scalar's normalized low physical bits, publishes the destination with the operation DataType, does not require TileNumericEncodingValid for selected source or scalar payloads, and performs no conversion or numeric-status update.","Omitted B.DATR selects PadValue=Null. Explicit 00, 01, 10, and 11 select Zero, Max, Min, and Null."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.VEC TSELS, DataType; B.DATR PadValue (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT Predicate, SrcTrue, mask=PE_MASK, <last>, ->DstTile<TSize>; B.IOR ScalarFalseGPR, zero, zero, ->zero (optional); BSTOP"],"exceptions":["Malformed or mixed carrier schemas, unsupported type, noncanonical or undefined ExecutionMask-active predicate bytes, undefined active source data, shape/layout mismatch, insufficient destination capacity, or allocation failure rejects before effects.","TSELS copies raw carrier encodings and does not itself raise floating invalid for a selected NaN payload."],"field_contracts":{"B.DATR.PadValueOrByteId":{"ref":"PTO-FIELD-BLOCK-PADVALUE-OR-BYTEID"},"B.IOR.RegSrc0":{"ref":"PTO-FIELD-BLOCK-GPR-SELECTOR"}},"field_zero_meanings":{"B.DATR.PadValueOrByteId":"Zero padding when present; omission selects Null.","B.IOR.RegSrc0":"Architectural zero register."},"legality":["TSELS selects TEPL Mode 1 Function 26 and executes on VEC. PE_MASK=0000 is a strict no-op before GPR, predicate, source, allocation, or payload checks.","Legacy RowMajor form uses one terminating B.IOT with packed Predicate, SrcTrue, and one new destination; one B.IOR source supplies scalar-false or omission selects the operation-type zero, and the source backing is checked independently; exact backing/operation type identity is legal, while a cross-type source/backing pair requires equal width and a non-four-bit carrier.","CUBE_M16/M32 PredicateCell form uses one terminating B.IOT with a descriptor-valid PredicateCell whose ExecutionMask-active bytes are defined and canonical, independent of its basis, SrcTrue, and one new CUBE destination plus an optional scalar-false B.IOR source; omission selects the operation-type zero. The true-source backing is checked independently; exact backing/operation type identity is legal, while a cross-type source/backing pair requires equal width and a non-four-bit carrier.","CUBE_M16/M32 GPR form uses one B.IOT with SrcTrue and one new CUBE destination. One source-only B.IOR carries the complete predicate mask followed by the independent scalar-false source: two sources for one-word masks and three for U8's two-word mask. The operation type is a 32-bit or 16-bit type from the closed CUBE domain, plus U8, or FP64/S64/U64 for CUBE_M32; the true-source backing is checked independently; exact backing/operation type identity is legal, while a cross-type source/backing pair requires equal width and a non-four-bit carrier.","Legacy, PredicateCell, and GPR forms are complete and mutually exclusive. PadValueOrByteId selects padding; masked forms also use the common PredInv and Zero controls.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage.","A legal PredicateCell selector matches numeric operands in logical shape and layout independently of predicate basis."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"RowMajor or CUBE numeric result destination"},{"field":"source0","role":"legacy packed Predicate, CUBE PredicateCell, or GPR mask role"},{"field":"source1","role":"source selected by predicate one"},{"field":"scalar0","role":"independent scalar selected by predicate zero"}],"ordering":["Complete schema, dimensions, attributes, predicate-kind, source-definedness, scalar encoding, mask, capacity, and allocation preflight precedes snapshots.","Predicate bits, true-source payload, and scalar are snapshotted before destination publication."],"standalone_opcode":false,"state_effects":["Predicate bit one copies the exact SrcTrue backing encoding and bit zero copies the normalized operation-type scalar encoding.","Selection performs no rounding, saturation, canonicalization, or numeric-status update.","Selected payload, padding definedness, and destination descriptor publish atomically; rejection has no architectural effect."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-EXECUTION-COMPARISON","PTO-TILE-MODEL-EXECUTION-MASK-COMPARISON","PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS","PTO-TILE-MODEL-STATE-TYPES","PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS-VALUE"],"engine":"VEC","id":"PTO-TILE-TSELS","mnemonic":"TSELS","summary":"Select each result encoding from a Local Tile or scalar under one legacy Predicate, CUBE PredicateCell, or GPR mask carrier.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TSELS-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TSELS MUST consume exactly one mutually exclusive mask carrier, one Local
// true source, and the selected false scalar. The selected operation type MUST
// govern mask interpretation and destination DataType; the true-source backing
// DataType MUST be checked independently. Exact backing and operation-type
// identity is legal; a cross-type backing MUST be non-four-bit and equal-width
// compatible. Omitted
// B.IOR supplies the operation-type all-zero scalar; explicit scalar encoding
// is normalized under that type but selected bits are copied raw. PredicateCell
// basis MUST NOT constrain consumption; CUBE GPR geometry derives from the
// operation type. U8, S8, E4M3, and E5M2 MUST consume Low and High mask
// words in that order. Other accepted types MUST consume one word. CUBE
// physical geometry remains invariant for allowed pairs.
// Predicate one MUST copy source encoding and zero MUST copy scalar encoding.
// Complete preflight and snapshots MUST precede atomic publication.
// A PredicateCell operation selector's descriptor and shape MUST be validated
// unconditionally. Its definedness and canonical values MUST be validated only
// at ExecutionMask-active logical coordinates. A PredicateCell used as the
// ExecutionMask carrier MUST remain fully defined and canonical before capture.
// NDF-END: PTO-TSELS-CONTRACT-001
readonly func TSELSOperation() => TileOperation
begin
    return TileOperation_TSELS;
end;
pure func TSELSDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileSelectDataTypeSupported(data_type);
end;

readonly func TSELSOperandsLegal(
    destination: TileIndex,
    predicate: TileIndex,
    source_true: TileIndex,
    scalar_false: Word) => boolean
begin
    return TileOperandsLegal_ExecuteTileSelectScalar(
        destination,
        predicate,
        source_true,
        scalar_false);
end;

readonly func TSELSHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileSelectScalar;
end;

func ExecuteTSELS(
    destination: TileIndex,
    predicate: TileIndex,
    source_true: TileIndex,
    scalar_false: Word)
begin
    assert TSELSOperandsLegal(
        destination,
        predicate,
        source_true,
        scalar_false);
    ExecuteTileSelectScalar(
        destination,
        predicate,
        source_true,
        scalar_false);
end;

func ExecuteTileSelectScalarToValue(
    destination: TileOutputValueTarget, mask: TileIndex,
    source_true: TileIndex, scalar_false: Word) => TileInfo
begin
    // DOC-BEGIN: decode
    let (operation_type_valid, operation_type) =
        ResolveTileCarrierOperationType(destination.value.data_type);
    assert operation_type_valid;
    let true_tile = _Tiles[[source_true]];
    let mask_tile = _Tiles[[mask]];
    let normalized_scalar = TileRawElementValue(scalar_false, operation_type);
    // DOC-END: decode

    // DOC-BEGIN: operation
    var result = destination.value;
    for row = 0 to true_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to true_tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(true_tile,
                row as integer {0..65535}, column as integer {0..65535});
            var value = Zeros{PTO_XLEN};
            if BundleExecutionMaskActiveAt(true_tile.layout,
                   row as integer {0..65535},
                   column as integer {0..65535}) then
                var selected = FALSE;
                if TileLayoutIsCube(true_tile.layout) then
                    let mask_element = TileLogicalLinearIndex(mask_tile,
                        row as integer {0..65535},
                        column as integer {0..65535});
                    selected = TileReadLogicalElement(mask_tile,
                        mask_element)[7:0] == '00000001';
                else
                    selected = TilePredicateBitFromInfo(mask_tile,
                        row as integer {0..65535},
                        column as integer {0..65535});
                end;
                value = if selected then TileReadLogicalElement(
                    true_tile, element) else normalized_scalar;
            else
                value = BundleExecutionMaskDestinationValue(
                    true_tile.layout, row as integer {0..65535},
                    column as integer {0..65535}, Zeros{PTO_XLEN});
            end;
            result = TileInfoWithLogicalElement(result, element, value);
        end;
    end;
    result = TileWithValidRegionDefined(result);
    return TileWithPadding(result, CurrentBundlePadValue());
    // DOC-END: operation
end;

func ExecuteTileSelectScalarAs(destination: TileIndex, mask: TileIndex, source_true: TileIndex, scalar_false: Word, operation_type: TileDataType)
begin
    assert TileOperandsLegal_ExecuteTileSelectScalarAs(destination, mask, source_true, scalar_false, operation_type);
    var result = _Tiles[[destination]];
    let true_tile = _Tiles[[source_true]];
    let mask_tile = _Tiles[[mask]];
    let normalized_scalar = TileRawElementValue(
        scalar_false,
        operation_type);
    if TileLayoutIsCube(true_tile.layout) then
        for row = 0 to true_tile.valid_rows - 1 looplimit 65536 do
            for column = 0 to true_tile.valid_columns - 1 looplimit 65536 do
                let source_element = TileLogicalLinearIndex(true_tile,
                    row as integer {0..65535}, column as integer {0..65535});
                let destination_element = TileLogicalLinearIndex(result,
                    row as integer {0..65535}, column as integer {0..65535});
                var value = Zeros{PTO_XLEN};
                if BundleExecutionMaskActiveAt(
                       true_tile.layout, row as integer {0..65535},
                       column as integer {0..65535}) then
                    let predicate_element = TileLogicalLinearIndex(mask_tile,
                        row as integer {0..65535}, column as integer {0..65535});
                    if TileReadLogicalElement(mask_tile, predicate_element)[7:0] ==
                       '00000001' then
                        value = TileReadLogicalElement(true_tile, source_element);
                    else
                        value = normalized_scalar;
                    end;
                else
                    value = BundleExecutionMaskDestinationValue(
                        true_tile.layout, row as integer {0..65535},
                        column as integer {0..65535}, Zeros{PTO_XLEN});
                end;
                result = TileInfoWithLogicalElement(
                    result, destination_element, value);
            end;
        end;
        result = TileWithValidRegionDefined(result);
        result = TileWithPadding(result, CurrentBundlePadValue());
        _Tiles[[destination]] = result;
        return;
    end;
    for row = 0 to true_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to true_tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(true_tile,
                row as integer {0..65535}, column as integer {0..65535});
            if TilePredicateBitFromInfo(
                mask_tile,
                row as integer {0..65535},
                column as integer {0..65535}) then
                result = TileInfoWithLogicalElement(result, element,
                    TileReadLogicalElement(true_tile, element));
            else
                result = TileInfoWithLogicalElement(
                    result, element, normalized_scalar);
            end;
        end;
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, CurrentBundlePadValue());
    _Tiles[[destination]] = result;
end;

func ExecuteTileSelectScalar(destination: TileIndex, mask: TileIndex, source_true: TileIndex, scalar_false: Word)
begin
    let (operation_type_valid, operation_type) = ResolveTileCarrierOperationType(_Tiles[[destination]].data_type);
    assert operation_type_valid;
    ExecuteTileSelectScalarAs(destination, mask, source_true, scalar_false, operation_type);
end;

func ExecuteTileSelectScalarCUBEGPRAsToValue(
    destination: TileOutputValueTarget,
    mask_low: Word, mask_high: Word,
    source_true: TileIndex, scalar_false: Word,
    operation_type: TileDataType) => TileInfo
begin
    assert TileOperandsLegal_ExecuteTileSelectScalarCUBEGPRAsToValue(
        destination, source_true, scalar_false, operation_type);
    return TileSelectScalarCUBEGPRAsValue(destination.value, mask_low,
        mask_high, source_true, scalar_false, operation_type);
end;

func ExecuteTileSelectScalarCUBEGPRAs(
    destination: TileIndex, mask_low: Word, mask_high: Word,
    source_true: TileIndex, scalar_false: Word,
    operation_type: TileDataType)
begin
    assert TileOperandsLegal_ExecuteTileSelectScalarCUBEGPRAs(
        destination, source_true, scalar_false, operation_type);
    _Tiles[[destination]] = TileSelectScalarCUBEGPRAsValue(
        _Tiles[[destination]], mask_low, mask_high, source_true,
        scalar_false, operation_type);
end;

func ExecuteTileSelectScalarCUBEGPR(destination: TileIndex, mask_low: Word,
                                    mask_high: Word, source_true: TileIndex,
                                    scalar_false: Word)
begin
    let (operation_type_valid, operation_type) =
        ResolveTileCarrierOperationType(_Tiles[[destination]].data_type);
    assert operation_type_valid;
    ExecuteTileSelectScalarCUBEGPRAs(
        destination, mask_low, mask_high, source_true, scalar_false,
        operation_type);
end;
