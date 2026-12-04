// PTO-UNIT: {"id":"PTO-BLOCK-MODEL-DISPATCH-TGPR2T-SCHEMA","surface":"block","classification":["model","dispatch","tgpr2t-schema"],"depends_on":["PTO-BLOCK-MODEL-DISPATCH-SCALAR-SCHEMA","PTO-TILE-MODEL-EXECUTION-PREDICATE-CARRIERS"]}
// NDF-BEGIN: PTO-BLOCK-MODEL-DISPATCH-TGPR2T-SCHEMA-001
// ndf: kind=contract level=L1 layer=block status=accepted
// Participating TGPR2T MUST consume exactly two contiguous source-only B.IOR
// records (3+1), one terminating destination B.IOT, and one exact shape pair.
// A zero-mask B.IOT MAY retire between the two B.IOR records. If the records
// are separated, a participating B.IOT MUST reject before binding. LB1/LB0
// is 32/4 for CUBE_M32 or 16/8 for CUBE_M16. LB2 MUST have its default value one.
// Wrong-split, surplus, or destination-bearing forms reject before allocation,
// source reads, or publication.
// NDF-END: PTO-BLOCK-MODEL-DISPATCH-TGPR2T-SCHEMA-001

readonly func SelectedBundleClosedTGPR2TSchemaLegal(
    operation: integer {0..PTO_TILE_OPERATION_COUNT-1}) => boolean
begin
    if TileOperationOfIndex(operation) != TileOperation_TGPR2T then
        return TRUE;
    end;
    if BundleTileBindingCount() != 1 ||
       BundleSharedBindingCount() != 0 ||
       UInt(_BundleDimensions[[2]]) != 1 then
        return FALSE;
    end;
    let binding = _BundleTileBindings[[0]];
    let execution_mask_tile = _BundleExecutionMask.valid &&
        _BundleExecutionMask.carrier == BundleExecutionMask_PredicateTile;
    let rows = UInt(_BundleDimensions[[1]]);
    let columns = UInt(_BundleDimensions[[0]]);
    let shape_legal = (rows == 32 && columns == 4) ||
        (rows == 16 && columns == 8);
    return shape_legal && binding.destination_valid &&
           !binding.destination_allocated_by_bundle &&
           BundleTileDestinationSizeLegal(0) &&
           (binding.source0_valid == execution_mask_tile) &&
           !binding.source1_valid &&
           (!execution_mask_tile ||
            _BundleExecutionMask.predicate_source_ordinal == 0) &&
           binding.last &&
           TileDataTypeFromEncoding(
               CurrentBundleTileOperationDataTypeCode()
                   as TileDataTypeEncoding) == TileDataType_U8 &&
           BundleOperationGPRBindingValuesLegal(operation) &&
           TileTGPR2TRModeLegal(_BundleDataAttributes.rounding_mode) &&
           TileTGPR2TPadLegal();
end;

readonly func DecodedBundleCommandKeepsTGPR2TStreamLegal(
    instruction: bits(64), form: integer {0..PTO_COMMAND_FORM_COUNT-1})
    => boolean
begin
    let handler = CommandHandlerOfForm(form);
    let zero_participation = handler == CommandHandler_BindBundleTileIO &&
        PEMaskOfPEMode(DecodeCommandOperandRaw(
            instruction, form, CommandField_PEMode)[2:0]) == Zeros{4};
    return _BundleZeroParticipationSeen ||
           !BundleTGPR2TSelected() ||
           !_BundleScalarBindings[[0]].valid ||
           _BundleScalarBindings[[1]].valid ||
           handler == CommandHandler_BindBundleScalarIO ||
           zero_participation;
end;

readonly func BundleTGPR2TScalarBindingsReadyForDestination() => boolean
begin
    return _BundleScalarBindings[[0]].valid &&
           _BundleScalarBindings[[1]].valid &&
           BundleScalarBindingImmediatelyFollowsFirst(
               _BundleScalarBindings[[1]].command_pc);
end;
