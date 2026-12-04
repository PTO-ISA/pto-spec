// PTO-INSTRUCTION: {"assembly":["TCMPS <bundle operands>"],"block":["BSTART.VEC TCMPS, DataType","B.DATR CMode, PadValue, SatMode (U8 GPR form only)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, mask=PE_MASK, <last>, ->PredicateCell<TSize> OR no destination","B.IOR scalar-compare source and optional predicate-GPR destination","BSTOP"],"catalog_indices":[37],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"source0"},{"operand":"scalar0"},{"operand":"comparison"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["CMode","PadValueOrByteId","Sat"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileCompareScalar","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":13,"legality_handler":"TileOperandsLegal_ExecuteTileCompareScalar","mode":1,"name":"TCMPS","operands":[{"field":"destination0","role":"legacy Predicate or CUBE PredicateCell destination; absent for GPR carrier"},{"field":"source0","role":"persistent Local numeric source"},{"field":"scalar0","role":"per-participating-PE private-GPR scalar"},{"field":"comparison","role":"six-mode comparison"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x02D","semantic_handler":"ExecuteTileCompareScalar","state_effects":["operand:destination0:variant-predicate-carrier-destination","operand:source0:persistent-local-source","operand:scalar0:private-gpr-raw-element","operand:comparison:six-mode-comparison","runtime:CurrentBundlePadValue:predicate-padding"]}],"classification":["tile-scalar-and-immediate","logical"],"contract":{"block_composition":["BSTART.VEC TCMPS, DataType","B.DATR CMode, PadValue, SatMode (U8 GPR form only)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, mask=PE_MASK, <last>, ->PredicateCell<TSize> OR no destination","B.IOR scalar-compare source and optional predicate-GPR destination","BSTOP"],"canonical_assembly":["TCMPS <bundle operands>"],"defaults":["CMode codes 0, 1, 2, 3, 4, and 5 select EQ, NE, LT, GT, LE, and GE; codes 6 and 7 are reserved. Omitted B.DATR selects EQ.","LB0 is required and supplies nonzero ValidCol. Omitted LB1 selects ValidRow=1. Omitted LB2 selects Col=ValidCol; every present dimension must be nonzero.","Omitted B.IOR supplies the selected operation DataType all-zero scalar encoding. Omitted PadValue selects Null predicate padding."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.VEC TCMPS, DataType; B.DATR CMode, PadValue (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT SrcTile, mask=PE_MASK, <last>, ->Predicate<TSize>; B.IOR ScalarGPR, zero, zero, ->zero (optional); BSTOP"],"exceptions":["Malformed or mixed carrier schemas, missing dimensions, reserved CMode, unsupported DataType, undefined or operation-type-invalid source/scalar data, insufficient PredicateCell capacity, or allocation failure rejects before effects.","Signaling floating NaN status publishes atomically with the selected GPR or PredicateCell result."],"field_contracts":{"B.DATR.CMode":{"ref":"PTO-FIELD-BLOCK-CMODE"},"B.DATR.PadValueOrByteId":{"ref":"PTO-FIELD-BLOCK-PADVALUE-OR-BYTEID"},"B.IOR.RegSrc0":{"ref":"PTO-FIELD-BLOCK-GPR-SELECTOR"}},"field_zero_meanings":{"B.DATR.CMode":"EQ.","B.DATR.PadValueOrByteId":"Zero predicate padding when present; omission selects Null.","B.IOR.RegSrc0":"Architectural zero register."},"legality":["TCMPS selects TEPL Mode 1 Function 13 and executes on VEC. PE_MASK=0000 is a strict no-op before GPR, source, allocation, status, or payload checks.","Legacy RowMajor form uses one terminating B.IOT with source and new packed Predicate destination; one optional B.IOR supplies the compare scalar, and the source backing DataType is checked independently; exact backing/operation type identity is legal, while a cross-type source/backing pair requires equal width and a non-four-bit carrier.","CUBE_M16/M32 PredicateCell form uses one terminating B.IOT with source and new U8 PredicateCell destination whose basis is the operation DataType plus an optional scalar-source B.IOR; omission selects the operation-type zero. The source backing DataType is checked independently; exact backing/operation type identity is legal, while a cross-type source/backing pair requires equal width and a non-four-bit carrier, and the operation type is exactly one of FP64, S64, U64 (these three only for CUBE_M32), FP32, TF32, HF32, FP16, BF16, E4M3, E5M2, S32, S16, S8, U32, U16, or U8.","CUBE_M16/M32 GPR form uses one source-only B.IOT and one B.IOR carrying the scalar source plus one destination GPR. The operation type is a 32-bit or 16-bit type from the closed CUBE domain, plus U8, or FP64/S64/U64 for CUBE_M32; the source backing DataType is checked independently; exact backing/operation type identity is legal, while a cross-type source/backing pair requires equal width and a non-four-bit carrier and U8 Sat selects Low or High columns derived from the operation type.","Legacy, PredicateCell, and GPR forms are complete and mutually exclusive. CMode and PadValue apply to all; Sat is nonzero only for U8 GPR selection; Canonicalize remains zero.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"legacy packed Predicate or CUBE PredicateCell destination; absent for GPR producer"},{"field":"source0","role":"persistent Local numeric source"},{"field":"scalar0","role":"per-participating-PE compare scalar"},{"field":"comparison","role":"six-mode comparison"}],"ordering":["Complete schema, dimensions, attributes, type, source, scalar, predicate capacity, mask, and allocation preflight precedes source and scalar snapshots.","The source payload and scalar are snapshotted before packed destination publication."],"standalone_opcode":false,"state_effects":["Each valid comparison publishes through the selected carrier under the operation type: legacy low-first packed bit, canonical PredicateCell byte, or GPR predicate bit.","Zero and Min padding write zero predicate bits, Max writes one bits, and Null leaves padding undefined.","Selected carrier payload, padding, numeric status, and descriptor or GPR result publish atomically; rejection has no architectural effect."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-EXECUTION-COMPARISON","PTO-TILE-MODEL-EXECUTION-MASK-COMPARISON","PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS","PTO-TILE-MODEL-STATE-TYPES"],"engine":"VEC","id":"PTO-TILE-TCMPS","mnemonic":"TCMPS","summary":"Compare each valid Local Tile element with a scalar and produce one legacy Predicate, CUBE PredicateCell, or GPR carrier.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TCMPS-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TCMPS MUST interpret one numeric source and the scalar under the selected
// operation type; the source backing DataType MUST be checked independently.
// Exact backing and operation-type identity is legal; a cross-type backing MUST
// be non-four-bit and equal-width compatible with that type. The
// omitted scalar is the operation-type all-zero encoding, and an explicit
// scalar MUST be normalized and validated under that type. A CUBE PredicateCell
// basis MUST equal the operation type. CUBE GPR field mapping MUST use the
// operation type. Sat MUST select Low or High for U8, S8, E4M3, and E5M2
// GPR production and MUST be zero for all other forms. The three carriers MUST remain
// mutually exclusive and scalar-input/GPR-result roles distinct. Complete
// legality preflight MUST precede snapshots and atomic carrier publication.
// An eligible Local CUBE_M16/CUBE_M32 TCMPS MAY consume an explicit
// ExecutionMask; its GPR or PredicateCell carrier MUST be snapshotted before
// an overlapping predicate destination is allocated or published. Active
// coordinates compare normally; inactive MERGE preserves old predicate
// bits/cells and inactive ZERO writes zero. Inactive compares contribute no
// numeric status.
// NDF-END: PTO-TCMPS-CONTRACT-001
readonly func TCMPSOperation() => TileOperation
begin
    return TileOperation_TCMPS;
end;

pure func TCMPSComparisonCodeLegal(
    comparison_code: bits(3)) => boolean
begin
    return UInt(comparison_code) <= 5;
end;
pure func TCMPSDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileCompareDataTypeSupported(data_type);
end;

readonly func TCMPSOperandsLegal(
    destination: TileIndex,
    source: TileIndex,
    scalar: Word,
    comparison: TileComparison) => boolean
begin
    return TileOperandsLegal_ExecuteTileCompareScalar(
        destination,
        source,
        scalar,
        comparison);
end;

readonly func TCMPSHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileCompareScalar;
end;

func ExecuteTCMPS(
    destination: TileIndex,
    source: TileIndex,
    scalar: Word,
    comparison: TileComparison)
begin
    assert TCMPSOperandsLegal(
        destination,
        source,
        scalar,
        comparison);
    ExecuteTileCompareScalar(
        destination,
        source,
        scalar,
        comparison);
end;

func ExecuteTileCompareScalarAsToValue(
    destination: TileOutputValueTarget, source: TileIndex, scalar: Word,
    comparison: TileComparison, operation_type: TileDataType) => TileInfo
begin
    // DOC-BEGIN: decode
    let source_tile = _Tiles[[source]];
    // DOC-END: decode

    // DOC-BEGIN: operation
    if TileLayoutIsCube(source_tile.layout) then
        return ExecuteTileCompareCellScalarAsToValue(
            destination, source, scalar, comparison, operation_type);
    end;
    var result = destination.value;
    let normalized_scalar = TileRawElementValue(scalar, operation_type);
    var flags = Zeros{5};
    for row = 0 to source_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to source_tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(source_tile,
                row as integer {0..65535}, column as integer {0..65535});
            let (predicate, element_flags) = TileCompareElement(
                comparison, operation_type,
                TileReadLogicalElement(source_tile, element),
                normalized_scalar);
            result = TileInfoWithPredicateBit(result,
                row as integer {0..65535}, column as integer {0..65535},
                predicate);
            flags = flags OR element_flags;
        end;
    end;
    result = PredicateTileWithPadding(result, CurrentBundlePadValue());
    RecordNumericStatusFlags(flags);
    return result;
    // DOC-END: operation
end;

func ExecuteTileCompareScalarAs(destination: TileIndex, source: TileIndex, scalar: Word, comparison: TileComparison, operation_type: TileDataType)
begin
    assert TileOperandsLegal_ExecuteTileCompareScalarAs(destination, source, scalar, comparison, operation_type);
    let source_tile = _Tiles[[source]];
    if TileLayoutIsCube(source_tile.layout) then
        ExecuteTileCompareCellScalarAs(
            destination, source, scalar, comparison, operation_type);
        return;
    end;
    var result = _Tiles[[destination]];
    let normalized_scalar = TileRawElementValue(
        scalar,
        operation_type);
    var flags = Zeros{5};
    for row = 0 to source_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to source_tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(source_tile,
                row as integer {0..65535}, column as integer {0..65535});
            let (predicate, element_flags) = TileCompareElement(
                comparison,
                operation_type,
                TileReadLogicalElement(source_tile, element),
                normalized_scalar);
            result = TileInfoWithPredicateBit(
                result,
                row as integer {0..65535},
                column as integer {0..65535},
                predicate);
            flags = flags OR element_flags;
        end;
    end;
    result = PredicateTileWithPadding(result, CurrentBundlePadValue());
    RecordNumericStatusFlags(flags);
    _Tiles[[destination]] = result;
end;

func ExecuteTileCompareScalar(destination: TileIndex, source: TileIndex, scalar: Word, comparison: TileComparison)
begin
    let (operation_type_valid, operation_type) = ResolveTileCarrierOperationType(_Tiles[[source]].data_type);
    assert operation_type_valid;
    ExecuteTileCompareScalarAs(destination, source, scalar, comparison, operation_type);
end;

func TileCompareCUBEScalarToGPRAs(source: TileIndex, scalar: Word,
                                  comparison: TileComparison,
                                  high: boolean,
                                  operation_type: TileDataType) => Word
begin
    assert TileOperandsLegal_ExecuteTileCompareCUBEScalarGPRAs(
        source, scalar, operation_type);
    let tile = _Tiles[[source]];
    let normalized_scalar = TileRawElementValue(scalar, operation_type);
    let rows = TileCubePredicateRowBits(tile.layout);
    let fields = TileCubePredicateFieldCount(operation_type, tile.layout);
    let base = TileCubePredicateColumnBase(operation_type, tile.layout, high);
    var result = TilePredicateGPRPaddingValue();
    var flags = Zeros{5};
    for field = 0 to fields - 1 looplimit 8 do
        let column = base + field;
        if column < tile.valid_columns then
            for row = 0 to rows - 1 looplimit 32 do
                if row < tile.valid_rows &&
                   BundleExecutionMaskActiveAt(
                       tile.layout, row as integer {0..65535},
                       column as integer {0..65535}) then
                    let element = TileLogicalLinearIndex(tile,
                        row as integer {0..65535},
                        column as integer {0..65535});
                    let (predicate, element_flags) = TileCompareElement(
                        comparison, operation_type,
                        TileReadLogicalElement(tile, element),
                        normalized_scalar);
                    flags = flags OR element_flags;
                    result[row + field * rows] = if predicate then '1' else '0';
                end;
            end;
        end;
    end;
    RecordNumericStatusFlags(flags);
    return result;
end;

func TileCompareCUBEScalarToGPR(source: TileIndex, scalar: Word,
                                comparison: TileComparison,
                                high: boolean) => Word
begin
    let (operation_type_valid, operation_type) =
        ResolveTileCarrierOperationType(_Tiles[[source]].data_type);
    assert operation_type_valid;
    return TileCompareCUBEScalarToGPRAs(
        source, scalar, comparison, high, operation_type);
end;
