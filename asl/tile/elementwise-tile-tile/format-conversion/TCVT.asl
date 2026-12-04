// PTO-INSTRUCTION: {"assembly":["TCVT <bundle operands>"],"block":["BSTART.VEC TCVT, SrcDataType","B.DATR DstDataType, RMode, Sat, Canonicalize, Layout, PadValue (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"catalog_indices":[23],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"source0"},{"operand":"numeric_control"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Sat","Canonicalize","DataType","RMode","Layout"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"TCVT","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":27,"legality_handler":"TileOperandsLegal_TCVT","mode":0,"name":"TCVT","operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source"},{"field":"numeric_control","role":"rounding-and-saturation"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x01B","semantic_handler":"TCVT","state_effects":["operand:destination0:typed-layout-transformed-destination","operand:source0:persistent-source","operand:numeric_control:rounding-and-saturation","runtime:CurrentBundlePadValue:physical-padding"]}],"classification":["elementwise-tile-tile","format-conversion"],"contract":{"block_composition":["BSTART.VEC TCVT, SrcDataType","B.DATR DstDataType, RMode, Sat, Canonicalize, Layout, PadValue (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"canonical_assembly":["TCVT <bundle operands>"],"defaults":["The BSTART DataType is SrcDataType. Omitted B.DATR or DTYPE_NONE inherits SrcDataType as DstDataType; an explicitly encoded DataType zero selects FP64.","LB0 is required and supplies ValidCol. Omitted LB1 selects ValidRow=1. Omitted LB2 selects Col=ValidCol. Every present dimension must be nonzero.","RMode zero selects RTZ for floating-to-integer conversion and RNE for every other conversion that requires rounding. For identical FP16, BF16, FP32, or FP64 operation types, an explicit nonzero accepted RMode selects round-to-integral; omitted B.DATR and present RMode zero retain ordinary conversion. Sat zero disables saturation and Canonicalize zero selects an ordinary public source.","Omitted B.DATR selects Layout=NORM and PadValue=Null. Explicit PadValue codes 00, 01, 10, and 11 select Zero, Max, Min, and Null.","For an E8M0 destination, RMode rounds the base-two exponent. Exact powers of two are exact; Sat selects finite endpoint clamp versus 0xFF for finite range overflow or underflow."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.VEC TCVT, SrcDataType; B.DATR DstDataType, RMode, Sat, Canonicalize, Layout, PadValue (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP"],"exceptions":["Malformed bindings, missing or zero dimensions, type, shape, capacity, layout, canonicalization, encoding, or definedness mismatch raises Fault_TileLegality before destination allocation or payload effects.","Reserved selector, DataType, or Layout encodings raise the corresponding instruction or Tile legality fault before effects.","CompleteBundleAtWithAcceptedApplicabilityRules supplies restart and completion behavior after an accepted operation.","For conversion to an E8M0 destination, zero, negative values, and NaNs produce 0xFF with NV. Positive infinity follows the overflow rule. Finite values below 2^-127 or above 2^127 produce 0xFF when Sat=0 or clamp to 0x00/0xFE when Sat=1, with UF/OF plus NX.","For identical FP16, BF16, FP32, or FP64 operation types, explicit RTO is illegal and raises Fault_TileLegality during complete preflight before allocation or effects; PE_MASK=0000 retains strict-no-op precedence."],"field_contracts":{"BSTART.DataType":{"ref":"PTO-FIELD-BLOCK-DATATYPE"},"B.DATR.DataType":{"ref":"PTO-FIELD-BLOCK-DATATYPE"}},"field_zero_meanings":{"B.DATR.DataType":"FP64; DTYPE_NONE, not zero, requests inheritance.","B.DATR.Layout":"NORM.","B.DATR.RMode":"TCVT operation default.","B.DATR.Sat":"Saturation disabled.","B.DATR.Canonicalize":"Ordinary public source.","B.DATR.PadValueOrByteId":"Zero padding when B.DATR is present; omission selects Null."},"legality":["TCVT is selected only by VEC Mode 0 Function 27 and has no standalone opcode.","Exactly one terminating Local B.IOT supplies one source and one newly allocated destination. B.IOR, B.IOS, a second source, and a second binding are illegal.","For ordinary layouts, source and destination have equal Row, Col, ValidRow, and ValidCol. For a CUBE_M16 or CUBE_M32 source, the destination preserves the same CUBE layout and ValidRow/ValidCol, while Row, Col, CELL count, capacity, and packing independently match the destination DataType.","TCVT legal pairs are profile-scoped: FP32/FP16/BF16 <-> E2M1X2/E1M2X2; FP16/BF16 <-> E6M2; RCPE6M2 -> FP16/BF16. No pair contains HiF4X2, and RCPE6M2 has no destination encoding. Reserved five-bit DataType codes reject before effects.","Every assigned Layout code has executable indexing. The source descriptor matches the transform source layout and the destination descriptor matches its target layout; CUBE_M16 and CUBE_M32 conversions retain the source layout.","Canonicalize=1 is reserved-illegal before effects. CUBE_M16 and CUBE_M32 sources with Canonicalize=0 preserve the source layout while the destination independently derives its geometry from the destination DataType. An ordinary source requires Canonicalize=0.","Every active valid source coordinate is defined and contains a valid encoding; without an execution mask, every valid coordinate is active. Inactive source coordinates may be undefined and are not read or used to accumulate numeric status. Inactive destination coordinates follow the selected ExecutionMask MERGE/ZERO policy. PE_MASK=0000 is a strict no-op before schema, descriptor, allocation, or payload checks.","Under the named hardware profile, an E8M0 destination accepts exactly FP16, BF16, or FP32 sources. E8M0 as a source accepts exactly FP16, BF16, or FP32 destinations; 0x00..0xFE denote powers of two and 0xFF produces the target canonical quiet NaN without NV. Every other E8M0 pair rejects before destination allocation.","The BSTART DataType is the TCVT source operation interpretation, not necessarily the source backing DataType. RowMajor and CUBE_M16/M32 sources may differ only when backing and operation types are non-packed, equal-width, and carrier-compatible; the operation view never mutates the backing descriptor. The destination backing type is the resolved B.DATR destination type.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage.","For identical FP16, BF16, FP32, or FP64 source and destination operation types, explicit nonzero RNE, RTZ, RTM, RTP, RNA, and RHB round active finite values to integer-valued results in the same floating type. RMode zero retains ordinary conversion. Explicit RTO rejects before destination allocation."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"new typed and laid-out Local destination"},{"field":"source0","role":"persistent Local source"},{"field":"numeric_control","role":"resolved rounding and saturation"}],"ordering":["Complete schema, type, logical geometry, layout, canonicalization, capacity, encoding, and definedness preflight precedes the source snapshot and destination allocation.","Converted payload, numeric status, padding definedness, public representation state, and destination descriptor publish atomically.","The same-type floating RTO applicability rejection is part of complete TCVT preflight and precedes destination allocation, numeric status updates, and payload publication; PE_MASK=0000 remains an earlier strict no-op."],"standalone_opcode":false,"state_effects":["Snapshot the persistent source and convert each active valid logical element under the resolved rounding and saturation controls. Inactive coordinates use the selected ExecutionMask MERGE/ZERO destination policy without reading source payload or accumulating numeric status. Write each result at the corresponding logical coordinate in the destination layout.","Define or undefine every physical padding coordinate according to PadValue and publish the destination; ordinary conversions use the resolved public layout, while CUBE_M16 and CUBE_M32 conversions retain the source CUBE layout.","The source may alias the destination; execution observes the complete pre-execution source snapshot.","For a supported conversion to an E8M0 destination, map the rounded base-two exponent to code exponent+127 and accumulate exact NV/UF/OF/NX status before atomic publication.","For conversions in the common scalar conversion domain, TCVT uses the same deterministic result and flags as scalar conversion, except that identical FP16, BF16, FP32, or FP64 operation types with explicit nonzero accepted RMode follow the TCVT-only round-to-integral rule below. Scalar conversions and all other TCVT pairs retain common-conversion parity.","For identical FP16, BF16, FP32, or FP64 operation types with an explicit nonzero accepted RMode, round active finite values to an integer-valued result in the same format, set NX only for nonintegral finite inputs, preserve signed zero and infinity, and use common NaN canonicalization and signaling-NaN NV behavior. Other TCVT pairs and scalar conversions retain common-conversion parity."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-NUMERIC-E8M0-CONVERSION","PTO-TILE-MODEL-NUMERIC-REFERENCE-CONVERSION","PTO-TILE-MODEL-NUMERIC-TCVT-CONVERSION","PTO-TILE-MODEL-NUMERIC-FORMATS"],"engine":"VEC","id":"PTO-TILE-TCVT","mnemonic":"TCVT","summary":"Convert every active valid source element to a separately typed and laid-out Local destination; explicit same-type floating rounding can produce an integer-valued result in that format.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TCVT-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TCVT MUST distinguish assigned Tile DataTypes from legal source/destination
// profiles, MUST distinguish omitted or
// DTYPE_NONE destination type from encoded FP64, MUST execute every assigned
// Layout transformation, and MUST reject Canonicalize=1 before destination
// allocation or payload effects.
// For CUBE_M16/M32 matrix sources with Layout=NORM and Canonicalize=0,
// TCVT MUST preserve the CUBE layout and valid shape while deriving the
// destination physical shape, CELL count, and minimum TSize from the
// destination DataType. LB0/LB1 MUST match the source valid shape and the
// effective value of LB2 MUST be one, whether omitted or explicitly supplied.
// Violations MUST raise Fault_TileLegality before allocation.
// After that preflight, an insufficient destination TSize MUST raise
// Fault_TileAllocation without destination effects. Under the
// named hardware profile an E8M0 destination MUST accept only FP16, BF16, or
// FP32 sources and MUST apply PTO-TCVT-E8M0-001 exactly.
// For ordinary RowMajor conversions, omitted LB2 MUST select Col=ValidCol.
// For conversions in the explicitly admitted ordinary odd-column
// profiles (FP32, FP16, BF16, E2M1X2, and E1M2X2), TSize is a capacity upper
// bound: the destination MUST retain the source physical Row and Col, and its
// complete row-local storage MUST fit the selected capacity. Legacy
// power-of-two-column profiles retain the exact full-capacity row rule.
// For an ordinary non-packed source, the BSTART source operation type MAY differ
// from the backing type only when both types are non-packed, equal-width, and
// carrier-compatible. This operation-view rule also applies to CUBE_M16/M32
// without mutating the source descriptor. The destination backing type MUST
// equal the resolved destination operation type. RMode zero MUST select RTZ
// when the source operation type is floating and the destination operation
// type is integer, and RNE otherwise.
// Every source/destination pair in the shared scalar twelve-type set MUST
// apply PTO-COMMON-CONVERSION-001 with the resolved RMode and Sat, except
// for the same-type floating specialization below, which is owned only by
// this TCVT contract. Scalar conversion and every other TCVT pair retain the
// common conversion result and flag rules.
// For TCVT whose SourceOperationDataType and DestinationOperationDataType
// are the same FP16, BF16, FP32, or FP64 type, an explicitly selected
// nonzero B.DATR.RMode of RNE, RTZ, RTM, RTP, RNA, or RHB MUST round each
// active valid finite source value to the selected mathematical integer and
// encode that integer in the same floating type. RMode zero, including an
// omitted B.DATR or a present zero field, MUST retain ordinary same-type
// floating conversion. This selection uses the operation types, not equal
// width or the source backing type. Explicit RTO MUST raise
// Fault_TileLegality during complete schema preflight, before allocation or
// effects; PE_MASK=0000 retains its earlier strict-no-op precedence.
// An already-integral finite value and signed zero MUST retain their source
// encoding without new flags. A finite nonintegral value MUST set NX and
// MUST NOT set OF, UF, or NV solely due to this rounding; a negative value
// rounded to zero MUST produce negative zero. Same-type infinities MUST be
// preserved without new flags. NaNs MUST use the common TCVT canonicalize
// and quieting behavior, including NV for signaling NaNs. Subnormals MUST
// participate without implicit flushing. The mathematical integer has no
// S32/S64 range bound or intermediate integer Tile. Sat MUST NOT change the
// finite result of this specialization.
// When an explicit CUBE execution mask is present, only active valid source
// coordinates MUST be defined and encoding-valid. Inactive source payload
// MUST NOT be read or contribute numeric flags; inactive destination
// coordinates MUST follow the common ExecutionMask MERGE/ZERO policy. Without
// an execution mask, every valid source coordinate is active.
// TCVT MUST accept ordered pairs within the sixteen-type common conversion
// domain and integer-to-integer pairs including S4X2 and U4X2. Only the named
// packed, E6M2, RCPE6M2, and E8M0 profiles also apply. Other pairs MUST
// raise Fault_TileLegality during preflight. E2M1X2 and E1M2X2 convert only
// to or from FP32, FP16, and BF16, in adjacent logical column pairs with an odd
// terminal column represented as [valid | padding]. HiF4X2 is not a legal
// TCVT source or destination. E6M2 is legal only with FP16/BF16, RCPE6M2 is
// source-only to FP16/BF16, and no conversion to RCPE6M2 is defined.
// E8M0 is legal only with FP16, BF16, and FP32. As a source, each code
// 0x00..0xFE denotes 2^(code-127),
// while 0xFF produces the target canonical quiet NaN without NV.
// NDF-END: PTO-TCVT-CONTRACT-001
readonly func TCVTOperation() => TileOperation
begin
    return TileOperation_TCVT;
end;
pure func TCVTDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return ReferenceCommonConversionTypeSupported(data_type) ||
           TileDataTypeIsInteger(data_type) ||
           data_type == TileDataType_E2M1X2 ||
           data_type == TileDataType_E1M2X2 ||
           data_type == TileDataType_E6M2 ||
           data_type == TileDataType_RCPE6M2 ||
           data_type == TileDataType_E8M0;
end;

pure func TCVTDestinationDataType(
    source_type: TileDataType,
    data_type_field_present: boolean,
    data_type_code: bits(5)) => TileDataType
begin
    if data_type_field_present && BundleDataTypeConcrete(data_type_code) then
        return BundleTileDataType(data_type_code);
    end;
    return source_type;
end;

pure func TCVTDefaultRounding(
    source_type: TileDataType,
    destination_type: TileDataType) => NumericRoundingMode
begin
    if TileDataTypeIsFloating(source_type) &&
       TileDataTypeIsInteger(destination_type) then
        return NumericRound_RTZ;
    end;
    return NumericRound_RNE;
end;

func ExecuteTCVT(
    destination: TileIndex,
    source: TileIndex,
    control: NumericExecutionControl)
begin
    assert TileOperandsLegal_TCVT(destination, source, control);
    TCVT(destination, source, control);
end;

readonly func TCVTHandler() => TileSemanticHandler
begin
    return TileHandler_TCVT;
end;

func TCVTToValue(destination: TileOutputValueTarget, source: TileIndex,
                 control: NumericExecutionControl) => TileInfo
begin
    // DOC-BEGIN: decode
    let zero_packed_tile_elements = ZeroPackedTileDefinedElements();
    var result = destination.value;
    let source_tile = _Tiles[[source]];
    let source_operation_type = if BundleTileOperationSelected() &&
        _BundleOperation.data_type_valid then TileDataTypeFromEncoding(
            _BundleOperation.data_type as TileDataTypeEncoding)
        else source_tile.data_type;
    assert result.valid_rows == source_tile.valid_rows;
    assert result.valid_columns == source_tile.valid_columns;
    if TileLayoutIsCube(source_tile.layout) then
        assert result.layout == source_tile.layout;
    else
        assert result.rows == source_tile.rows;
        assert result.columns == source_tile.columns;
    end;
    // DOC-END: decode

    // DOC-BEGIN: operation
    var conversion_flags = Zeros{5};
    result.defined_elements = Zeros{PTO_MODEL_TILE_ELEMENTS};
    result.defined_valid_elements = 0;
    result.packed_defined_elements = zero_packed_tile_elements;
    result.contents_defined = FALSE;
    for row = 0 to source_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to source_tile.valid_columns - 1 looplimit 65536 do
            let destination_element = TileLogicalLinearIndex(result,
                row as integer {0..65535}, column as integer {0..65535});
            if BundleExecutionMaskActiveAt(
                   source_tile.layout, row as integer {0..65535},
                   column as integer {0..65535}) then
                let source_element = TileLogicalLinearIndex(source_tile,
                    row as integer {0..65535}, column as integer {0..65535});
                let source_value = TileReadLogicalElement(
                    source_tile, source_element);
                var converted: Word = source_value;
                var flags: bits(5) = Zeros{5};
                if TCVTExplicitRoundIntegralSelected(
                       source_operation_type, result.data_type) then
                    (converted, flags) = ReferenceTCVTRoundIntegral(
                        source_value, source_operation_type,
                        control.rounding_mode, control.saturating);
                elsif (source_operation_type == TileDataType_E8M0 ||
                    source_operation_type == TileDataType_E2M1X2 ||
                    source_operation_type == TileDataType_E1M2X2 ||
                    result.data_type == TileDataType_E2M1X2 ||
                    result.data_type == TileDataType_E1M2X2 ||
                    source_operation_type == TileDataType_E6M2 ||
                    result.data_type == TileDataType_E6M2 ||
                    source_operation_type == TileDataType_RCPE6M2) &&
                   HardwareTCVTTypePairSupported(source_operation_type,
                       result.data_type) then
                    (converted, flags) = ReferenceTCVTConvert(source_value,
                        source_operation_type, result.data_type, control);
                else
                    (converted, flags) = TileConvertValue(source_value,
                        source_operation_type, result.data_type, control);
                end;
                result = TileInfoWithLogicalElement(
                    result, destination_element, converted);
                conversion_flags = conversion_flags OR flags;
            else
                result = TileInfoWithLogicalElement(
                    result, destination_element,
                    BundleExecutionMaskDestinationValue(
                        source_tile.layout, row as integer {0..65535},
                        column as integer {0..65535}, Zeros{PTO_XLEN}));
            end;
        end;
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, CurrentBundlePadValue());
    RecordNumericStatusFlags(conversion_flags);
    return result;
    // DOC-END: operation
end;

func TCVT(destination: TileIndex, source: TileIndex,
          control: NumericExecutionControl)
begin
    let target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = TCVTToValue(target, source, control);
end;
