// PTO-INSTRUCTION: {"assembly":["TEXP <bundle operands>"],"block":["BSTART.SFU TEXP, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"catalog_indices":[16],"catalog_records":[{"arguments":[{"constant":"TileUnary_EXP"},{"operand":"destination0"},{"operand":"source0"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileUnary","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":18,"legality_handler":"TileOperandsLegal_ExecuteTileUnary","mode":0,"name":"TEXP","operands":[{"field":"destination0","role":"new Local floating destination"},{"field":"source0","role":"persistent Local floating source"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x012","semantic_handler":"ExecuteTileUnary","state_effects":["operand:destination0:new-local-floating-destination","operand:source0:persistent-local-floating-source","runtime:CurrentBundlePadValue:numeric-padding","runtime:NumericStatusFlags:profile-status"]}],"classification":["elementwise-tile-tile","transcendental"],"contract":{"block_composition":["BSTART.SFU TEXP, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"canonical_assembly":["TEXP <bundle operands>"],"defaults":["LB0 is required and supplies nonzero ValidCol. Omitted LB1 selects ValidRow=1. Omitted LB2 selects Col=ValidCol; every explicitly present dimension must be nonzero.","Omitted B.DATR selects PadValue=Null and Layout=NORM (RowMajor). Explicit PadValue 00, 01, 10, and 11 select Zero, Max, Min, and Null.","The selected numeric profile supplies the operation-fixed approximation, rounding, exceptional result, and exact NV/DZ/OF/UF/NX status vector."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.SFU TEXP, DataType; B.DATR PadValue, Layout (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP"],"exceptions":["Malformed Local bindings, B.IOR or B.IOS presence, missing or zero dimensions, unsupported DataType, undefined or invalid source encoding, descriptor mismatch, invalid capacity, or allocation failure raises the applicable Tile fault before effects.","exp(positive or negative zero) is positive one; positive infinity remains positive infinity; negative infinity becomes positive zero; signaling NaN records invalid and every NaN produces a quiet-NaN result."],"field_contracts":{"B.DATR.PadValueOrByteId":{"ref":"PTO-FIELD-BLOCK-PADVALUE-OR-BYTEID"}},"field_zero_meanings":{"B.DATR.PadValueOrByteId":"Zero padding when B.DATR is present; omission selects Null."},"legality":["TEXP retains its TEPL raw Mode 0 carrier and executes canonically on the SFU engine.","Exactly one terminating Local B.IOT supplies one persistent source and one newly allocated destination. B.IOR and B.IOS are illegal.","The selected DataType is exactly FP64, FP32, TF32, HF32, FP16, BF16, E4M3, or E5M2.","B.DATR permits PadValueOrByteId and Layout; omitted Layout selects RowMajor, while an explicit Layout selects the operation Local layout; nondefault CMode, Sat, Canonicalize, secondary DataType, RMode, is illegal.","Source and destination use one PE_MASK. PE_MASK=0000 is a strict no-op before descriptor reads, allocation, faults, numeric status, or payload effects.","The selected DataType is the operation interpretation and the newly allocated destination backing DataType. Each ordinary source backing DataType may differ only when it is a non-packed type with the same element width; numeric source encodings are validated under the selected DataType, while raw logical and shift operations consume carrier bits.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"new Local floating destination"},{"field":"source0","role":"persistent Local floating source"}],"ordering":["Complete schema, attribute, dimension, type, descriptor, source-definedness, source-encoding, mask, capacity, and allocation preflight precedes the source snapshot and profile evaluation.","The complete source payload is snapshotted before destination publication, so source/destination aliasing observes the old source value."],"standalone_opcode":false,"state_effects":["For each valid element compute the selected profile's same-type natural exponential.","Accumulate all element status flags, apply selected physical padding, and publish payload, definedness, numeric status, and destination descriptor atomically; rejection leaves architectural state unchanged."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-EXECUTION-UNARY","PTO-TILE-MODEL-LEGALITY-OPERAND-SCHEMA"],"engine":"SFU","id":"PTO-TILE-TEXP","mnemonic":"TEXP","summary":"Compute the same-type natural exponential of every valid Local Tile element.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TEXP-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TEXP MUST retain TEPL Mode 0 Function 18 while executing on SFU. It MUST
// consume one persistent Local floating source and one renamed same-type
// destination, and MUST compute one profile natural exponential per valid
// element. The FP64, FP16, FP32, and BF16 DataTypes, dimension defaults, PadValue-only
// attribute schema, complete preflight, source snapshot, special values,
// status accumulation, padding, and atomic publication are mandatory.
// The selected DataType MUST be the operation interpretation and new destination
// backing type. An ordinary source backing type MAY differ only for a same-width
// non-packed carrier; numeric validation MUST use the selected DataType.
// Omitted B.DATR or Layout=NORM MUST select RowMajor; Layout 29 MUST select CUBE_M32 and Layout 31 MUST select CUBE_M16. All numeric Local operands MUST use the selected layout; CUBE_N8, Shared and mixed layouts remain illegal.
// TF32, HF32, E4M3 and E5M2 steps MUST use the result and flag rules
// of PTO-TILE-NARROW-ARITHMETIC-001.
// NDF-END: PTO-TEXP-CONTRACT-001
readonly func TEXPOperation() => TileOperation
begin
    return TileOperation_TEXP;
end;
pure func TEXPDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileUnaryDataTypeSupported(
        TileUnary_EXP,
        data_type);
end;

readonly func TEXPOperandsLegal(
    destination: TileIndex,
    source: TileIndex) => boolean
begin
    return TileOperandsLegal_ExecuteTileUnary(
        TileUnary_EXP,
        destination,
        source);
end;

readonly func TEXPHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileUnary;
end;

func ExecuteTEXPToValue(target: TileOutputValueTarget, source: TileIndex)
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
                let (handled, special, special_flags) =
                    TileSFUUnarySpecialValue(TileUnary_EXP, data_type, x);
                var value = special;
                var step_flags = special_flags;
                if !handled then
                    let (calculated, calculated_flags) =
                        TileProfileUnary(TileUnary_EXP, data_type, x);
                    value = calculated;
                    step_flags = calculated_flags;
                end;
                result = TileInfoWithLogicalElement(result, element, value);
                flags = flags OR step_flags;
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

func ExecuteTEXP(destination: TileIndex, source: TileIndex)
begin
    assert TEXPOperandsLegal(destination, source);
    let target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = ExecuteTEXPToValue(target, source);
end;
