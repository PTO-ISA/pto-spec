// PTO-INSTRUCTION: {"assembly":["TROWARGMIN <bundle operands>"],"block":["BSTART.SFU TROWARGMIN, DataType","B.DATR Layout, PadValue (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"catalog_indices":[53],"catalog_records":[{"arguments":[{"constant":"TileReduction_ARGMIN"},{"constant":"TileAxis_Row"},{"operand":"destination0"},{"operand":"source0"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["Layout","PadValueOrByteId"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileReduction","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":13,"legality_handler":"TileOperandsLegal_ExecuteTileReduction","mode":2,"name":"TROWARGMIN","operands":[{"field":"destination0","role":"new Local U32 index destination"},{"field":"source0","role":"persistent Local numeric source"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x04D","semantic_handler":"ExecuteTileReduction","state_effects":["operand:destination0:new-local-u32-index-destination","operand:source0:persistent-local-numeric-source","runtime:CurrentBundlePadValue:numeric-padding"]}],"classification":["reduce-and-expand","row-reduction"],"contract":{"block_composition":["BSTART.SFU TROWARGMIN, DataType","B.DATR Layout, PadValue (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"canonical_assembly":["TROWARGMIN <bundle operands>"],"defaults":["LB0 is required and supplies nonzero ValidCol. Omitted LB1 selects ValidRow=1. Omitted LB2 selects Col=ValidCol; every explicitly present dimension must be nonzero.","Omitted B.DATR selects PadValue=Null. Explicit PadValue 00, 01, 10, and 11 select Zero, Max, Min, and Null.","TROWARGMIN computes an increasing-column TMIN scan that retains the lowest winning index; the scan order is architectural and tree reassociation is not permitted."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.SFU TROWARGMIN, DataType; B.DATR Layout, PadValue (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP"],"exceptions":["A malformed binding stream, B.IOR or B.IOS presence, missing or zero dimension, unsupported DataType, unsupported, mixed, or mismatched source layout, undefined source element, invalid source encoding, or mismatched source geometry raises Fault_TileLegality before effects.","An unrepresentable result shape, insufficient TSize, unavailable renamed destination, or exhausted Tile capacity raises Fault_TileAllocation before destination publication.","Floating numeric status is accumulated across the architectural fold and publishes atomically with the result."],"field_contracts":{"B.DATR.PadValueOrByteId":{"ref":"PTO-FIELD-BLOCK-PADVALUE-OR-BYTEID"}},"field_zero_meanings":{"B.DATR.PadValueOrByteId":"Zero padding when B.DATR is present; omission selects Null.","B.DIM.LB0":"Zero is illegal because LB0 is required and ValidCol is nonzero.","B.DIM.LB1":"Omission selects ValidRow one; an explicitly encoded zero is illegal.","B.DIM.LB2":"Omission selects Col equal to ValidCol; an explicitly encoded zero is illegal."},"legality":["TROWARGMIN is selected by the TEPL raw encoding carrier Mode 2 Function 13; canonical execution-engine assembly is BSTART.SFU and there is no standalone opcode.","Exactly one terminating Local B.IOT supplies one persistent Local source and one newly allocated Local destination. B.IOR, B.IOS, a second B.IOT, or a nonterminating binding is illegal.","The operation DataType selected by BSTART is exactly FP64, S64, U64, S32, U32, FP32, S16, U16, FP16, BF16, S8, or U8.","The destination DataType is U32 regardless of source DataType. The destination contains one logical index per valid source row. Its capacity is derived from the U32 destination physical footprint and need not equal source capacity; for U8 or U16 sources it may be strictly greater.","The source is a fully defined persistent numeric Tile with a legal descriptor in the selected RowMajor, CUBE_M16, or CUBE_M32 layout whose ValidRow, ValidCol, and physical Col exactly match the B.DIM-derived source geometry; its stored backing DataType MAY differ from the operation DataType only when the unchanged TileCarrierWidthCompatible relation admits equal-width, non-packed interpretation. RCPE6M2 MUST NOT be a reduction backing. Every valid source coordinate MUST be defined and encoding-valid under the operation DataType. All valid source coordinates are checked and included in the reduction; Local CUBE ExecutionMask is unsupported and MUST reject before effects, including when mask state is injected directly into the model. For a cross-type view, backing encodings are not independently validated. The source descriptor, backing DataType, and payload persist unchanged without retagging or numeric conversion. The source capacity is checked by generic allocation and the reduction operation imposes no additional 2048-byte ceiling.","The destination has ValidRow equal to source.ValidRow and logical ValidCol equal to one. For RowMajor, Rows equals DerivedTileRows(DstCapacity, 1, DstDataType) and Columns equals one. For CUBE_M16/M32, Columns equals source Columns and Rows equals the minimum legal physical Rows covering Dst.ValidRows (16 for M16, 32 for M32).","Layout and PadValueOrByteId are the only applicable nonzero B.DATR fields. Source and destination share one PE_MASK; PE_MASK=0000 is a strict no-op before descriptor reads, allocation, faults, status, or payload effects.","An active bundle MUST resolve the operation DataType from BSTART or reject; a direct semantic call with no active bundle uses source backing DataType as the operation-type fallback.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"new Local U32 index destination"},{"field":"source0","role":"persistent Local numeric source"}],"ordering":["Complete schema, attribute, dimension, type, descriptor, source-definedness, source-encoding, mask, capacity, name-allocation, and storage preflight precedes the source snapshot.","The source is scanned in strictly increasing column order; the source persists and is never modified.","Numeric status, all valid results, selected padding definedness, and the renamed destination descriptor publish atomically; rejection publishes none."],"standalone_opcode":false,"state_effects":["For each valid row, compute an increasing-column TMIN scan that retains the lowest winning index.","Write the selected column index as U32; equal winning values retain the lowest index.","Apply the selected PadValue to physical destination coordinates outside the valid result rectangle, then publish the complete result atomically."]},"depends_on":["PTO-BLOCK-MODEL-DISPATCH-REDUCTION-SCHEMA","PTO-TILE-MODEL-EXECUTION-REDUCTION","PTO-TILE-MODEL-LEGALITY-REDUCTION-AND-EXPANSION","PTO-ARCH-STATE-NUMERIC-STATUS"],"engine":"SFU","id":"PTO-TILE-TROWARGMIN","mnemonic":"TROWARGMIN","summary":"Reduce each valid row to its lowest minimum column index with exact typed column-order semantics.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TROWARGMIN-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TROWARGMIN MUST select SFU Mode 2 Function 13 and MUST compute an
// increasing-column TMIN scan that retains the lowest winning index over
// one fully defined Local source.
// The source geometry MUST match the B.DIM-derived shape.
// BSTART DataType MUST be the operation DataType and MUST remain in
// the existing mnemonic-supported type set. A persistent numeric
// source backing MUST be descriptor-legal and MAY differ only when
// the unchanged TileCarrierWidthCompatible relation admits the raw
// carrier; packed/width-mismatched pairs and RCPE6M2 backing MUST
// reject. Every valid source coordinate MUST be defined and encoding-valid under
// the operation DataType. Local CUBE ExecutionMask is unsupported and
// MUST reject before effects; all valid source coordinates are checked
// and included in the reduction. Cross-type backing encodings are not
// independently validated. The source descriptor and payload
// MUST persist unchanged with no retagging or numeric conversion.
// The destination MUST use U32 indices and equal winners MUST retain the
// lowest index.
// Layout and PadValueOrByteId MAY be nondefault in B.DATR.
// Complete preflight and source snapshot MUST precede atomic result,
// status, padding, and descriptor publication.
// Layout 29 selects direct Local CUBE_M32 and Layout 31 selects direct Local CUBE_M16. Omitted B.DATR and Layout=NORM retain RowMajor; all Tile operands in one operation MUST use the same layout.
// For CUBE_M16/M32, destination Columns MUST equal source Columns and destination Rows MUST be the minimum legal physical Rows covering destination ValidRows (16 for M16, 32 for M32).
// An all-NaN floating axis MUST return index zero and accumulate its
// typed step flags as required by PTO-TILE-ARG-REDUCTION-NAN-001.
// NDF-END: PTO-TROWARGMIN-CONTRACT-001
readonly func TROWARGMINOperation() => TileOperation
begin
    return TileOperation_TROWARGMIN;
end;
pure func TROWARGMINDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileArgReductionSourceDataTypeSupported(data_type);
end;

readonly func TROWARGMINOperandsLegal(
    destination: TileIndex,
    source: TileIndex) => boolean
begin
    return TileOperandsLegal_ExecuteTileReduction(
        TileReduction_ARGMIN,
        TileAxis_Row,
        destination,
        source);
end;

readonly func TROWARGMINHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileReduction;
end;

func ExecuteTROWARGMINToValue(target: TileOutputValueTarget, source: TileIndex)
    => TileInfo
begin
    // DOC-BEGIN: decode
    // Shared dispatch has resolved the source binding and prepared the result.
    let input = _Tiles[[source]];
    let (type_valid, data_type) = ResolveTileSelectedOperationType(input.data_type);
    assert type_valid;
    let rows = input.valid_rows;
    let columns = input.valid_columns;
    // DOC-END: decode

    // DOC-BEGIN: operation
    var result = target.value;
    var flags = Zeros{5};
    for row = 0 to rows - 1 looplimit 65536 do
        let outer_coordinate = row as integer {0..65535};
        let first = TileLogicalLinearIndex(input, outer_coordinate, 0);
        var accumulator = TileProfileReductionInitial(
            TileReduction_ARGMIN, data_type, TileReadLogicalElement(input, first));
        var selected_index: integer {0..65535} = 0;
        if 1 < columns then
            for column = 1 to columns - 1 looplimit 65536 do
                let inner_coordinate = column as integer {0..65535};
                let element = TileLogicalLinearIndex(input, outer_coordinate, inner_coordinate);
                let (next, selected, step_flags) = TileReductionStepWithFlags(
                    TileReduction_ARGMIN, data_type, accumulator, TileReadLogicalElement(input, element));
                accumulator = next;
                flags = flags OR step_flags;
                if selected then selected_index = inner_coordinate; end;
            end;
        end;
        let result_element = TileLogicalLinearIndex(result, outer_coordinate, 0);
        result = TileInfoWithLogicalElement(result, result_element, NaturalToWord(selected_index as integer {0..262144}));
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, CurrentBundlePadValue());
    RecordNumericStatusFlags(flags);
    return result;
    // DOC-END: operation
end;

func ExecuteTROWARGMIN(destination: TileIndex, source: TileIndex)
begin
    assert TROWARGMINOperandsLegal(destination, source);
    let target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = ExecuteTROWARGMINToValue(target, source);
end;
