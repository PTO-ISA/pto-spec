// PTO-INSTRUCTION: {"assembly":["TDIVS <bundle operands>"],"block":["BSTART.SFU TDIVS, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>","B.IOR ScalarGPR, zero, zero, ->zero (optional)","BSTOP"],"catalog_indices":[28],"catalog_records":[{"arguments":[{"constant":"TileBinary_DIV"},{"operand":"destination0"},{"operand":"source0"},{"operand":"scalar0"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileScalar","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":3,"legality_handler":"TileOperandsLegal_ExecuteTileScalar","mode":1,"name":"TDIVS","operands":[{"field":"destination0","role":"new Local numeric destination"},{"field":"source0","role":"persistent Local numeric source"},{"field":"scalar0","role":"per-participating-PE private-GPR scalar"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x023","semantic_handler":"ExecuteTileScalar","state_effects":["operand:destination0:new-local-numeric-destination","operand:source0:persistent-local-source","operand:scalar0:private-gpr-raw-element","runtime:CurrentBundlePadValue:numeric-padding"]}],"classification":["tile-scalar-and-immediate","arithmetic"],"contract":{"block_composition":["BSTART.SFU TDIVS, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>","B.IOR ScalarGPR, zero, zero, ->zero (optional)","BSTOP"],"canonical_assembly":["TDIVS <bundle operands>"],"defaults":["LB0 is required and supplies nonzero ValidCol. Omitted LB1 selects ValidRow=1. Omitted LB2 selects Col=ValidCol; every explicitly present dimension must be nonzero.","Omitted B.DATR selects PadValue=Null and Layout=NORM (RowMajor). Explicit PadValue 00, 01, 10, and 11 select Zero, Max, Min, and Null.","Omitted B.IOR supplies scalar zero; this is illegal for integer DataTypes when at least one logical coordinate is ExecutionMask-active, is a legal no-op when every coordinate is inactive, and remains legal profile-defined division by positive zero for floating DataTypes. An explicitly present all-zero B.IOR is distinct but supplies the same value; RegSrc1, RegSrc2, and RegDst must be zero."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.SFU TDIVS, DataType; B.DATR PadValue, Layout (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>; B.IOR ScalarGPR, zero, zero, ->zero (optional); BSTOP"],"exceptions":["A malformed Local binding stream, B.IOS presence, surplus B.IOR field, missing or zero dimension, unsupported DataType, source descriptor or encoding failure, invalid destination capacity, or allocation failure raises Fault_TileLegality or Fault_TileAllocation before effects.","An integer scalar zero raises Illegal Block Exception before effects when at least one logical coordinate is ExecutionMask-active; an all-inactive operation is a legal no-op, while floating positive or negative zero remains a legal profile-defined divisor.","CompleteBundleAtWithAcceptedApplicabilityRules supplies precise restart and completion after an accepted operation."],"field_contracts":{"B.DATR.PadValueOrByteId":{"ref":"PTO-FIELD-BLOCK-PADVALUE-OR-BYTEID"},"B.IOR.RegSrc0":{"ref":"PTO-FIELD-BLOCK-GPR-SELECTOR"}},"field_zero_meanings":{"B.DATR.PadValueOrByteId":"Zero padding when B.DATR is present; omission selects Null.","B.IOR.RegSrc0":"The architectural zero register."},"legality":["TDIVS is selected only by the TEPL raw carrier Mode 1 Function 3; canonical execution-engine assembly is BSTART.SFU TDIVS, DataType.","Exactly one terminating Local B.IOT supplies one persistent Local numeric source and one newly allocated Local destination. B.IOS and additional Tile bindings are illegal.","The selected DataType is exactly FP64, FP32, TF32, HF32, FP16, BF16, E4M3, E5M2, S64, S32, S16, S8, U64, U32, U16, or U8.","B.IOR is optional and, when present, only RegSrc0 may be nonzero. B.DATR permits PadValueOrByteId and Layout; omitted Layout selects RowMajor, while an explicit Layout selects the operation Local layout; explicit nondefault CMode, Sat, Canonicalize, secondary DataType, RMode, is illegal.","Source and destination use one PE_MASK. PE_MASK=0000 is a strict no-op before GPR reads, descriptor reads, allocation, faults, numeric status, or payload effects.","The selected DataType is the operation interpretation and the newly allocated destination backing DataType. Each ordinary source backing DataType may differ only when it is a non-packed type with the same element width; numeric source encodings are validated under the selected DataType, while raw logical and shift operations consume carrier bits.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"new Local numeric destination"},{"field":"source0","role":"persistent Local numeric source"},{"field":"scalar0","role":"per-participating-PE private-GPR scalar"}],"ordering":["Complete schema, attribute, dimension, type, descriptor, source-definedness, scalar-encoding, mask, capacity, and allocation preflight precedes source and scalar snapshots.","The source payload and scalar are snapshotted before destination publication, so a source that aliases the renamed destination observes its old value."],"standalone_opcode":false,"state_effects":["For each valid element compute source / scalar in the selected element interpretation.","Publish valid payload, selected padding definedness, numeric status where applicable, and destination descriptor atomically; the source persists and rejection has no architectural effect."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-EXECUTION-ELEMENTWISE","PTO-TILE-MODEL-LEGALITY-OPERAND-SCHEMA","PTO-ARCH-STATE-NUMERIC-STATUS"],"engine":"SFU","id":"PTO-TILE-TDIVS","mnemonic":"TDIVS","summary":"Divide every valid Local Tile element by one private-GPR scalar.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TDIVS-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TDIVS MUST consume one Local source, one per-participating-PE
// private-GPR scalar from optional B.IOR.RegSrc0, and one renamed Local
// destination, and MUST compute source / scalar over the valid region.
// The selected DataType MUST satisfy TileA7DataTypeSupported; PadValueOrByteId and Layout are applicable in B.DATR; omitted Layout MUST select NORM/RowMajor and Layout 29/31 MUST select CUBE_M32/CUBE_M16. Complete legality and
// allocation preflight MUST precede source/scalar snapshots and atomic
// payload, padding, status, and descriptor publication.
// The selected DataType MUST be the operation interpretation and new destination
// backing type. An ordinary source backing type MAY differ only for a same-width
// non-packed carrier; numeric validation MUST use the selected DataType.
// For an integer DataType, a zero scalar MUST be illegal if any logical
// coordinate is ExecutionMask-active and MUST be admitted as an all-inactive
// no-op otherwise.
// Omitted B.DATR or Layout=NORM MUST select RowMajor; Layout 29 MUST select CUBE_M32 and Layout 31 MUST select CUBE_M16. All numeric Local operands MUST use the selected layout; CUBE_N8, Shared and mixed layouts remain illegal.
// NDF-END: PTO-TDIVS-CONTRACT-001
readonly func TDIVSOperation() => TileOperation
begin
    return TileOperation_TDIVS;
end;
pure func TDIVSDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileScalarBinaryDataTypeSupported(
        TileBinary_DIV,
        data_type);
end;

readonly func TDIVSOperandsLegal(
    destination: TileIndex,
    source: TileIndex,
    scalar: Word) => boolean
begin
    return TileOperandsLegal_ExecuteTileScalar(
        TileBinary_DIV,
        destination,
        source,
        scalar);
end;

readonly func TDIVSHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileScalar;
end;

func ExecuteTDIVSToValue(target: TileOutputValueTarget,
    source: TileIndex, scalar: Word) => TileInfo
begin
    // DOC-BEGIN: decode
    // Shared dispatch has checked the closed bundle and prepared the target.
    let input = _Tiles[[source]];
    let destination = target.value;
    let data_type = destination.data_type;
    let operand = TileRawElementValue(scalar, data_type);
    let rows = input.valid_rows;
    let columns = input.valid_columns;
    let rounding = DefaultNumericExecutionControl().rounding_mode;
    // DOC-END: decode

    // DOC-BEGIN: operation
    var result = destination;
    var flags = Zeros{5};
    for row = 0 to rows - 1 looplimit 65536 do
        for column = 0 to columns - 1 looplimit 65536 do
            let r = row as integer {0..65535};
            let c = column as integer {0..65535};
            let element = TileLogicalLinearIndex(input, r, c);
            var value: Word;
            if BundleExecutionMaskActiveAt(input.layout, r, c) then
                let x = TileReadLogicalElement(input, element);
                if TileDataTypeIsInteger(data_type) then
                    value = TileIntegerDivRemValue(TileBinary_DIV, data_type, x, operand);
                else
                    let (rounded, step_flags) = ScalarFPBinaryProfile(
                        FloatingBinary_DIV, rounding, TileDataTypeToEncoding(data_type),
                        x, operand);
                    value = rounded;
                    flags = flags OR step_flags;
                end;
            else
                value = BundleExecutionMaskDestinationValue(input.layout, r, c, Zeros{PTO_XLEN});
            end;
            result = TileInfoWithLogicalElement(result, element, value);
        end;
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, CurrentBundlePadValue());
    RecordNumericStatusFlags(flags);
    return result;
    // DOC-END: operation
end;

func ExecuteTDIVS(destination: TileIndex, source: TileIndex, scalar: Word)
begin
    assert TDIVSOperandsLegal(destination, source, scalar);
    let target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = ExecuteTDIVSToValue(target, source, scalar);
end;
