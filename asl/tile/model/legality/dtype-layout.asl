// PTO-UNIT: {"id":"PTO-TILE-MODEL-LEGALITY-DTYPE-LAYOUT","surface":"tile","classification":["model","legality","dtype-layout"],"depends_on":["PTO-TILE-MODEL-LEGALITY-DESCRIPTOR-SHAPE"]}
// NDF-BEGIN: PTO-LOCAL-TILE-B64-APPLICABILITY-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// Applicable Local Tile operations MUST admit their 64-bit counterparts:
// FP64 for floating operations, S64/U64 for integer operations, and raw b64
// for carrier operations. CUBE_M32 b64 operands MUST use the double-CELL
// mapping while preserving logical shape, source snapshots, definedness,
// per-element masks and complete publication. Existing operation-kind and
// explicit narrow tuple contracts remain authoritative; layout support MUST
// NOT imply a new Matrix/MX arithmetic or fixed-width atomic contract.
// NDF-END: PTO-LOCAL-TILE-B64-APPLICABILITY-001

pure func TileTeplRawCarrierTypeSupported(data_type: TileDataType) => boolean
begin
    // PTO-v0 TEPL operates over the raw XLEN carrier for every architectural
    // tile type. Target numeric interpretation, rounding, saturation, and
    // exceptional values remain Stage 5 profile obligations.
    case data_type of
        when TileDataType_FP64, TileDataType_FP32, TileDataType_TF32,
             TileDataType_HF32, TileDataType_FP16, TileDataType_BF16,
             TileDataType_HiF8, TileDataType_E4M3, TileDataType_E5M2,
             TileDataType_E3M2, TileDataType_E2M3,
             TileDataType_E2M1X2, TileDataType_E1M2X2,
             TileDataType_E8M0, TileDataType_HiF4X2,
             TileDataType_S64, TileDataType_S32, TileDataType_S16,
             TileDataType_S8, TileDataType_S4X2,
             TileDataType_U64, TileDataType_U32, TileDataType_U16,
             TileDataType_U8, TileDataType_U4X2 => return TRUE;
        otherwise => return FALSE;
    end;
end;

// Operation types describe the interpretation and execution carrier for the
// selected operation.  A stored Tile descriptor may use a different dtype only
// when the physical element width is unchanged.
// NDF-BEGIN: PTO-TILE-CARRIER-REINTERPRETATION-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// Cross-type source interpretation is scoped to the instruction families that
// explicitly select an operation DataType. It MUST require equal element width
// and MUST exclude packed types; exact backing/operation type identity remains
// legal. Comparison/select retain their existing operation-view rules, and
// TCVT retains its existing CUBE_M16/M32 operation-view rules.
// TROWEXPAND*/TCOLEXPAND* additionally interpret each source's unchanged raw
// backing carrier as the selected source operation DataType when widths match.
// Arithmetic/EXPDIF validate under that operation type; COPY uses raw bits.
// Expansion sources are not retagged and no numeric conversion occurs.
// The twelve TROW and TCOL reduction instructions also interpret each
// persistent numeric source backing through the selected BSTART operation
// DataType when the unchanged TileCarrierWidthCompatible relation admits it.
// Every valid source coordinate is defined and encoding-valid under the
// operation type, and every coordinate participates in the full reduction.
// Local CUBE ExecutionMask is unsupported for reductions; an encoded carrier
// or model-injected mask state rejects before effects. Reduction identities,
// numeric steps, comparisons, and status use the operation type. RCPE6M2 is
// forbidden as a reduction backing, and sources are not retagged or converted.
// An active bundle with no resolvable BSTART operation type MUST reject rather
// than substituting the source backing type. Direct semantic wrappers use
// deterministic operation-specific fallbacks: TCMP left backing, TCMPS source
// backing, TSEL/TSELS destination backing, and reductions' source backing only
// when no Local CUBE ExecutionMask state is valid.
// NDF-END: PTO-TILE-CARRIER-REINTERPRETATION-001
pure func TileCarrierWidthCompatible(
    stored_type: TileDataType, operation_type: TileDataType) => boolean
begin
    if stored_type == operation_type then return TRUE; end;
    // RCPE6M2 is a source-only derived interpretation. It may consume the
    // same raw eight-bit carrier as E6M2, but ordinary same-width carriers do
    // not acquire the reciprocal interpretation.
    if operation_type == TileDataType_RCPE6M2 then
        return stored_type == TileDataType_E6M2;
    end;
    return !TileDataTypeIsFourBit(stored_type) &&
           !TileDataTypeIsFourBit(operation_type) &&
           TileElementBits(stored_type) == TileElementBits(operation_type);
end;

readonly func ResolveTileCarrierOperationType(
    source_backing_type: TileDataType) => (boolean, TileDataType)
begin
    let (operation_type_valid, operation_type) =
        ResolveBundleEffectiveDataType();
    if operation_type_valid then return (TRUE, operation_type); end;
    if !_BundleOperation.valid &&
       !_BundleDataAttributes.data_type_present then
        return (TRUE, source_backing_type);
    end;
    return (FALSE, source_backing_type);
end;

readonly func ResolveTileSelectedOperationType(
    direct_fallback_type: TileDataType) => (boolean, TileDataType)
begin
    if BundleTileOperationSelected() &&
       _BundleOperation.data_type_valid &&
       BundleDataTypeConcrete(_BundleOperation.data_type) then
        return (TRUE, TileDataTypeFromEncoding(
            _BundleOperation.data_type as TileDataTypeEncoding));
    end;
    if !BundleIsActive() && !_BundleOperation.valid then
        return (TRUE, direct_fallback_type);
    end;
    return (FALSE, direct_fallback_type);
end;

pure func TileOperationUsesSourceBackingDestination(
    operation: TileOperation) => boolean
begin
    return operation == TileOperation_TMOV;
end;

// Stage 4 carrier-only operations use the concrete dtype's physical byte
// width.  Packed X2 formats have a one-byte storage class but retain their
// baseline nibble semantics and are deliberately excluded here.
pure func TileCarrierOnlyDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return !TileDataTypeIsFourBit(data_type) &&
           TileElementBytes(data_type) <= 8;
end;

// These operations already have a packed-X2 baseline.  Preserve that
// baseline while admitting only the new non-packed B8/B16/B32 carrier set;
// Issue #371 adds B64 carriers with the M32 double-CELL mapping.
pure func TileCarrierOrPackedBaselineDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return TileCarrierOnlyDataTypeSupported(data_type) ||
           TileDataTypeIsFourBit(data_type);
end;

// Move24 operations accept every assigned Tile DataType except HiF4X2.
// Keep that exact architectural exclusion independent of the narrower
// Stage-4 carrier helper used by other raw-carrier operations.
pure func TileCarrierOrMove24BaselineDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return TileMove24DataTypeSupported(data_type);
end;

pure func TileRegularTLSUDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return TileTeplRawCarrierTypeSupported(data_type);
end;

pure func TileVecArithmeticDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    case data_type of
        when TileDataType_FP64, TileDataType_FP32, TileDataType_TF32,
             TileDataType_HF32, TileDataType_FP16, TileDataType_BF16,
             TileDataType_E4M3, TileDataType_E5M2,
             TileDataType_S64, TileDataType_S32, TileDataType_S16,
             TileDataType_S8, TileDataType_U64, TileDataType_U32,
             TileDataType_U16, TileDataType_U8 => return TRUE;
        otherwise => return FALSE;
    end;
end;

pure func TileA9DataTypeSupported(
    data_type: TileDataType) => boolean
begin
    case data_type of
        when TileDataType_FP64, TileDataType_S64, TileDataType_U64,
             TileDataType_S32, TileDataType_U32,
             TileDataType_FP32, TileDataType_S16,
             TileDataType_U16, TileDataType_FP16,
             TileDataType_BF16, TileDataType_S8,
             TileDataType_U8 => return TRUE;
        otherwise => return FALSE;
    end;
end;

pure func TileA7DataTypeSupported(
    data_type: TileDataType) => boolean
begin
    case data_type of
        when TileDataType_FP64, TileDataType_S64, TileDataType_U64,
             TileDataType_S32, TileDataType_U32,
             TileDataType_FP32, TileDataType_S16,
             TileDataType_U16, TileDataType_FP16,
             TileDataType_BF16 => return TRUE;
        otherwise => return FALSE;
    end;
end;

pure func TileF3DataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return data_type == TileDataType_FP64 ||
           data_type == TileDataType_FP16 ||
           data_type == TileDataType_FP32 ||
           data_type == TileDataType_BF16;
end;

pure func TileFloatingElementwiseDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return data_type == TileDataType_FP64 ||
           data_type == TileDataType_FP32 ||
           data_type == TileDataType_TF32 ||
           data_type == TileDataType_HF32 ||
           data_type == TileDataType_FP16 ||
           data_type == TileDataType_BF16 ||
           data_type == TileDataType_E4M3 ||
           data_type == TileDataType_E5M2;
end;

pure func TileI6DataTypeSupported(
    data_type: TileDataType) => boolean
begin
    case data_type of
        when TileDataType_S64, TileDataType_U64,
             TileDataType_S32, TileDataType_U32,
             TileDataType_S16, TileDataType_U16,
             TileDataType_S8, TileDataType_U8 => return TRUE;
        otherwise => return FALSE;
    end;
end;

pure func TileTNegDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return data_type == TileDataType_FP64 || data_type == TileDataType_S64 ||
           data_type == TileDataType_U64 || data_type == TileDataType_S32 ||
           data_type == TileDataType_S16 || data_type == TileDataType_S8 ||
           data_type == TileDataType_FP32 || data_type == TileDataType_FP16 ||
           data_type == TileDataType_BF16;
end;

pure func TileTReluDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return data_type == TileDataType_FP64 || data_type == TileDataType_S64 ||
           data_type == TileDataType_U64 || data_type == TileDataType_FP16 ||
           data_type == TileDataType_BF16 || data_type == TileDataType_FP32 ||
           data_type == TileDataType_S32;
end;

pure func TileArgReductionSourceDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return TileA9DataTypeSupported(data_type);
end;

pure func TileFusedMultiplyAddDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return data_type == TileDataType_FP64 || data_type == TileDataType_S64 ||
           data_type == TileDataType_U64 || data_type == TileDataType_FP16 ||
           data_type == TileDataType_FP32 || data_type == TileDataType_BF16;
end;

pure func TileMove24DataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return data_type != TileDataType_HiF4X2;
end;

pure func TileFillPadDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    return TileVecArithmeticDataTypeSupported(data_type);
end;

pure func TileImg2ColDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    case data_type of
        when TileDataType_FP32, TileDataType_FP16,
             TileDataType_BF16, TileDataType_S32,
             TileDataType_S16, TileDataType_S8,
             TileDataType_U32, TileDataType_U16,
             TileDataType_U8 => return TRUE;
        otherwise => return FALSE;
    end;
end;

func AssertTileBinaryValueOperands(
    op: TileBinaryOperation, destination_tile: TileInfo,
    left_tile: TileInfo, right_tile: TileInfo)
begin
    let operation_type = destination_tile.data_type;
    assert left_tile.allocated && right_tile.allocated;
    // Operand legality has already checked compatible source geometry.
    // The transient writer may be narrower than the unchanged parent.
    assert destination_tile.valid_rows == left_tile.valid_rows &&
           destination_tile.valid_columns == left_tile.valid_columns &&
           destination_tile.layout == left_tile.layout;
    assert !TileLayoutIsCube(destination_tile.layout) ||
           destination_tile.storage_kind == TileStorage_PredicateCell ||
           TileCubeDescriptorLegal(destination_tile);
    assert TileCarrierWidthCompatible(left_tile.data_type, operation_type);
    assert TileCarrierWidthCompatible(right_tile.data_type, operation_type);
    assert (op != TileBinary_SHL && op != TileBinary_SHR) ||
           TileDataTypeIsInteger(right_tile.data_type);
end;

pure func TileBinaryUsesClosedElementwiseContract(
    operation: TileBinaryOperation) => boolean
begin
    return operation == TileBinary_ADD ||
           operation == TileBinary_SUB ||
           operation == TileBinary_MUL ||
           operation == TileBinary_DIV ||
           operation == TileBinary_REM ||
           operation == TileBinary_MAX ||
           operation == TileBinary_MIN ||
           operation == TileBinary_AND ||
           operation == TileBinary_OR ||
           operation == TileBinary_XOR ||
           operation == TileBinary_SHL ||
           operation == TileBinary_SHR;
end;

pure func TileExpdifTypePairLegal(
    source_operation_type: TileDataType,
    destination_type: TileDataType) => boolean
begin
    return (source_operation_type == TileDataType_FP64 &&
            destination_type == TileDataType_FP64) ||
           (source_operation_type == TileDataType_FP16 &&
            (destination_type == TileDataType_FP16 ||
             destination_type == TileDataType_FP32)) ||
           (source_operation_type == TileDataType_BF16 &&
            (destination_type == TileDataType_BF16 ||
             destination_type == TileDataType_FP32)) ||
           (source_operation_type == TileDataType_FP32 &&
            destination_type == TileDataType_FP32);
end;

// The closed elementwise family is also defined for Local CUBE M16/M32.
// CUBE_N8 remains a matrix/transport layout and is not an elementwise class.
pure func TileElementwiseLayoutSupported(layout: TileLayout) => boolean
begin
    return layout == TileLayout_RowMajor ||
           layout == TileLayout_CUBE_M16 ||
           layout == TileLayout_CUBE_M32;
end;

pure func TileVecScalarIntegerDataTypeSupported(
    data_type: TileDataType) => boolean
begin
    case data_type of
        when TileDataType_S64, TileDataType_S32, TileDataType_S16,
             TileDataType_S8, TileDataType_U64, TileDataType_U32,
             TileDataType_U16, TileDataType_U8 => return TRUE;
        otherwise => return FALSE;
    end;
end;

pure func TileBinaryDataTypeSupported(
    operation: TileBinaryOperation,
    data_type: TileDataType) => boolean
begin
    // Exact mnemonic domains remain closed; storage widening must not admit
    // unrelated compact formats that their operation owner rejects.
    if operation == TileBinary_SUB || operation == TileBinary_MIN ||
       operation == TileBinary_MAX then return TileA9DataTypeSupported(data_type); end;
    if operation == TileBinary_MUL || operation == TileBinary_REM then
        return TileA7DataTypeSupported(data_type);
    end;
    // EXPDIF belongs only to ExecuteTileExpdif and never to generic binary or
    // Tile-scalar execution.
    if operation == TileBinary_EXPDIF then return FALSE; end;
    if operation == TileBinary_AND ||
       operation == TileBinary_OR ||
       operation == TileBinary_XOR then
        return TileVecScalarIntegerDataTypeSupported(data_type);
    end;
    if operation == TileBinary_SHL || operation == TileBinary_SHR then
        return TileVecScalarIntegerDataTypeSupported(data_type);
    end;
    return TileVecArithmeticDataTypeSupported(data_type);
end;

pure func TileScalarBinaryDataTypeSupported(
    operation: TileBinaryOperation, data_type: TileDataType) => boolean
begin
    if operation == TileBinary_ADD then
        return TileA9DataTypeSupported(data_type);
    elsif operation == TileBinary_DIV then
        return TileA7DataTypeSupported(data_type);
    end;
    return TileBinaryDataTypeSupported(operation, data_type);
end;

readonly func TileLogicalShapeMatch(left: TileIndex, right: TileIndex) => boolean
begin
    return TileDescriptorLegal(left) && TileDescriptorLegal(right) &&
           _Tiles[[left]].rows == _Tiles[[right]].rows &&
           _Tiles[[left]].columns == _Tiles[[right]].columns &&
           _Tiles[[left]].valid_rows == _Tiles[[right]].valid_rows &&
           _Tiles[[left]].valid_columns == _Tiles[[right]].valid_columns &&
           _Tiles[[left]].layout == _Tiles[[right]].layout;
end;

readonly func TileShapeAndTypeMatch(left: TileIndex, right: TileIndex) => boolean
begin
    return TileLogicalShapeMatch(left, right) &&
           _Tiles[[left]].storage_kind == _Tiles[[right]].storage_kind &&
           _Tiles[[left]].data_type == _Tiles[[right]].data_type;
end;
