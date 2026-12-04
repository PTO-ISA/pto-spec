// PTO-UNIT: {"classification":["model","dispatch","cube-tmatmul"],"depends_on":["PTO-BLOCK-MODEL-DISPATCH-CUBE-DESTINATION","PTO-BLOCK-MODEL-DISPATCH-CUBE-TMATMUL-WRITER-VALUES","PTO-BLOCK-MODEL-DISPATCH-MATRIX-SCALE","PTO-BLOCK-MODEL-DISPATCH-SHARED-CUBE-MATRIX","PTO-BLOCK-MODEL-FAULTS-ROLLBACK","PTO-BLOCK-MODEL-OPERANDS-LOCAL-GENERATION-CUBE-VALIDATION","PTO-BLOCK-MODEL-OPERANDS-LOCAL-GENERATION-CUBE-WRITER-EFFECTS","PTO-TILE-MODEL-EXECUTION-CUBE","PTO-TILE-MODEL-EXECUTION-CUBE-VALUE","PTO-TILE-MODEL-EXECUTION-INTERNAL-ACCUMULATOR","PTO-TILE-MODEL-LEGALITY-MATRIX-OPERANDS"],"id":"PTO-BLOCK-MODEL-DISPATCH-CUBE-TMATMUL","surface":"block"}
// NDF-BEGIN: PTO-CUBE-ACCUMULATOR-OUTPUT-001
// ndf: kind=contract level=L1 layer=block status=accepted
// Every Matrix ACC form MUST bind explicit C and D. C's encoded relative
// selector MUST differ from zero-extended DstTile before any effects, and
// direct Tile calls MUST use different C/D TileIndex values. C MUST remain the
// read-only accumulator input while D, reductions, and numeric status publish
// atomically. Its payload lifetime MUST follow B.IOT; rejection MUST NOT complete
// last-use. CCTRL[1] MAY hint transparent cache use or prefetch of C. CCTRL[0]
// selects raw accumulator-type D and MAY hint cache replacement with identical D.
// NDF-END: PTO-CUBE-ACCUMULATOR-OUTPUT-001
// NDF-BEGIN: PTO-CUBE-GROUP-M-DISTRIBUTION-001
// ndf: kind=contract level=L1 layer=block status=accepted
// Every cooperative Local-A/Shared-B or Shared-A/Shared-B TMATMUL form MUST
// interpret LB0 as Core-total group_M in 1..128 and MUST use PE_MASK=1111.
// group_M<=64 selects M_per_PE=16; group_M>=65 selects M_per_PE=32; PE i owns
// valid_M=clamp(group_M-i*M_per_PE,0,M_per_PE). A zero-row PE MUST retain
// structural, collective, and Shared preflight while suppressing all
// compute-only Local resolution, dependency, subview, alias, allocation,
// generation, payload, parameter, and output effects. TGEMV remains Local-only.
// NDF-END: PTO-CUBE-GROUP-M-DISTRIBUTION-001
readonly func BundleCubeMatrixSelected() => boolean
begin
    return _BundleOperation.valid &&
           _BundleOperation.operation_class == BundleOperation_TileMatrix &&
           _BundleOperation.selector_valid &&
           TileMatrixFunctionAssigned(
               UInt(_BundleOperation.selector[4:0]));
end;
readonly func BundleTMATMULDataAttributesLegal() => boolean
begin
    if !_BundleDataAttributesPresent then return TRUE; end;
    return _BundleDataAttributes.data_layout == Zeros{5} &&
           _BundleDataAttributes.comparison_mode == Zeros{3} &&
           !_BundleDataAttributes.canonicalize;
end;
readonly func BundleTMATMULMasksAgree() => boolean
begin
    var seen = FALSE;
    var selected = Zeros{4};
    for binding = 0 to PTO_BUNDLE_TILE_BINDING_COUNT - 1 do
        if _BundleTileBindings[[binding]].valid then
            let mask = _BundleTileBindings[[binding]].pe_mask;
            if seen && mask != selected then return FALSE; end;
            selected = mask;
            seen = TRUE;
        end;
    end;
    for binding = 0 to 3 do
        if _BundleSharedBindings[[binding]].valid then
            let mask = _BundleSharedBindings[[binding]].pe_mask;
            if seen && mask != selected then return FALSE; end;
            selected = mask;
            seen = TRUE;
        end;
    end;
    return seen;
end;
readonly func BundleTMATMULSharedMasksAreZero() => boolean
begin
    for binding = 0 to 3 do
        if _BundleSharedBindings[[binding]].valid &&
           _BundleSharedBindings[[binding]].pe_mask != Zeros{4} then
            return FALSE;
        end;
    end;
    return TRUE;
end;
readonly func BundleMatrixPostProcessSourceCount() => integer {0..3}
begin
    return
        (if _BundleFixedPointAttributes.row_max_en &&
            _BundleFixedPointAttributes.row_max_init
         then 1 else 0) +
        (if BundleFPATRModeUsesVectorParameter(
               _BundleFixedPointAttributes.pre_quant_mode)
         then 1 else 0) +
        (if BundleFPATRReluModeUsesVectorParameter(
               _BundleFixedPointAttributes.relu_mode)
         then 1 else 0);
end;
readonly func BundleMatrixDestinationCount() => integer {1..3}
begin
    return 1 +
        (if _BundleFixedPointAttributes.row_max_en then 1 else 0) +
        (if _BundleFixedPointAttributes.group_max_en then 1 else 0);
end;
readonly func BundleMatrixDynamicBindingsComplete(
    operation: integer {0..PTO_TILE_OPERATION_COUNT-1},
    function: integer {0..31},
    left_type: TileDataType,
    right_type: TileDataType,
    shared_count: integer {0..4}) => boolean
begin
    if !_BundleFixedPointAttributes.valid ||
       !TileMatrixSharedSourceCountLegal(
           function, left_type, right_type, shared_count) then
        return FALSE;
    end;
    let mathematical_sources = TileMatrixLocalMathematicalSourceCount(
        function, left_type, right_type, shared_count) +
        (if _BundleFixedPointAttributes.c_scale_en then 1 else 0);
    let expected_sources = mathematical_sources +
        BundleMatrixPostProcessSourceCount();
    return BundleLocalTileSourceCount() == expected_sources &&
           BundleLocalTileDestinationCount() + BundleLocalTileParentRefCount() ==
               BundleMatrixDestinationCount() &&
           BundleTileBindingStreamTerminated() &&
           BundleOperationScalarBindingSchemaLegal(operation);
end;
pure func BundleTMATMULCooperativeSelected(
    function: integer {0..31},
    shared_count: integer {0..4}) => boolean
begin
    return shared_count > 0 && !TileMatrixFunctionIsGEMV(function);
end;
pure func BundleTMATMULCooperativeMaskValueLegal(mask: bits(4)) => boolean
begin
    return mask == '1111';
end;
readonly func BundleTMATMULCooperativeMasksLegal(
    function: integer {0..31},
    shared_count: integer {0..4}) => boolean
begin
    if !BundleTMATMULCooperativeSelected(function, shared_count) then
        return TRUE;
    end;
    for binding = 0 to PTO_BUNDLE_TILE_BINDING_COUNT - 1 do
        if _BundleTileBindings[[binding]].valid &&
           !BundleTMATMULCooperativeMaskValueLegal(
               _BundleTileBindings[[binding]].pe_mask) then
            return FALSE;
        end;
    end;
    for binding = 0 to 3 do
        if _BundleSharedBindings[[binding]].valid &&
           !BundleTMATMULCooperativeMaskValueLegal(
               _BundleSharedBindings[[binding]].pe_mask) then
            return FALSE;
        end;
    end;
    return TRUE;
end;
readonly func BundleTMATMULSelectedMask() => bits(4)
begin
    for binding = 0 to PTO_BUNDLE_TILE_BINDING_COUNT - 1 do
        if _BundleTileBindings[[binding]].valid then
            return _BundleTileBindings[[binding]].pe_mask;
        end;
    end;
    return Zeros{4};
end;
readonly func BundleTMATMULCurrentPEInactive() => boolean
begin
    if !BundleCubeMatrixSelected() then return FALSE; end;
    let function = UInt(_BundleOperation.selector[4:0]);
    let shared_count = BundleSharedBindingCount();
    if !BundleTMATMULCooperativeSelected(function, shared_count) then
        return FALSE;
    end;
    let group_m = BundleCubeDimensionValue(BundleDimension_LB0);
    if group_m == 0 || group_m > 128 then return FALSE; end;
    return BundleMatrixCooperativeValidM(
        group_m as integer {1..65535}, _CurrentMemoryAgent) == 0;
end;
readonly func BundleMatrixPrimaryDestinationCapacityBytes()
    => integer {0,128,256,512,1024,2048,4096,8192,16384,32768,65536,
                131072,262144}
begin
    for binding = 0 to PTO_BUNDLE_TILE_BINDING_COUNT - 1 do
        if _BundleTileBindings[[binding]].valid &&
           _BundleTileBindings[[binding]].destination_valid then
            return BundleTileDestinationSizeBytes(
                binding as BundleTileBindingIndex);
        end;
    end;
    return 0;
end;
readonly func BundleMatrixAccumulatorDestinationIndicesDistinct(
    function: integer {0..31}) => boolean
begin
    if !TileMatrixFunctionUsesAccumulator(function) then return TRUE; end;
    let (destination_seen, destination_hand) =
        BundleMatrixPrimaryDestinationHand();
    if !destination_seen then return FALSE; end;
    var accumulator: TileIndex = 0;
    var found = FALSE;
    for binding = 0 to PTO_BUNDLE_TILE_BINDING_COUNT - 1 do
        if !found && _BundleTileBindings[[binding]].valid then
            if _BundleTileBindings[[binding]].source0_valid then
                accumulator = BundleTileArchitecturalSourceIndex(
                    binding as BundleTileBindingIndex, FALSE);
                found = TRUE;
            elsif _BundleTileBindings[[binding]].source1_valid then
                accumulator = BundleTileArchitecturalSourceIndex(
                    binding as BundleTileBindingIndex, TRUE);
                found = TRUE;
            end;
        end;
    end;
    if !found then return FALSE; end;
    return accumulator != destination_hand;
end;
func ExecuteBundleTMATMULOperation() => (boolean, BundleLocalGenerationCubeWriterEffects)
begin
    // Zero-mask B.IOT/B.IOS commands do not install bindings; their sole trace
    // is the participation marker before descriptor, readiness, dimension, allocation, or payload inspection.
    if SelectedBundleTileMaskIsZero() &&
       BundleTMATMULSharedMasksAreZero() then
        return (TRUE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    if !_BundleFixedPointAttributes.valid then
        SetFault(Fault_BundleControl, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    let decoded = DecodeTileOperation(TileDecode_CUBE,
        BundleOperationDecodeCode(_BundleOperation));
    if decoded == PTO_TILE_OPERATION_COUNT then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    let operation = decoded as integer {0..PTO_TILE_OPERATION_COUNT-1};
    let function = UInt(_BundleOperation.selector[4:0]);
    let cctrl = BundleTMATMULCCTRL();
    let left_type = TileDataTypeFromEncoding(
        CurrentBundleTileOperationDataTypeCode() as TileDataTypeEncoding);
    let right_type = if _BundleDataAttributesPresent then
        TileDataTypeFromEncoding(
            _BundleDataAttributes.data_type as TileDataTypeEncoding)
        else left_type;
    let shared_count = BundleSharedBindingCount();
    let matrix_types_legal = if TileMatrixFunctionUsesMX(function) then
        TileMatrixMXInputTypesLegal(function, left_type, right_type)
    else
        TileOrdinaryMatrixInputTypesSameClass(left_type, right_type);
    if !matrix_types_legal ||
       !BundleMatrixDynamicBindingsComplete(
           operation, function, left_type, right_type, shared_count) ||
       !BundleTMATMULDataAttributesLegal() ||
       !BundleTMATMULAccumulatorControlLegal(function, cctrl) ||
       !BundleTMATMULPartialPostProcessLegal(cctrl) ||
       !BundleTMATMULDimensionsLegal(shared_count) ||
       !SelectedBundleTileMasksLegal() ||
       !BundleTMATMULMasksAgree() ||
       !BundleTMATMULCooperativeMasksLegal(function, shared_count) then
        SetFault(Fault_TileLegality, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    let m_raw = BundleCubeDimensionValue(BundleDimension_LB0);
    let n_raw = BundleCubeDimensionValue(BundleDimension_LB1);
    let k_raw = BundleCubeDimensionValue(BundleDimension_LB2);
    let m = m_raw as integer {1..65535};
    let n = n_raw as integer {1..65535};
    let k = k_raw as integer {1..65535};
    if TileMatrixFunctionIsGEMV(function) && m != 1 then
        SetFault(Fault_TileLegality, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    // Structurally legal Shared groups wait until whole-ready and published.
    if !BundleMatrixSharedSourcesReady(shared_count) then return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects()); end;
    if !BundleMatrixSharedSchemasLegal(
           function, left_type, right_type,
           m, n, k, shared_count) then
        SetFault(Fault_TileLegality, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    let cooperative = BundleTMATMULCooperativeSelected(
        function, shared_count);
    let valid_m = if cooperative then
        BundleMatrixCooperativeValidM(m, _CurrentMemoryAgent)
    else m;
    if cooperative && valid_m == 0 then
        ConsumeBundleSharedBindings(shared_count as integer {1..4});
        FinalizeBundleSharedLastUseSources();
        return (TRUE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    let pe_m = valid_m as integer {1..65535};
    // Generic Stage2 Local dependency/subview/generation work occurs only
    // after group-level and Shared preflight has derived a nonzero current-PE
    // fragment. Zero-row PEs returned above without touching Local state.
    if !PrepareSelectedBundleStage2() then return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects()); end;
    if !ReuseBundleLocalGenerationDestination() then return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects()); end;
    if !BundleOperationGPRBindingValuesLegal(operation) then
        SetFault(Fault_TileLegality, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    let mathematical_sources = TileMatrixLocalMathematicalSourceCount(
        function, left_type, right_type, shared_count) +
        (if _BundleFixedPointAttributes.c_scale_en then 1 else 0);
    let result_type = if TileMatrixFunctionUsesMX(function) then
        TileDataType_FP32
    else
        TileOrdinaryMatrixAccumulatorType(left_type, right_type);
    if _BundleFixedPointAttributes.c_scale_en &&
       (!TileMatrixFunctionAllowsCScale(function) ||
        result_type != TileDataType_FP32) then
        SetFault(Fault_TileLegality, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    if !BundleMatrixLocalMathematicalSourcesLegal(
           function, left_type, right_type, pe_m, n, k, shared_count,
           result_type, BundleMatrixPrimaryDestinationCapacityBytes()) then
        SetFault(Fault_TileLegality, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    if !BundleMatrixAccumulatorDestinationIndicesDistinct(function) then
        SetFault(Fault_TileLegality, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    if _BundleFixedPointAttributes.c_scale_en &&
       !BundleMatrixCScaleDestinationIndicesDistinct(
           (mathematical_sources - 1) as integer {0..8}) then
        SetFault(Fault_TileLegality, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    let (layout_found, primary_layout) =
        BundleMatrixCooperativeMLayout(
            function, right_type, pe_m, shared_count);
    if !layout_found then
        SetFault(Fault_TileLegality, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    if !BundleMatrixPostProcessSourcesLegal(
           mathematical_sources, pe_m, n, result_type, primary_layout) then
        SetFault(Fault_TileLegality, ReadTPC());
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    let allocation_mask = if cooperative then
        BundleMatrixCooperativeCurrentPEMask(m, _CurrentMemoryAgent)
    else BundleTMATMULSelectedMask();
    let partial_output = BundleTMATMULRawPartialOutput(cctrl);
    let (destinations_resolved, resolved_writer_effects) =
        ResolveBundleTMATMULDestinationWithWriterEffects(
            pe_m, n, result_type, TRUE, primary_layout,
            allocation_mask);
    if !destinations_resolved then
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    if !ValidateBundleLocalGenerationWritersWithWriterEffects(
           resolved_writer_effects) then
        RollBackBundleTileDestinations();
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    let operands = BundleTileInstructionOperands(operation);
    var left = _Tiles[[0]];
    var right = _Tiles[[0]];
    var left_scale = _Tiles[[0]];
    var right_scale = _Tiles[[0]];
    let left_scale_present = TileMatrixFunctionUsesMX(function) &&
        TileMXInputTypeNeedsScale(left_type);
    let right_scale_present = TileMatrixFunctionUsesMX(function) &&
        TileMXInputTypeNeedsScale(right_type);
    var accumulator: TileIndex = operands.destination0;
    var bias: TileIndex = operands.destination0;
    var c_scale: TileIndex = operands.destination0;
    var local_ordinal: integer {0..6} = 0;
    var shared_ordinal: integer {0..4} = 0;
    if TileMatrixFunctionUsesAccumulator(function) then
        accumulator = BundleMatrixSourceAt(
            local_ordinal as integer {0..8});
        local_ordinal = (local_ordinal + 1) as integer {0..6};
    end;
    if shared_count == 0 then
        left = _Tiles[[BundleMatrixSourceAt(
            local_ordinal as integer {0..8})]];
        local_ordinal = (local_ordinal + 1) as integer {0..6};
        if left_scale_present then
            left_scale = _Tiles[[BundleMatrixSourceAt(
                local_ordinal as integer {0..8})]];
            local_ordinal = (local_ordinal + 1) as integer {0..6};
        end;
        right = _Tiles[[BundleMatrixSourceAt(
            local_ordinal as integer {0..8})]];
        local_ordinal = (local_ordinal + 1) as integer {0..6};
        if right_scale_present then
            right_scale = _Tiles[[BundleMatrixSourceAt(
                local_ordinal as integer {0..8})]];
            local_ordinal = (local_ordinal + 1) as integer {0..6};
        end;
    else
        let right_group = TileMatrixRightGroupSourceCount(
            function, right_type);
        if shared_count == right_group then
            left = _Tiles[[BundleMatrixSourceAt(
                local_ordinal as integer {0..8})]];
            local_ordinal = (local_ordinal + 1) as integer {0..6};
            if left_scale_present then
                left_scale = _Tiles[[BundleMatrixSourceAt(
                    local_ordinal as integer {0..8})]];
                local_ordinal = (local_ordinal + 1) as integer {0..6};
            end;
        else
            left = MaterializeBundleSharedMatrixLeftPrimary(
                shared_ordinal as integer {0..3},
                m, k, left_type,
                _BundleFixedPointAttributes.trans_a,
                _CurrentMemoryAgent);
            shared_ordinal = (shared_ordinal + 1) as integer {0..4};
            if left_scale_present then
                left_scale = MaterializeBundleSharedMatrixLeftScale(
                    shared_ordinal as integer {0..3},
                    m, k, left_type,
                    _CurrentMemoryAgent);
                shared_ordinal = (shared_ordinal + 1) as integer {0..4};
            end;
        end;
        right = MaterializeBundleSharedMatrixPrimary(
            shared_ordinal as integer {0..3},
            k, n, right_type,
            _BundleFixedPointAttributes.trans_b,
            _CurrentMemoryAgent);
        shared_ordinal = (shared_ordinal + 1) as integer {0..4};
        if right_scale_present then
            let scale_groups = TileMXScaleGroupCount(k, right_type);
            right_scale = MaterializeBundleSharedMatrixPrimary(
                shared_ordinal as integer {0..3},
                scale_groups, n,
                TileMXScaleCarrierType(right_type),
                FALSE, _CurrentMemoryAgent);
            shared_ordinal = (shared_ordinal + 1) as integer {0..4};
        end;
    end;
    if TileMatrixFunctionUsesBias(function) then
        bias = BundleMatrixSourceAt(
            local_ordinal as integer {0..8});
        local_ordinal = (local_ordinal + 1) as integer {0..6};
    end;
    if _BundleFixedPointAttributes.c_scale_en then
        c_scale = BundleMatrixSourceAt(
            local_ordinal as integer {0..8});
    end;
    let right_group = TileMatrixRightGroupSourceCount(
        function, right_type);
    let left_shared = shared_count != 0 && shared_count != right_group;
    let shape_legal = if shared_count == 0 then
        TileMatrixCubeInfosMatchDimensions(left, right, pe_m, n, k)
    else
        BundleMatrixCooperativeInfosMatchDimensions(
            left, right, pe_m, n, k, left_shared,
            left_type, right_type);
    let operand_types_legal = left.data_type == left_type &&
        right.data_type == right_type;
    let scales_legal = !TileMatrixFunctionUsesMX(function) ||
        if shared_count == 0 then
            TileMatrixInfoOptionalScalesLegal(
                left, left_scale, left_scale_present,
                right, right_scale, right_scale_present)
        else
            BundleMatrixCooperativeScalesLegal(
                left, left_scale, left_scale_present, left_shared,
                right, right_scale, right_scale_present,
                left_type, right_type);
    assert shape_legal && operand_types_legal && scales_legal;
    let accumulator_legal = !TileMatrixFunctionUsesAccumulator(function) ||
        TileMatrixLocalCubeAccumulatorSchemaLegal(
            accumulator, pe_m, n, result_type, primary_layout,
            BundleMatrixPrimaryDestinationCapacityBytes());
    assert accumulator_legal;
    assert !TileMatrixFunctionUsesBias(function) ||
           TileMatrixInfoBiasLegal(
               left, right, bias, TileMatrixFunctionUsesMX(function));
    if TileMatrixFunctionUsesAccumulator(function) &&
       BundleTMATMULAccumulatorPrefetchHint(cctrl) then
        TileProfileInternalAccumulatorPrefetchHint(
            accumulator, _Tiles[[accumulator]].cube_storage_bytes);
    end;
    let destination = BundleMatrixDestinationAt(0);
    let row_destination = BundleMatrixDestinationAt(1);
    let group_destination = if _BundleFixedPointAttributes.row_max_en then BundleMatrixDestinationAt(2) else BundleMatrixDestinationAt(1);
    let (produced_writer_effects, primary_result, row_result, group_result, primary_writer_found, row_writer_found, group_writer_found) = ExecuteBundleTMATMULWriterValues(resolved_writer_effects, function,
            partial_output, accumulator, left, left_scale,
            left_scale_present, right, right_scale, right_scale_present,
            bias, c_scale, _BundleFixedPointAttributes.c_scale_en,
            cctrl[0:0] != Zeros{1});
    var writer_effects = produced_writer_effects;
        FinishBundleLocalGenerationCubeWriterEffects(writer_effects);
    if _LastFault != Fault_None then
        RollBackBundleTileDestinations();
        return (FALSE, EmptyBundleLocalGenerationCubeWriterEffects());
    end;
    if partial_output then
        TileProfileInternalAccumulatorReplacementHint(
            destination, _Tiles[[destination]].cube_storage_bytes);
    end;
    if writer_effects.count != 0 && !partial_output then
        if !primary_writer_found then _Tiles[[destination]] = primary_result; end;
        if _BundleFixedPointAttributes.row_max_en && !row_writer_found then
            _Tiles[[row_destination]] = row_result;
        end;
        if _BundleFixedPointAttributes.group_max_en &&
           !group_writer_found then
            _Tiles[[group_destination]] = group_result;
        end;
    end;
    if shared_count > 0 then
        ConsumeBundleSharedBindings(shared_count as integer {1..4});
    end;
    FinalizeBundleTileAttempt(TileExecution_Executed);
    return (TRUE, writer_effects);
end;
