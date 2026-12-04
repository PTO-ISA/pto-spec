// PTO-INSTRUCTION: {"assembly":["TMOV <bundle operands>"],"block":["BSTART.TLSU TMOV, DataType","B.DIM LB0","B.DIM LB1 (optional)","B.DIM LB2 (optional)","B.IOT","BSTOP"],"catalog_indices":[74],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"source0"}],"command_mnemonic":"BSTART.TMOV","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["Layout"],"pad_union":"must-zero"},"disposition":"accepted-direct-operation","effect_contract":"TMOV","family":"TLSU","fault_contract":"ExecuteTileInstruction","function":2,"legality_handler":"TileOperandsLegal_TMOV","name":"TMOV","operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","semantic_handler":"TMOV","state_effects":["operand:destination0:destination","operand:source0:source"]}],"classification":["layout-and-rearrangement","layout"],"contract":{"block_composition":["BSTART.TLSU TMOV, DataType","B.DIM LB0","B.DIM LB1 (optional)","B.DIM LB2 (optional)","B.IOT","BSTOP"],"canonical_assembly":["TMOV <bundle operands>"],"defaults":["At BSTART the bundle descriptor begins with zero-valued B.DATR and B.DIM state; omitted optional commands retain those reset values, and an encoded zero is a value rather than absence.","The TileOperandsLegal_TMOV schema determines which B.IOR, B.IOT, B.IOS, B.DATR, and B.DIM bindings are required or optional for TMOV."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.TLSU TMOV, DataType; B.DIM LB0; B.DIM LB1 (optional); B.DIM LB2 (optional); B.IOT; BSTOP"],"exceptions":["ExecuteTileInstruction supplies the operation fault contract; illegal bundles and reserved selector combinations reject before architectural effects.","CompleteBundleAtWithAcceptedApplicabilityRules supplies restart and completion behavior after an accepted operation."],"field_contracts":{},"field_zero_meanings":{},"legality":["TMOV is selected only by its BSTART carrier and selector/function assignment; it has no standalone opcode.","Before effects, TileOperandsLegal_TMOV validates the complete assembled bundle, operand roles, dimensions, data attributes, and applicability.","B.DATR applicability is exactly [{\"allowed_nonzero_fields\":[\"Layout\"],\"pad_union\":\"must-zero\"}].","The selected DataType is a carrier interpretation. Each non-packed source backing DataType may differ only at the same element width, and the newly allocated destination preserves the source backing DataType; multi-source operations require one common backing DataType.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage.","Function-2 Local CUBE_M32/M16 to Shared ND uses B.DATR Layout M322ND/M162ND with DTYPE_NONE; it copies raw valid coordinates into normalized ND fragments and retains source backing type under carrier-compatible preflight. Function-2 Shared RowMajor ND to Local CUBE_M32/M16 uses ND2M32/ND2M16 under PTO-TMOV-SHARED-ND-TO-CUBE-001."],"memory_effects":["Perform only the global, Local, or Shared data movement named by the mnemonic after complete access, shape, stride, and descriptor validation; a fault produces no partial destination or memory effect."],"operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source"}],"ordering":["none"],"standalone_opcode":false,"state_effects":["Copy the source Tile payload and definedness into the destination.","After complete preflight, execute TMOV with the operand bindings listed above; destination definedness changes only as specified by that handler. A reverse ND2M32/ND2M16 form reads valid Shared logical coordinates only, preserves raw bits and backing type, zero-initializes output padding, and commits one Local CUBE destination per participating PE without modifying Shared state.","A Local CUBE-to-Shared ND form normalizes each valid raw source coordinate, then publishes a complete singleton parent or commits an explicit B.ASSEMBLE range through the existing atomic Shared generation."]},"depends_on":["PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT","PTO-TILE-MODEL-LEGALITY-MEMORY-SCHEMA","PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT-VALUES","PTO-TILE-MODEL-MEMORY-SHARED-ND-TO-CUBE"],"engine":"TLSU","id":"PTO-TILE-TMOV","mnemonic":"TMOV","summary":"Copy the source Tile payload and definedness into the destination.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TMOV-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// Local TMOV MUST copy payload and per-element definedness from one persistent
// Local source to one renamed Local destination after exact shape and carrier-width preflight.
// Shared INSERT, PUBLISH, BROADCAST, and EXTRACT modes MUST use the distinct
// BSTART.TMOV schemas and MUST preserve the accepted publication rules.
// Ordinary NORM Shared-to-Local extraction MUST copy physical padding as raw
// bits while preserving each copied slot's definedness. Each participating
// PE's Local result MUST be fully defined exactly when every element in its
// own valid rectangle is defined.
// Function-2 Local CUBE_M32/M16 to Shared ND MUST use B.DATR Layout M322ND or
// M162ND with DataType=DTYPE_NONE, preserve raw bits/backing type, normalize
// only valid logical coordinates, and use the existing explicit B.ASSEMBLE
// range and atomic generation publication. NORM, M322ND, and M162ND MUST NOT
// mix within one Shared generation.
// The selected DataType MUST be a carrier interpretation. A non-packed source
// backing type MAY differ only at the same element width, and the renamed
// destination MUST preserve the source backing type.
// Function-2 Shared-to-Local CUBE forms are limited to Layout ND2M32/ND2M16
// and are governed by PTO-TMOV-SHARED-ND-TO-CUBE-001. They preserve the
// existing NORM and Local-CUBE-to-Shared forms without changing their schema.
// NDF-END: PTO-TMOV-CONTRACT-001
// NDF-BEGIN: PTO-TMOV-CUBE-TO-SHARED-ND-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// Function-2 TMOV with DTYPE_NONE and B.DATR Layout M322ND/M162ND MUST read a
// completed Local CUBE_M32/M16 source and copy each valid raw logical (row,col)
// into the same coordinate of a RowMajor ND Shared fragment. BSTART.DataType
// MUST be carrier-compatible with the source backing type; Shared MUST retain
// that backing type and no numerical conversion or CUBE padding copy occurs.
// A fragment's capacity MUST equal B.ASSEMBLE.WriterSizeCode and its physical
// columns MUST match the ND parent. B.ASSEMBLE's explicit linear range places
// that fragment within the parent; a singleton without B.ASSEMBLE transfers a
// complete parent. One Shared generation MUST NOT mix NORM, M322ND, and M162ND.
// Publication MUST use the existing atomic Shared generation protocol.
// NDF-END: PTO-TMOV-CUBE-TO-SHARED-ND-001
// NDF-BEGIN: PTO-TMOV-SHARED-ND-TO-CUBE-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// Function-2 TMOV with B.DATR.DataType=DTYPE_NONE and Layout ND2M32 or
// ND2M16 MUST read exactly one whole-ready, published RowMajor ND Shared
// source and create one newly allocated Local CUBE_M32 or CUBE_M16 destination
// per participating PE. The selected Layout determines the destination layout
// and physical row count M (32 or 16); the source backing type determines the
// persistent destination type. BSTART.TMOV's concrete carrier type MUST satisfy
// the existing TileCarrierWidthCompatible relation for that backing type.
// The only other accepted Shared-to-Local schema is the unchanged NORM form.
//
// The source is either the complete Shared parent, whose physical row count is
// exactly M, or one explicit source0 B.SUBVIEW selecting exactly M contiguous
// complete physical ND rows. A subview MUST start at a physical row boundary,
// retain the parent's physical column count and row stride, fit within the
// parent's physical rows, and have the exact byte capacity used by the Local
// destination. The starting row need not be a multiple of M. No arbitrary
// strided two-dimensional selection or implicit PE-index partition is legal.
// Each participating PE reads only its own encoded B.SUBVIEW offset. Both
// bindings MUST use the same nonzero PE mask; no Local mathematical source,
// additional Shared binding, B.ASSEMBLE, scalar/execution-mask binding, or
// unsupported DATR control is permitted. PE_MASK zero retains the strict
// existing no-effect behavior before source inspection.
//
// For the selected fragment, ValidRow is min(M, max(0, parent.ValidRow minus
// origin_row)) and ValidCol is parent.ValidCol. Both MUST be nonzero. LB0 MUST
// equal ValidCol and LB1 MUST equal ValidRow. Physical columns MUST be derived
// from the exact destination capacity, selected CUBE layout, and source backing
// type, and MUST equal the Shared parent's physical column count. For this
// conversion only, the effective LB2 value 1 requests that derived physical
// column count; omission and explicit one are equivalent. Any other LB2 value
// MUST equal the derived count, and zero or any mismatch is illegal. Legality
// MUST consume the effective value and MUST NOT inspect the LB2 presence bit.
//
// After complete per-PE preflight, every valid destination coordinate (r,c)
// MUST receive the raw bits of SharedND(origin_row+r,c) without arithmetic,
// transpose, reinterpretation, or numeric conversion. Only valid source
// coordinates may be read; undefined valid source data rejects. Destination
// positions outside the valid region MUST be initialized to raw zero and MUST
// remain outside the semantic valid region. Mark valid output elements defined
// and publish the complete Local descriptor and payload through the existing
// Local destination commit path. A successful conversion MUST NOT modify the
// Shared payload or create a Shared generation.
//
// An unready or unpublished source waits without consuming the binding or
// creating a Local effect. Descriptor, role, mask, DATR, dimension, subview,
// carrier, definedness, capacity, and destination checks MUST complete before
// Local payload/publication effects. A fault rolls back only the current PE's
// attempt; it MUST NOT undo an earlier successful PE or mutate/retire the
// Shared source. No GM access, implicit barrier, latency, or throughput
// guarantee is introduced.
// NDF-END: PTO-TMOV-SHARED-ND-TO-CUBE-001
readonly func TMOVOperation() => TileOperation
begin
    return TileOperation_TMOV;
end;
readonly func TMOVHandler() => TileSemanticHandler
begin
    return TileHandler_TMOV;
end;

readonly func TMOVOperandsLegal(
    destination: TileIndex,
    source: TileIndex) => boolean
begin
    return TileOperandsLegal_TMOV(destination, source);
end;

func ExecuteTMOV(
    destination: TileIndex,
    source: TileIndex)
begin
    assert TMOVOperandsLegal(destination, source);
    TMOV(destination, source);
end;

func TMOVLocalToShared(shared_tile_id: SharedTileID, source: TileIndex,
                       size_code: integer {1..12}, pe_mask: bits(4),
                       publish: boolean)
begin
    if pe_mask == Zeros{4} then return; end;
    let capacity_bytes = TileSizeCodeBytes(size_code);
    let shared_tile = SharedTileFromLocal(source, capacity_bytes);
    if publish && !SharedTileProspectiveFullyInitialized(
            shared_tile_id, shared_tile, pe_mask) then
        SetFault(Fault_TileLegality, ReadTPC());
        return;
    end;
    let updated = AtomicUpdateSharedTileWithPublication(
        shared_tile_id, shared_tile, pe_mask, publish);
    if !updated then SetFault(Fault_TileLegality, ReadTPC()); end;
end;

func TMOVSharedToLocal(destination: TileIndex, shared_tile_id: SharedTileID,
                       shared_tile: TileInfo, pe_mask: bits(4))
begin
    let target = TileOutputValueTarget {
        destination = destination, value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = TMOVSharedToLocalToValue(
        target, shared_tile_id, shared_tile, pe_mask);
end;

func TMOVSharedToLocalPerPE(destination: TileIndex,
                           per_pe_tiles: CorePETileInfos,
                           pe_mask: bits(4))
begin
    let target = TileOutputValueTarget {
        destination = destination, value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = TMOVSharedToLocalPerPEToValue(
        target, per_pe_tiles, pe_mask);
end;

func TMOV(destination: TileIndex, source: TileIndex)
begin
    // DOC-BEGIN: decode
    let source_tile = _Tiles[[source]];
    assert source_tile.allocated;
    assert TileShapesMatch(_Tiles[[destination]], source_tile);
    if _BundleExecutionMask.valid then
        assert TileElementwiseSourceContentsDefined(source);
    end;
    // DOC-END: decode

    // DOC-BEGIN: operation
    _Tiles[[destination]].payload = source_tile.payload;
    _Tiles[[destination]].defined_elements = source_tile.defined_elements;
    _Tiles[[destination]].packed_defined_elements =
        source_tile.packed_defined_elements;
    _Tiles[[destination]].defined_valid_elements =
        source_tile.defined_valid_elements;
    _Tiles[[destination]].contents_defined = source_tile.contents_defined;
    if _BundleExecutionMask.valid then
        var result = _Tiles[[destination]];
        for row = 0 to result.valid_rows - 1 looplimit 65536 do
            for column = 0 to result.valid_columns - 1 looplimit 65536 do
                if !BundleExecutionMaskActiveAt(
                       result.layout, row as integer {0..65535},
                       column as integer {0..65535}) then
                    let element = TileLogicalLinearIndex(result,
                        row as integer {0..65535},
                        column as integer {0..65535});
                    result = TileInfoWithLogicalElementAndDefined(
                        result, element,
                        BundleExecutionMaskDestinationValue(
                            result.layout, row as integer {0..65535},
                            column as integer {0..65535}, Zeros{PTO_XLEN}),
                        TRUE);
                end;
            end;
        end;
        result = TileWithValidRegionDefined(result);
        _Tiles[[destination]] = result;
    end;
    // DOC-END: operation
end;

readonly func TMOVDefinedValidElementCount(tile: TileInfo)
    => integer {0..524288}
begin
    var count: integer {0..524288} = 0;
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(tile,
                row as integer {0..65535}, column as integer {0..65535});
            if TileLogicalElementDefined(tile, element) then
                count = (count + 1) as integer {0..524288};
            end;
        end;
    end;
    return count;
end;

func TMOVSharedToLocalToValue(destination: TileOutputValueTarget,
                              shared_tile_id: SharedTileID,
                              shared_tile: TileInfo,
                              pe_mask: bits(4)) => TileInfo
begin
    var result = destination.value;
    if pe_mask == Zeros{4} then return result; end;
    assert result.capacity_bytes == shared_tile.capacity_bytes;
    assert result.rows == shared_tile.rows &&
           result.columns == shared_tile.columns &&
           result.valid_rows == shared_tile.valid_rows &&
           result.valid_columns == shared_tile.valid_columns &&
           result.data_type == shared_tile.data_type &&
           result.layout == shared_tile.layout;
    for row = 0 to shared_tile.rows - 1 looplimit 65536 do
        for column = 0 to shared_tile.columns - 1 looplimit 65536 do
            let index = TileLogicalLinearIndex(shared_tile,
                row as integer {0..65535}, column as integer {0..65535});
            result = TileInfoWithLogicalElementAndDefined(result, index,
                TileReadLogicalElement(shared_tile, index),
                TileLogicalElementDefined(shared_tile, index));
        end;
    end;
    if TilePackedRowsHavePhysicalSlack(shared_tile) then
        for row = 0 to shared_tile.rows - 1 looplimit 65536 do
            let index = TilePackedRowSlackIndex(shared_tile,
                row as integer {0..65535});
            result = TileInfoWithPackedRowSlack(result,
                row as integer {0..65535},
                TileReadLogicalElement(shared_tile, index),
                TileLogicalElementDefined(shared_tile, index));
        end;
    end;
    result.defined_valid_elements = TMOVDefinedValidElementCount(result);
    result.contents_defined = result.defined_valid_elements ==
        result.valid_rows * result.valid_columns;
    return result;
end;

func TMOVSharedToLocalPerPEToValue(
    destination: TileOutputValueTarget,
    per_pe_tiles: CorePETileInfos,
    pe_mask: bits(4)) => TileInfo
begin
    var result = destination.value;
    if pe_mask == Zeros{4} then return result; end;
    var all_selected_contents_defined = TRUE;
    var first_pe : integer {0..3} = 0;
    var last_pe : integer {0..3} = 3;
    if _CurrentPEContextValid then
        first_pe = _CurrentMemoryAgent as integer {0..3};
        last_pe = first_pe;
    end;
    for pe = first_pe to last_pe do
        let agent = pe as MemoryAgentId;
        if pe_mask[PTOPEMaskBitOfPEIdentity(agent)] == '1' then
            let source_tile = per_pe_tiles[[agent]];
            assert source_tile.allocated;
            assert result.capacity_bytes == source_tile.capacity_bytes;
            assert result.rows == source_tile.rows &&
                   result.columns == source_tile.columns &&
                   result.valid_rows == source_tile.valid_rows &&
                   result.valid_columns == source_tile.valid_columns &&
                   result.data_type == source_tile.data_type &&
                   result.layout == source_tile.layout;
            for row = 0 to source_tile.rows - 1 looplimit 65536 do
                for column = 0 to source_tile.columns - 1 looplimit 65536 do
                    let index = TileLogicalLinearIndex(source_tile,
                        row as integer {0..65535},
                        column as integer {0..65535});
                    result = TileInfoWithLogicalElementAndDefined(result,
                        index, TileReadLogicalElement(source_tile, index),
                        TileLogicalElementDefined(source_tile, index));
                end;
            end;
            if TilePackedRowsHavePhysicalSlack(source_tile) then
                for row = 0 to source_tile.rows - 1 looplimit 65536 do
                    let index = TilePackedRowSlackIndex(source_tile,
                        row as integer {0..65535});
                    result = TileInfoWithPackedRowSlack(result,
                        row as integer {0..65535},
                        TileReadLogicalElement(source_tile, index),
                        TileLogicalElementDefined(source_tile, index));
                end;
            end;
            all_selected_contents_defined =
                all_selected_contents_defined &&
                TMOVDefinedValidElementCount(source_tile) ==
                    source_tile.valid_rows * source_tile.valid_columns;
        end;
    end;
    result.defined_valid_elements = TMOVDefinedValidElementCount(result);
    result.contents_defined = all_selected_contents_defined &&
        result.defined_valid_elements ==
            result.valid_rows * result.valid_columns;
    return result;
end;

// Read only selected valid coordinates from a published Shared ND source.
// Destination padding is deterministic raw zero and remains undefined.
func TMOVSharedNDToCubeToValue(
    destination: TileInfo,
    shared_tile_id: SharedTileID,
    source_parent: TileInfo,
    fragment: SharedNDToCubeFragment) => TileInfo
begin
    assert fragment.valid && fragment.valid_rows > 0 &&
           fragment.valid_columns > 0 &&
           destination.layout == fragment.layout &&
           destination.data_type == fragment.data_type &&
           destination.capacity_bytes == fragment.capacity_bytes &&
           destination.rows == fragment.physical_rows &&
           destination.columns == fragment.physical_columns &&
           destination.valid_rows == fragment.valid_rows &&
           destination.valid_columns == fragment.valid_columns;
    var result = destination;
    for row = 0 to result.rows - 1 looplimit 65536 do
        for column = 0 to result.columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(result,
                row as integer {0..65535},
                column as integer {0..65535});
            result = TileInfoWithLogicalElementAndDefined(result, element,
                Zeros{PTO_XLEN}, FALSE);
        end;
    end;
    for row = 0 to fragment.valid_rows - 1 looplimit 65536 do
        for column = 0 to fragment.valid_columns - 1 looplimit 65536 do
            let source_element = TileLogicalLinearIndex(source_parent,
                (fragment.origin_row + row) as integer {0..65535},
                column as integer {0..65535});
            assert TileLogicalElementDefined(source_parent, source_element);
            let value = ReadSharedTileWord(shared_tile_id, source_element);
            let destination_element = TileLogicalLinearIndex(result,
                row as integer {0..65535},
                column as integer {0..65535});
            result = TileInfoWithLogicalElementAndDefined(result,
                destination_element, value, TRUE);
        end;
    end;
    result.defined_valid_elements =
        (fragment.valid_rows * fragment.valid_columns)
            as integer {0..524288};
    result.contents_defined = TRUE;
    return result;
end;
