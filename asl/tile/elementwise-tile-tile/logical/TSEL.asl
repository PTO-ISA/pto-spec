// PTO-INSTRUCTION: {"assembly":["TSEL <bundle operands>"],"block":["BSTART.VEC TSEL, DataType","B.DATR PadValue (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT PredicateCell, SrcTrue, mask=PE_MASK, <last>, ->DstTile<TSize> OR GPR predicate form without PredicateCell","B.IOT SrcFalse, <last>, ->DstTile<TSize> (CellReg form only)","B.IOR predicate-GPR source (GPR form only)","BSTOP"],"catalog_indices":[22],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"source0"},{"operand":"source1"},{"operand":"source2"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileSelect","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":26,"legality_handler":"TileOperandsLegal_ExecuteTileSelect","mode":0,"name":"TSEL","operands":[{"field":"destination0","role":"numeric destination"},{"field":"source0","role":"legacy Predicate, CUBE PredicateCell, or first GPR-mask role"},{"field":"source1","role":"source-true"},{"field":"source2","role":"source-false"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x01A","semantic_handler":"ExecuteTileSelect","state_effects":["operand:destination0:numeric-destination","operand:source0:variant-predicate-mask-carrier","operand:source1:persistent-source-true","operand:source2:persistent-source-false","runtime:CurrentBundlePadValue:numeric-padding"]}],"classification":["elementwise-tile-tile","logical"],"contract":{"block_composition":["BSTART.VEC TSEL, DataType","B.DATR PadValue (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT PredicateCell, SrcTrue, mask=PE_MASK, <last>, ->DstTile<TSize> OR GPR predicate form without PredicateCell","B.IOT SrcFalse, <last>, ->DstTile<TSize> (CellReg form only)","B.IOR predicate-GPR source (GPR form only)","BSTOP"],"canonical_assembly":["TSEL <bundle operands>"],"defaults":["LB0 is required and supplies nonzero ValidCol. Omitted LB1 selects ValidRow=1. Omitted LB2 selects Col=ValidCol; every present dimension must be nonzero.","Omitted B.DATR selects PadValue=Null. Explicit PadValue 00, 01, 10, and 11 select Zero, Max, Min, and Null.","A zero predicate bit selects SrcFalse and a one predicate bit selects SrcTrue. TSEL is a raw-carrier operation: it copies the chosen source backing bits, publishes the destination with the selected operation DataType, does not require TileNumericEncodingValid for selected payloads, and performs no conversion or numeric-status update."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.VEC TSEL, U8; B.DATR PadValue (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT Predicate, SrcTrue, mask=PE_MASK; B.IOT SrcFalse, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP"],"exceptions":["Malformed or mixed carrier schemas, missing dimensions, unsupported DataType, noncanonical or undefined ExecutionMask-active predicate bytes, undefined active source data, shape/layout mismatch, insufficient destination capacity, or allocation failure rejects before effects.","TSEL is a raw-carrier select and does not raise floating invalid solely because a selected source payload encodes NaN."],"field_contracts":{},"field_zero_meanings":{"B.DATR.PadValueOrByteId":"Zero numeric padding when B.DATR is present; omission selects Null."},"legality":["TSEL selects VEC Mode 0 Function 26. PE_MASK=0000 is a strict no-op before GPR, predicate, source, allocation, or payload checks.","Legacy RowMajor form uses two ordered B.IOT records: packed Predicate plus SrcTrue, then SrcFalse plus one new destination; B.IOR is absent, each source backing is checked independently; exact backing/operation type identity is legal, while cross-type source/backing pairs require equal width and non-four-bit carriers, and selected bits are copied raw.","CUBE_M16/M32 PredicateCell form uses the same two-record Tile structure with a descriptor-valid PredicateCell whose ExecutionMask-active bytes are defined and canonical, independent of its basis, while valid shape and layout match the numeric sources. Each source backing is checked independently; exact backing/operation type identity is legal, while cross-type source/backing pairs require equal width and non-four-bit carriers; B.IOR is absent.","CUBE_M16/M32 GPR form uses one B.IOT with SrcTrue, SrcFalse, and one new CUBE destination plus one source-only B.IOR carrying the complete mask. The operation type is a 32-bit or 16-bit type from the closed CUBE domain, plus U8, or FP64/S64/U64 for CUBE_M32; each source backing is checked independently; exact backing/operation type identity is legal, while cross-type source/backing pairs require equal width and non-four-bit carriers; U8 consumes two mask GPRs and other accepted types consume one.","Legacy, PredicateCell, and GPR forms are complete and mutually exclusive. PadValueOrByteId selects padding; masked forms also use the common PredInv and Zero controls.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage.","A legal PredicateCell selector matches numeric operands in logical shape and layout independently of predicate basis."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"RowMajor or CUBE numeric result destination"},{"field":"source0","role":"legacy packed Predicate, CUBE PredicateCell, or first GPR-mask role"},{"field":"source1","role":"source selected by predicate one"},{"field":"source2","role":"source selected by predicate zero"}],"ordering":["Complete schema, field, type, geometry, layout, definedness, predicate-kind, mask, and destination-capacity preflight precedes all source snapshots and allocation.","Predicate bits and both data payloads are snapshotted before the first destination write, so equal sources and source/destination aliases observe read-old values."],"standalone_opcode":false,"state_effects":["For each logical element, read the selected carrier predicate and copy the exact SrcTrue encoding when one or SrcFalse encoding when zero.","Perform no rounding, saturation, canonicalization, arithmetic, or floating-status update.","Publish selected payload, padding definedness, and destination descriptor atomically. Rejection has no architectural effect and all three sources persist."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-EXECUTION-COMPARISON","PTO-TILE-MODEL-EXECUTION-MASK-COMPARISON","PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS","PTO-TILE-MODEL-STATE-TYPES","PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS-VALUE"],"engine":"VEC","id":"PTO-TILE-TSEL","mnemonic":"TSEL","summary":"Select exact element encodings under one legacy Predicate, CUBE PredicateCell, or GPR mask carrier.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TSEL-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TSEL MUST consume exactly one mutually exclusive mask carrier. The selected
// operation type MUST independently govern compare-carrier interpretation and
// destination DataType; each source backing DataType MUST be checked
// independently. Exact backing and operation-type identity is legal; a
// cross-type backing MUST be non-four-bit and equal-width compatible with that
// type. RowMajor and CUBE
// source encodings MUST be copied raw without numeric payload validation.
// CUBE PredicateCell selector basis MUST NOT constrain consumption; CUBE GPR
// geometry derives from the operation type. U8, S8, E4M3, and E5M2 MUST
// consume Low and High mask words in that order. Other accepted types MUST
// consume one word. Physical geometry remains unchanged for allowed
// same-width pairs. Complete preflight and all source snapshots MUST precede
// atomic selected-encoding, padding, and destination-descriptor publication.
// A PredicateCell operation selector's descriptor and shape MUST be validated
// unconditionally. Its definedness and canonical values MUST be validated only
// at ExecutionMask-active logical coordinates. A PredicateCell used as the
// ExecutionMask carrier MUST remain fully defined and canonical before capture.
// NDF-END: PTO-TSEL-CONTRACT-001
readonly func TSELOperation() => TileOperation
begin
    return TileOperation_TSEL;
end;
pure func TSELDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileSelectDataTypeSupported(data_type);
end;

readonly func TSELOperandsLegal(
    destination: TileIndex,
    predicate: TileIndex,
    source_true: TileIndex,
    source_false: TileIndex) => boolean
begin
    return TileOperandsLegal_ExecuteTileSelect(
        destination,
        predicate,
        source_true,
        source_false);
end;

readonly func TSELHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileSelect;
end;

func ExecuteTSEL(
    destination: TileIndex,
    predicate: TileIndex,
    source_true: TileIndex,
    source_false: TileIndex)
begin
    assert TSELOperandsLegal(
        destination,
        predicate,
        source_true,
        source_false);
    ExecuteTileSelect(
        destination,
        predicate,
        source_true,
        source_false);
end;

func ExecuteTileSelectToValue(
    destination: TileOutputValueTarget, mask: TileIndex,
    source_true: TileIndex, source_false: TileIndex) => TileInfo
begin
    // DOC-BEGIN: decode
    let (operation_type_valid, operation_type) =
        ResolveTileCarrierOperationType(destination.value.data_type);
    assert operation_type_valid;
    let true_tile = _Tiles[[source_true]];
    let false_tile = _Tiles[[source_false]];
    let mask_tile = _Tiles[[mask]];
    // DOC-END: decode

    // DOC-BEGIN: operation
    var result = destination.value;
    if TileLayoutIsCube(true_tile.layout) then
        for row = 0 to true_tile.valid_rows - 1 looplimit 65536 do
            for column = 0 to true_tile.valid_columns - 1 looplimit 65536 do
                let source_element = TileLogicalLinearIndex(true_tile,
                    row as integer {0..65535}, column as integer {0..65535});
                let destination_element = TileLogicalLinearIndex(result,
                    row as integer {0..65535}, column as integer {0..65535});
                var value = Zeros{PTO_XLEN};
                if BundleExecutionMaskActiveAt(true_tile.layout,
                       row as integer {0..65535},
                       column as integer {0..65535}) then
                    let predicate_element = TileLogicalLinearIndex(mask_tile,
                        row as integer {0..65535},
                        column as integer {0..65535});
                    value = if TileReadLogicalElement(
                        mask_tile, predicate_element)[7:0] == '00000001' then
                        TileReadLogicalElement(true_tile, source_element)
                        else TileReadLogicalElement(false_tile, source_element);
                else
                    value = BundleExecutionMaskDestinationValue(
                        true_tile.layout, row as integer {0..65535},
                        column as integer {0..65535}, Zeros{PTO_XLEN});
                end;
                result = TileInfoWithLogicalElement(
                    result, destination_element, value);
            end;
        end;
    else
        for row = 0 to true_tile.valid_rows - 1 looplimit 65536 do
            for column = 0 to true_tile.valid_columns - 1 looplimit 65536 do
                let element = TileLogicalLinearIndex(true_tile,
                    row as integer {0..65535}, column as integer {0..65535});
                let value = if TilePredicateBitFromInfo(mask_tile,
                    row as integer {0..65535}, column as integer {0..65535}) then
                    TileReadLogicalElement(true_tile, element)
                    else TileReadLogicalElement(false_tile, element);
                result = TileInfoWithLogicalElement(result, element, value);
            end;
        end;
    end;
    result = TileWithValidRegionDefined(result);
    return TileWithPadding(result, CurrentBundlePadValue());
    // DOC-END: operation
end;

func ExecuteTileSelectAs(destination: TileIndex, mask: TileIndex, source_true: TileIndex, source_false: TileIndex, operation_type: TileDataType)
begin
    assert TileOperandsLegal_ExecuteTileSelectAs(destination, mask, source_true, source_false, operation_type);
    let true_tile = _Tiles[[source_true]];
    let false_tile = _Tiles[[source_false]];
    let mask_tile = _Tiles[[mask]];
    var result = _Tiles[[destination]];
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
                        value = TileReadLogicalElement(false_tile, source_element);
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
                result = TileInfoWithLogicalElement(result, element,
                    TileReadLogicalElement(false_tile, element));
            end;
        end;
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, CurrentBundlePadValue());
    _Tiles[[destination]] = result;
end;

func ExecuteTileSelect(destination: TileIndex, mask: TileIndex, source_true: TileIndex, source_false: TileIndex)
begin
    let (operation_type_valid, operation_type) = ResolveTileCarrierOperationType(_Tiles[[destination]].data_type);
    assert operation_type_valid;
    ExecuteTileSelectAs(destination, mask, source_true, source_false, operation_type);
end;

func ExecuteTileSelectCUBEGPRAsToValue(
    destination: TileOutputValueTarget,
    mask_low: Word, mask_high: Word,
    source_true: TileIndex, source_false: TileIndex,
    operation_type: TileDataType) => TileInfo
begin
    assert TileOperandsLegal_ExecuteTileSelectCUBEGPRAsToValue(
        destination, source_true, source_false, operation_type);
    return TileSelectCUBEGPRAsValue(destination.value, mask_low, mask_high,
        source_true, source_false, operation_type);
end;

func ExecuteTileSelectCUBEGPRAs(destination: TileIndex, mask_low: Word,
                                mask_high: Word, source_true: TileIndex,
                                source_false: TileIndex,
                                operation_type: TileDataType)
begin
    assert TileOperandsLegal_ExecuteTileSelectCUBEGPRAs(
        destination, source_true, source_false, operation_type);
    _Tiles[[destination]] = TileSelectCUBEGPRAsValue(
        _Tiles[[destination]], mask_low, mask_high, source_true,
        source_false, operation_type);
end;

func ExecuteTileSelectCUBEGPR(destination: TileIndex, mask_low: Word,
                              mask_high: Word, source_true: TileIndex,
                              source_false: TileIndex)
begin
    let (operation_type_valid, operation_type) =
        ResolveTileCarrierOperationType(_Tiles[[destination]].data_type);
    assert operation_type_valid;
    ExecuteTileSelectCUBEGPRAs(
        destination, mask_low, mask_high, source_true, source_false,
        operation_type);
end;
