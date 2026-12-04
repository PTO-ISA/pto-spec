// PTO-INSTRUCTION: {"assembly":["TCMP <bundle operands>"],"block":["BSTART.VEC TCMP, DataType","B.DATR CMode, PadValue, SatMode (U8 GPR form only)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->PredicateCell<TSize> OR no destination","B.IOR predicate-GPR destination (GPR form only)","BSTOP"],"catalog_indices":[12],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"source0"},{"operand":"source1"},{"operand":"comparison"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["CMode","PadValueOrByteId","Sat"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileCompare","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":13,"legality_handler":"TileOperandsLegal_ExecuteTileCompare","mode":0,"name":"TCMP","operands":[{"field":"destination0","role":"legacy Predicate or CUBE PredicateCell destination; absent for GPR carrier"},{"field":"source0","role":"source-left"},{"field":"source1","role":"source-right"},{"field":"comparison","role":"comparison"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x00D","semantic_handler":"ExecuteTileCompare","state_effects":["operand:destination0:variant-predicate-carrier-destination","operand:source0:persistent-source-left","operand:source1:persistent-source-right","operand:comparison:six-mode-comparison","runtime:CurrentBundlePadValue:predicate-padding"]}],"classification":["elementwise-tile-tile","logical"],"contract":{"block_composition":["BSTART.VEC TCMP, DataType","B.DATR CMode, PadValue, SatMode (U8 GPR form only)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->PredicateCell<TSize> OR no destination","B.IOR predicate-GPR destination (GPR form only)","BSTOP"],"canonical_assembly":["TCMP <bundle operands>"],"defaults":["CMode codes 0, 1, 2, 3, 4, and 5 select EQ, NE, LT, GT, LE, and GE. Codes 6 and 7 are reserved. Omitted B.DATR retains CMode zero and therefore selects EQ.","LB0 is required and supplies nonzero ValidCol. Omitted LB1 selects ValidRow=1. Omitted LB2 selects Col=ValidCol; every present dimension must be nonzero.","Omitted B.DATR selects predicate PadValue=Null. Explicit PadValue 00 and 10 write zero padding bits, 01 writes one padding bits, and 11 leaves padding bits undefined."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.VEC TCMP, U64; B.DATR EQ, Null (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->Predicate<TSize>; BSTOP"],"exceptions":["Malformed or mixed carrier schemas, missing dimensions, reserved CMode, unsupported DataType, mismatched CUBE physical shape/layout or incompatible source width, undefined or invalid source data, insufficient destination capacity, or allocation failure rejects before source reads or effects.","A signaling floating NaN records invalid status only with the atomically published GPR or PredicateCell result."],"field_contracts":{},"field_zero_meanings":{"B.DATR.CMode":"EQ.","B.DATR.PadValueOrByteId":"Zero predicate padding when B.DATR is present; omission selects Null."},"legality":["TCMP selects VEC Mode 0 Function 13. PE_MASK=0000 is a strict no-op before schema, descriptor, source, allocation, GPR, status, or payload checks.","Legacy RowMajor form uses one terminating B.IOT with two numeric sources and one new packed Predicate destination; B.IOR is absent, the existing sixteen-type operation domain remains unchanged, and each source backing DataType is checked independently; exact backing/operation type identity is legal, while cross-type source/backing pairs require equal width and non-four-bit carriers.","CUBE_M16/M32 PredicateCell form uses one terminating B.IOT with two numeric sources and one new U8 PredicateCell destination tagged with the operation DataType; B.IOR is absent, each source backing DataType is checked independently; exact backing/operation type identity is legal, while cross-type source/backing pairs require equal width and non-four-bit carriers, and the operation type is exactly one of FP64, S64, U64 (these three only for CUBE_M32), FP32, TF32, HF32, FP16, BF16, E4M3, E5M2, S32, S16, S8, U32, U16, or U8.","CUBE_M16/M32 GPR form uses one terminating source-only B.IOT plus one destination-only B.IOR. The operation type is a 32-bit or 16-bit type from the closed CUBE domain, plus U8, or FP64/S64/U64 for CUBE_M32; each source backing DataType is checked independently; exact backing/operation type identity is legal, while cross-type source/backing pairs require equal width and non-four-bit carriers; one 64-bit GPR is written atomically, and U8 Sat selects Low or High predicate columns derived from the operation type.","Legacy, PredicateCell, and GPR carriers are complete and mutually exclusive. CMode and PadValue apply to every form; Sat is nonzero only for U8 GPR selection; Canonicalize, secondary DataType, RMode, and Layout remain zero.","Predicate padding is Zero/Min=0, Max=1, and Null unspecified or undefined according to the selected GPR/PredicateCell carrier.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"legacy packed Predicate or CUBE PredicateCell destination; absent for GPR producer"},{"field":"source0","role":"ordered left Local numeric source"},{"field":"source1","role":"ordered right Local numeric source"},{"field":"comparison","role":"EQ, NE, LT, GT, LE, or GE selected by CMode"}],"ordering":["Complete schema, field, type, geometry, layout, definedness, encoding, mask, and packed-capacity preflight precedes source snapshots and destination allocation.","Both source payloads are snapshotted before comparison, so identical sources and logical source/destination aliases observe read-old values."],"standalone_opcode":false,"state_effects":["Compare corresponding valid source elements under the selected operation type's signed, unsigned, or floating relation.","Publish exactly one selected predicate carrier: legacy packed bits, canonical PredicateCell bytes 0x00/0x01 with basis tag, or one 64-bit GPR predicate word.","Payload, predicate padding, numeric status, descriptor/GPR result, and definedness publish atomically; rejection leaves all architectural state unchanged."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-EXECUTION-COMPARISON","PTO-TILE-MODEL-EXECUTION-MASK-COMPARISON","PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS","PTO-TILE-MODEL-STATE-TYPES"],"engine":"VEC","id":"PTO-TILE-TCMP","mnemonic":"TCMP","summary":"Compare two Local numeric Tiles and produce one legacy Predicate, CUBE PredicateCell, or GPR carrier.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TCMP-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TCMP MUST interpret both numeric sources under the selected operation type;
// each source backing DataType MUST be checked independently. Exact backing
// and operation-type identity is legal; a cross-type backing MUST be
// non-four-bit and equal-width compatible with that operation type. RowMajor sources MUST retain
// their independent backing encodings, while CUBE_M16/M32 sources MUST retain
// their physical descriptors. A CUBE PredicateCell basis MUST equal the
// operation type. CUBE GPR field mapping MUST use the operation type. Sat
// MUST select Low or High for U8, S8, E4M3, and E5M2 GPR production and
// MUST be zero for all other forms. Compare payloads MUST be validated under the
// operation type before canonical predicate publication. The three carriers
// MUST be mutually exclusive; complete legality preflight MUST precede source
// snapshots, allocation, flag updates, and atomic carrier publication. An
// eligible Local CUBE_M16/CUBE_M32 TCMP MAY consume an explicit ExecutionMask;
// its predicate GPR or PredicateCell carrier MUST be snapshotted before an
// overlapping destination is allocated or published. Active coordinates
// compare normally; inactive MERGE preserves old predicate bits/cells and
// inactive ZERO writes zero. Inactive compares contribute no numeric status.
// NDF-END: PTO-TCMP-CONTRACT-001
readonly func TCMPOperation() => TileOperation
begin
    return TileOperation_TCMP;
end;

pure func TCMPComparisonCodeLegal(
    comparison_code: bits(3)) => boolean
begin
    return UInt(comparison_code) <= 5;
end;
pure func TCMPDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileCompareDataTypeSupported(data_type);
end;

readonly func TCMPOperandsLegal(
    destination: TileIndex,
    source_left: TileIndex,
    source_right: TileIndex,
    comparison: TileComparison) => boolean
begin
    return TileOperandsLegal_ExecuteTileCompare(
        destination,
        source_left,
        source_right,
        comparison);
end;

readonly func TCMPHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileCompare;
end;

func ExecuteTCMP(
    destination: TileIndex,
    source_left: TileIndex,
    source_right: TileIndex,
    comparison: TileComparison)
begin
    assert TCMPOperandsLegal(
        destination,
        source_left,
        source_right,
        comparison);
    ExecuteTileCompare(
        destination,
        source_left,
        source_right,
        comparison);
end;

func ExecuteTileCompareAsToValue(
    destination: TileOutputValueTarget, source_left: TileIndex,
    source_right: TileIndex, comparison: TileComparison,
    operation_type: TileDataType) => TileInfo
begin
    // DOC-BEGIN: decode
    let left_tile = _Tiles[[source_left]];
    // DOC-END: decode

    // DOC-BEGIN: operation
    if TileLayoutIsCube(left_tile.layout) then
        return ExecuteTileCompareCellAsToValue(
            destination, source_left, source_right, comparison, operation_type);
    end;
    let right_tile = _Tiles[[source_right]];
    var result = destination.value;
    var flags = Zeros{5};
    for row = 0 to left_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to left_tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(left_tile,
                row as integer {0..65535}, column as integer {0..65535});
            let (predicate, element_flags) = TileCompareElement(
                comparison, operation_type,
                TileReadLogicalElement(left_tile, element),
                TileReadLogicalElement(right_tile, element));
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

func ExecuteTileCompareAs(destination: TileIndex, source_left: TileIndex, source_right: TileIndex, comparison: TileComparison, operation_type: TileDataType)
begin
    assert TileOperandsLegal_ExecuteTileCompareAs(destination, source_left, source_right, comparison, operation_type);
    let left_tile = _Tiles[[source_left]];
    if TileLayoutIsCube(left_tile.layout) then
        ExecuteTileCompareCellAs(
            destination, source_left, source_right, comparison, operation_type);
        return;
    end;
    let right_tile = _Tiles[[source_right]];
    var result = _Tiles[[destination]];
    var flags = Zeros{5};
    for row = 0 to left_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to left_tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(left_tile,
                row as integer {0..65535}, column as integer {0..65535});
            let (predicate, element_flags) = TileCompareElement(
                comparison,
                operation_type,
                TileReadLogicalElement(left_tile, element),
                TileReadLogicalElement(right_tile, element));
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

func ExecuteTileCompare(destination: TileIndex, source_left: TileIndex, source_right: TileIndex, comparison: TileComparison)
begin
    let (operation_type_valid, operation_type) = ResolveTileCarrierOperationType(_Tiles[[source_left]].data_type);
    assert operation_type_valid;
    ExecuteTileCompareAs(destination, source_left, source_right, comparison, operation_type);
end;

func TileCompareCUBEToGPRAs(source_left: TileIndex, source_right: TileIndex,
                            comparison: TileComparison, high: boolean,
                            operation_type: TileDataType) => Word
begin
    assert TileOperandsLegal_ExecuteTileCompareGPRAs(
        source_left, source_right, high, operation_type);
    let left = _Tiles[[source_left]];
    let right = _Tiles[[source_right]];
    let width = TileCubePredicateRowBits(left.layout);
    let fields = TileCubePredicateFieldCount(operation_type, left.layout);
    let base = TileCubePredicateColumnBase(operation_type, left.layout, high);
    var result = TilePredicateGPRPaddingValue();
    var flags = Zeros{5};
    for field = 0 to fields - 1 looplimit 8 do
        let column = base + field;
        if column < left.valid_columns then
            for row = 0 to width - 1 looplimit 32 do
                if row < left.valid_rows &&
                   BundleExecutionMaskActiveAt(
                       left.layout, row as integer {0..65535},
                       column as integer {0..65535}) then
                    let element = TileLogicalLinearIndex(left,
                        row as integer {0..65535},
                        column as integer {0..65535});
                    let (predicate, element_flags) = TileCompareElement(
                        comparison, operation_type,
                        TileReadLogicalElement(left, element),
                        TileReadLogicalElement(right, element));
                    flags = flags OR element_flags;
                    let result_index = row + field * width;
                    result[result_index] = if predicate then '1' else '0';
                end;
            end;
        end;
    end;
    RecordNumericStatusFlags(flags);
    return result;
end;

func TileCompareCUBEToGPR(source_left: TileIndex, source_right: TileIndex,
                          comparison: TileComparison, high: boolean) => Word
begin
    let (operation_type_valid, operation_type) =
        ResolveTileCarrierOperationType(_Tiles[[source_left]].data_type);
    assert operation_type_valid;
    return TileCompareCUBEToGPRAs(
        source_left, source_right, comparison, high, operation_type);
end;
