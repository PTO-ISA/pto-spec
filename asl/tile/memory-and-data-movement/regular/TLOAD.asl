// PTO-INSTRUCTION: {"assembly":["TLOAD <bundle operands>"],"block":["# Local destination","BSTART.TLOAD DataType","optional B.DATR Layout","B.DIM LB0=ValidCol, LB1=ValidRow, LB2=Col","optional B.IOR RegSrc0=base, RegSrc1=row_stride_bytes","one terminating destination B.IOT","BSTOP","# Shared destination","replace B.IOT with one destination B.IOS"],"catalog_indices":[72],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"address"},{"operand":"scalar0"}],"command_mnemonic":"BSTART.TLOAD","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout","DataType"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"TLOAD","family":"TLSU","fault_contract":"ExecuteTileInstruction","function":0,"legality_handler":"TileOperandsLegal_TLOAD","name":"TLOAD","operands":[{"field":"destination0","role":"destination"},{"field":"address","role":"base-address"},{"field":"scalar0","role":"row-stride-bytes"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","semantic_handler":"TLOAD","state_effects":["operand:destination0:destination","operand:address:base-address","operand:scalar0:row-stride-bytes"]}],"classification":["memory-and-data-movement","regular"],"contract":{"block_composition":["Local: BSTART.TLOAD DataType; optional B.DATR Layout; B.DIM defines ValidCol, ValidRow, and physical Col; optional B.IOR defines the per-PE GM base and byte row stride; one terminating destination B.IOT allocates the result; BSTOP commits.","Shared: replace B.IOT with one destination B.IOS carrying absolute S0..S63, SizeCode, and PE_MASK. One issuer loads the complete parent; multiple issuers require B.ASSEMBLE with explicit writer ranges.","Weight Shared: B.DATR OHWI2NK/OIHW2NK selects the convolution-weight transformation; LB0/LB1/LB2 are ValidK/ValidN/TotalK and one B.IOR carries GMBase, ShapeGPR, StartGPR."],"canonical_assembly":["TLOAD <bundle operands>"],"defaults":["DataType is explicit in BSTART.TLOAD. Omitted B.DATR selects ordinary NORM layout. Explicit CUBE Layout 21 through 23 requires DTYPE_NONE and consumes PadValue for physical CELL tails.","LB0/ValidCol and LB1/ValidRow default through the common destination-shape rules. Omitted LB2/Col defaults to ValidCol. Rows are derived from TSize, Col, and DataType and must contain ValidRow.","Omitted B.IOR supplies base zero. Ordinary forms use resolved Col and CUBE forms use LB0 valid columns to derive dense byte row stride as ceil(columns * element_bits / 8). An encoded zero GPR selector is present and reads zero, so an explicitly encoded zero stride aliases rows rather than selecting the omission default.","Weight mode is explicit-only and uses DTYPE_NONE with Zero/EQ/Default/0/0 controls; the destination view is row-major NK with K contiguous."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.TLOAD U8; B.DIM LB0, 64; B.DIM LB1, 8; B.DIM LB2, 64; B.IOR zero, a0; B.IOT mask=1111, ->T<1>; BSTOP","BSTART.TLOAD FP16; B.DIM LB0, 32; B.DIM LB1, 4; B.IOS mask=0001, ->S7<1>; BSTOP","BSTART.TLOAD FP16; B.DATR {ND2N8, DTYPE_NONE, Max, EQ, Default, 0, 0}; B.DIM LB0=N; B.DIM LB1=K; B.IOT mask=1111, <last>, ->N<3>; BSTOP","BSTART.TLOAD FP16; B.DATR {OIHW2NK, DTYPE_NONE, Zero, EQ, Default, 0, 0}; B.DIM LB0=ValidK; B.DIM LB1=ValidN; B.DIM LB2=TotalK; B.IOR GMBase, ShapeGPR, StartGPR, ->zero; B.IOS mask, ->S0<SizeCode>; BSTOP"],"exceptions":["Reserved DataType, unsupported or wrong-direction Layout, operation-inapplicable PadValue, malformed B.IOR/B.IOT/B.IOS schema, invalid dimensions, capacity or shape overflow, allocation failure, or GM translation, permission, or alignment fault rejects before destination publication.","The request stops at the first memory fault; reads and load events completed before that fault may remain in a partially defined Local destination or Shared generation. A partial result is not complete or whole-parent-ready."],"field_contracts":{},"field_zero_meanings":{},"legality":["TLOAD is selected only by TLSU Function 0 through BSTART.TLOAD; it has no standalone opcode.","The completed block has exactly one destination domain: one terminating destination B.IOT for Local or one destination B.IOS for Shared. It has no Tile source and consumes at most one B.IOR.","The BSTART DataType accepts every assigned Tile DataType code and rejects 15, 21..23, and 29..31 before effects. Ordinary and Shared forms permit only Layout and require PadValue zero; Local CUBE codes 21 through 23 additionally permit all four PadValue encodings and require DTYPE_NONE while CMode, RMode, Sat, and Canonicalize retain zero meanings.","ValidCol and ValidRow are nonzero, ValidCol does not exceed physical Col, and the derived Rows and Col are powers of two large enough for the valid rectangle.","PE_MASK=0000 is a strict no-op before GPR reads, allocation, memory access, faults, load events, descriptor changes, or payload changes.","Ordinary forms require nonzero ValidCol and ValidRow, ValidCol not greater than physical Col, and power-of-two physical Rows and Col. CUBE forms require explicit nonzero LB0/LB1, absent LB2, and derive CELL geometry from Layout, dtype, and valid shape.","Weight layouts 10 and 11 are accepted only by the specialized BSTART.TLOAD weight Shared schema; reserved KN codes 12 and 13 are not implemented. The exact three-source B.IOR, packed-field reservations, K/C0 alignment, row-major NK shape, and selected-PE equality checks are mandatory.","The existing explicit ND2M32/M322ND Local conversion forms admit FP64, S64 and U64 with 256 physical bytes per column under issue #371; ordinary and Shared form layout rules remain owned separately."],"memory_effects":["For each selected PE and each element in ValidRow x ValidCol, read GM at base + row * row_stride_bytes + column * element_size. Packed four-bit types add floor(column / 2) to each byte-strided row base and select the nibble from column parity.","The accesses participate in PTO-RC using the block aq/rl attributes; the request reports the first fault and may retain effects completed before it.","Weight mode reads dense OHWI/OIHW source elements in canonical [kh][kw][c1][c0] order, supplies defined raw-zero Cin padding, and atomically publishes the Shared generation after complete preflight."],"operands":[{"field":"destination0","role":"new Local destination or absolute Shared destination"},{"field":"address","role":"per-PE private-GPR GM base address"},{"field":"scalar0","role":"ordinary per-PE private-GPR byte row stride or weight-mode packed ShapeGPR"},{"field":"scalar1","role":"weight-mode packed StartGPR; inapplicable to ordinary and CUBE forms"}],"ordering":["Resolve the complete schema, selected PE mask, per-PE GPR inputs, dimensions, and destination capacity before the first architectural load effect; translate and access each element until the first fault.","On success publish the complete Local destination or complete Shared parent at block commit. A fault may leave a partially defined Local destination or Shared generation, which is not advertised as complete or whole-parent-ready."],"standalone_opcode":false,"state_effects":["A successful Local form allocates or renames exactly one destination Tile, installs the derived descriptor, loads every selected valid element, and marks the valid region defined.","A successful singleton Shared form loads and publishes the complete parent from that issuer PE. A multi-PE Shared form uses B.ASSEMBLE explicit ranges; TLOAD never modifies source GPRs or GM.","A successful CUBE form writes raw valid values through CUBE storage indices and applies Zero, Max, Min, or undefined Null to physical tail positions without counting tails as valid elements.","Weight mode reuses the existing Shared row-major descriptor and B.ASSEMBLE generation protocol; ordinary TLOAD semantics are unchanged."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-MEMORY-LOAD-STORE","PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT"],"engine":"TLSU","id":"PTO-TILE-TLOAD","mnemonic":"TLOAD","summary":"Load one ordinary Local or Shared rectangle, or explicitly convert one GM rectangle into persistent Local CUBE storage.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TLOAD-MEMORY-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TLOAD MUST use B.IOR RegSrc0 as the per-PE GM base and RegSrc1 as the
// byte row stride, MUST distinguish omission from encoded zero, and MUST stop
// at the first memory fault. Reads completed before that fault MAY remain in a
// partially defined Local destination or Shared generation; only a successful
// complete request may publish whole-tile readiness. One Shared issuer reads
// the whole valid GM parent, including when B.ASSEMBLE is present. In a
// multi-PE Shared B.ASSEMBLE, each encoded participant reads the per-PE source
// range assigned by the existing GM mapping, while PE_MASK retains the full
// collective mask. B.ASSEMBLE offset and size select only the destination
// writer range; they MUST NOT narrow or remap the TLOAD GM source range.
// Effects MUST NOT be manufactured for another PE from its private GPR inputs.
// NDF-END: PTO-TLOAD-MEMORY-001
// NDF-BEGIN: PTO-TLOAD-CUBE-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// CUBE TLOAD MUST derive persistent CELL geometry from explicit Layout,
// BSTART DataType, LB1 valid rows, and LB0 valid columns; MUST use TSize only
// as capacity; and MUST apply the encoded PadValue only after all valid GM
// reads complete without a fault. A first fault may leave prior valid reads
// defined but MUST NOT publish complete readiness.
// NDF-END: PTO-TLOAD-CUBE-001
readonly func TLOADOperation() => TileOperation
begin
    return TileOperation_TLOAD;
end;
pure func TLOADDataTypeLegal(code: bits(5)) => boolean
begin
    if !TileDataTypeEncodingValid(code as TileDataTypeEncoding) then
        return FALSE;
    end;
    let data_type = TileDataTypeFromEncoding(code as TileDataTypeEncoding);
    return TileRegularTLSUDataTypeSupported(data_type);
end;

readonly func TLOADDestinationShapeLegal(
    size_code: integer {1..12}, columns: integer {0..65535},
    valid_rows: integer {0..65535},
    valid_columns: integer {0..65535},
    data_type: TileDataType) => boolean
begin
    return TileDescriptorShapeLegal(TileSizeCodeBytes(size_code), columns,
        valid_rows, valid_columns, data_type);
end;

readonly func TLOADHandler() => TileSemanticHandler
begin
    return TileHandler_TLOAD;
end;

readonly func TLOADGMAddress(
    base_address: Word, row: integer {0..65535},
    column: integer {0..65535}, row_stride_bytes: Word,
    data_type: TileDataType) => Word
begin
    return TileElementAddress(
        base_address, row, column, row_stride_bytes, data_type);
end;

readonly func TLOADDenseStride(
    columns: integer {0..65535}, data_type: TileDataType) => Word
begin
    return TileDenseRowBytes(columns, data_type);
end;

pure func TLOADZeroMaskNoEffect(
    pe_mask: bits(4)) => boolean
begin
    return pe_mask == Zeros{4};
end;

pure func TLOADCubeDimensionsLegal(
    lb0_present: boolean, lb0: integer {0..65535},
    lb1_present: boolean, lb1: integer {0..65535},
    lb2_present: boolean) => boolean
begin
    return lb0_present && lb0 != 0 &&
           lb1_present && lb1 != 0 && !lb2_present;
end;

func TLOADToValue(tile: TileInfo, base_address: Word,
                  row_stride_bytes: Word) => TileInfo
begin
    // DOC-BEGIN: decode
    assert tile.allocated;
    if TileLayoutIsCube(tile.layout) then
        assert TileCubeDescriptorLegal(tile);
    end;
    // Complete packed carriers make the maximum U4 shape representable, but
    // an interpreter-sized translated-address array is still only a carrier
    // cache.  The fast case is limited to ordinary reset-backed zero-stride
    // packed loads and retains the normal translated probe/fault path.
    // DOC-END: decode

    // DOC-BEGIN: operation
    var packed_zero_fast = PackedTileDataTypeIsFourBit(tile.data_type) &&
        !_BundleExecutionMask.valid &&
        !TileLayoutIsCube(tile.layout) &&
        !_MemoryEventCaptureEnabled &&
        tile.defined_valid_elements == 0 &&
        row_stride_bytes == Zeros{PTO_XLEN} &&
        tile.valid_rows == tile.rows &&
        tile.valid_columns == tile.columns &&
        tile.rows * tile.columns ==
            PackedTileLogicalCapacity(tile.capacity_bytes, tile.data_type);
    if packed_zero_fast then
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            let address = TileElementAddress(base_address,
                0, column as integer {0..65535}, row_stride_bytes,
                tile.data_type);
            let probe = ProbeTileMemoryAccess(address, tile.data_type, FALSE);
            if RaiseDataAccessFault(probe, address) then return tile; end;
            if LoadTranslatedUnsigned(probe.translated_address,
                   TileMemoryElementBytes(tile.data_type)) !=
                   Zeros{PTO_XLEN} then
                packed_zero_fast = FALSE;
            end;
        end;
    end;
    if packed_zero_fast then
        return TileWithPackedZeroValidRegionDefined(tile);
    end;
    var result = tile;
    BeginMemoryReplay(ReadBPC(), MemoryShareability_IntraCore,
        MemoryRequestClass_Tile);
    // First-fault-only execution retains effects completed before the first
    // failing access. The destination is not marked complete until success.
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(tile,
                row as integer {0..65535}, column as integer {0..65535});
            if !BundleExecutionMaskActiveAt(
                   tile.layout, row as integer {0..65535},
                   column as integer {0..65535}) then
                let inactive_value = BundleExecutionMaskDestinationValue(
                    tile.layout, row as integer {0..65535},
                    column as integer {0..65535}, Zeros{PTO_XLEN});
                result = TileInfoWithLogicalElementAndDefined(
                    result, element, inactive_value, TRUE);
            else
            let address = TileElementAddress(base_address,
                row as integer {0..65535}, column as integer {0..65535},
                row_stride_bytes, tile.data_type);
            let probe = ProbeTileMemoryAccess(address, tile.data_type, FALSE);
            if RaiseDataAccessFault(probe, address) then
                FlushMemoryReplay();
                return result;
            end;
            let translated = probe.translated_address;
            let high_nibble = TileMemoryStridedByteHighNibble(
                column as integer {0..65535}, tile.data_type);
            let raw = LoadTranslatedUnsigned(translated,
                TileMemoryElementBytes(tile.data_type));
            RecordTileLoadEvent(translated,
                TileMemoryElementBytes(tile.data_type), raw,
                CurrentBundleMemoryOrder());
            CommitMemoryReplayEffect();
            result = TileInfoWithLogicalElement(result, element,
                DecodeTileMemoryElementRaw(raw, tile.data_type, high_nibble));
            result.defined_valid_elements =
                (result.defined_valid_elements + 1) as integer {0..524288};
            end;
        end;
    end;
    result = TileWithValidRegionDefined(result);
    if TileLayoutIsCube(result.layout) then
        result = TileWithPadding(result, CurrentBundlePadValue());
    end;
    CompleteMemoryReplay();
    return result;
    // DOC-END: operation
end;

func TLOAD(destination: TileIndex, base_address: Word,
           row_stride_bytes: Word)
begin
    _Tiles[[destination]] = TLOADToValue(
        _Tiles[[destination]], base_address, row_stride_bytes);
end;

func TLOADShared(shared_tile_id: SharedTileID, base_addresses: CorePEWords,
                 row_stride_bytes: CorePEWords,
                 size_code: integer {1..12},
                 rows: integer {1..65535}, columns: integer {1..65535},
                 valid_rows: integer {1..65535},
                 valid_columns: integer {1..65535},
                 data_type: TileDataType, layout: TileLayout,
                 pe_mask: bits(4))
begin
    let zero_packed_tile_elements = ZeroPackedTileDefinedElements();
    if pe_mask == Zeros{4} then return; end;
    let capacity_bytes = TileSizeCodeBytes(size_code);
    if rows < valid_rows || rows >
           DerivedTileRows(capacity_bytes, columns, data_type) ||
       !TileDescriptorShapeLegal(capacity_bytes, columns, valid_rows,
           valid_columns, data_type) then
        SetFault(Fault_TileLegality, ReadTPC());
        return;
    end;
    let derived_rows = DerivedTileRows(capacity_bytes, columns, data_type);
    if derived_rows * columns >
           TileLogicalElementCapacity(capacity_bytes, data_type) then
        SetFault(Fault_TileLegality, ReadTPC());
        return;
    end;
    var tile: TileInfo;
    tile.allocated = TRUE;
    tile.contents_defined = FALSE;
    tile.defined_elements = Zeros{PTO_MODEL_TILE_ELEMENTS};
    tile.defined_valid_elements = 0;
    tile.packed_defined_elements = zero_packed_tile_elements;
    tile.capacity_bytes = capacity_bytes;
    tile.rows = derived_rows;
    tile.columns = columns;
    tile.valid_rows = valid_rows;
    tile.valid_columns = valid_columns;
    tile.data_type = data_type;
    tile.predicate_basis_type = data_type;
    tile.layout = layout;
    tile.cube_k_repeat = 0;
    tile.cube_n_repeat = 0;
    tile.cube_cell_count = 0;
    tile.cube_storage_bytes = 0;
    if !SharedTileUpdateCompatible(shared_tile_id, tile, pe_mask) then
        SetFault(Fault_TileLegality, ReadTPC());
        return;
    end;
    let single_issuer = PEMaskPopulation(pe_mask) == 1;
    let actual_pe_assembly = _CurrentPEContextValid &&
        _BundleSharedBindings[[0]].valid &&
        _BundleSharedBindings[[0]].destination_assemble.valid &&
        _BundleSharedBindings[[0]].destination_assemble.init;
    var range_payload_elements: integer {0..524288} = 0;
    var actual_pe_source_offset_elements: integer {0..524287} = 0;
    if actual_pe_assembly then
        let assemble = _BundleSharedBindings[[0]].destination_assemble;
        let writer_size = assemble.size_code as integer {1..12};
        let writer_cells = ((TileSizeCodeBytes(writer_size) DIVRM
            PTO_TILE_CELL_BYTES) * 4) as integer {4..8192};
        let element_bits = TileElementBits(data_type)
            as integer {1..64};
        let writer_payload_elements = ((writer_cells * 32 * 8) DIVRM
            element_bits) as integer {1..524288};
        range_payload_elements = if single_issuer then
            TileLogicalElementCapacity(tile.capacity_bytes, tile.data_type)
            else writer_payload_elements;
        // The PE's logical source stripe follows the retained PE_MASK shape.
        // B.ASSEMBLE.offset is a destination range and is applied later by the
        // Shared candidate owner; it does not change which GM elements this PE
        // reads or the local index of that source fragment.
        let elements_per_pe_region = (TileLogicalElementCapacity(
            tile.capacity_bytes, tile.data_type) DIVRM 4)
                as integer {0..131072};
        // A singleton issuer retains PTO-TLOAD-MEMORY-001's whole-parent
        // source range even when it uses B.ASSEMBLE for the destination.
        // Only a multi-PE assembly maps each executing PE to its own logical
        // source stripe; the explicit B.ASSEMBLE offset remains destination
        // range metadata in either case.
        actual_pe_source_offset_elements = if single_issuer then 0 else
            ((_CurrentMemoryAgent as integer {0..3}) *
             elements_per_pe_region) as integer {0..524287};
    end;
    var single_agent: MemoryAgentId = 0;
    if single_issuer then
        for pe = 0 to PTO_MODEL_MEMORY_AGENTS - 1 do
            let agent = pe as MemoryAgentId;
            if pe_mask[PTOPEMaskBitOfPEIdentity(agent)] == '1' then
                single_agent = agent;
            end;
        end;
    end;
    // The maximum packed witness uses zero byte stride and a fresh Shared
    // record. Check every participating issuer through the ordinary
    // translated probe before publishing the complete carrier state.
    var packed_zero_fast = PackedTileDataTypeIsFourBit(tile.data_type) &&
        !actual_pe_assembly &&
        !_MemoryEventCaptureEnabled &&
        !SharedTileRecord(shared_tile_id).descriptor_valid &&
        tile.valid_rows == tile.rows &&
        tile.valid_columns == tile.columns &&
        tile.rows * tile.columns ==
            PackedTileLogicalCapacity(tile.capacity_bytes, tile.data_type) &&
        tile.capacity_bytes == 262144;
    if packed_zero_fast then
        for pe = 0 to PTO_MODEL_MEMORY_AGENTS - 1 do
            let agent = pe as MemoryAgentId;
            if pe_mask[PTOPEMaskBitOfPEIdentity(agent)] == '1' &&
               (base_addresses[[agent]] != Zeros{PTO_XLEN} ||
                row_stride_bytes[[agent]] != Zeros{PTO_XLEN}) then
                packed_zero_fast = FALSE;
            end;
        end;
    end;
    if packed_zero_fast then
        for pe = 0 to PTO_MODEL_MEMORY_AGENTS - 1 do
            let agent = pe as MemoryAgentId;
            if pe_mask[PTOPEMaskBitOfPEIdentity(agent)] == '1' then
                for column = 0 to tile.valid_columns - 1 looplimit 65536 do
                    let address = TileElementAddress(
                        base_addresses[[agent]], 0,
                        column as integer {0..65535},
                        row_stride_bytes[[agent]], tile.data_type);
                    let probe = ProbeTileMemoryAccess(address,
                        tile.data_type, FALSE);
                    if RaiseDataAccessFault(probe, address) then return; end;
                    if LoadTranslatedUnsigned(probe.translated_address,
                           TileMemoryElementBytes(tile.data_type)) !=
                           Zeros{PTO_XLEN} then
                        packed_zero_fast = FALSE;
                    end;
                end;
            end;
        end;
    end;
    if packed_zero_fast then
        let payload_mask = if single_issuer then '1111' else pe_mask;
        tile = TileWithPackedZeroSelectedMaxRegionDefined(tile, payload_mask);
        let updated = AtomicUpdateSharedTile(shared_tile_id, tile, pe_mask);
        assert updated;
        return;
    end;
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(tile,
                row as integer {0..65535}, column as integer {0..65535});
            let element_index = element as integer {0..524287};
            let region = SharedTileElementRegion(tile, element);
            let actual_pe = _CurrentMemoryAgent as integer {0..3};
            let in_actual_pe_source_range = !actual_pe_assembly ||
                (element_index >= actual_pe_source_offset_elements &&
                 element_index < actual_pe_source_offset_elements +
                     range_payload_elements);
            let selected = if _CurrentPEContextValid then
                (single_issuer ||
                 (region == actual_pe &&
                  pe_mask[PTOPEMaskBitOfPEIdentity(actual_pe)] == '1')) &&
                in_actual_pe_source_range
                else single_issuer ||
                    pe_mask[PTOPEMaskBitOfPEIdentity(region)] == '1';
            if selected then
                let agent = if _CurrentPEContextValid then
                    _CurrentMemoryAgent
                    else if single_issuer then single_agent
                    else region as MemoryAgentId;
                let high_nibble = TileMemoryStridedByteHighNibble(
                    column as integer {0..65535}, tile.data_type);
                let address = TileElementAddress(
                    base_addresses[[agent]], row as integer {0..65535},
                    column as integer {0..65535},
                    row_stride_bytes[[agent]], tile.data_type);
                let probe = ProbeTileMemoryAccess(address,
                    tile.data_type, FALSE);
                if RaiseDataAccessFault(probe, address) then
                    let updated = AtomicUpdateSharedTile(shared_tile_id,
                        tile, pe_mask);
                    assert updated;
                    return;
                end;
                let translated = probe.translated_address;
                let raw = LoadTranslatedUnsigned(translated,
                    TileMemoryElementBytes(tile.data_type));
                RecordTileLoadEventForAgent(agent, translated,
                    TileMemoryElementBytes(tile.data_type), raw,
                    CurrentBundleMemoryOrder());
                let destination_element = if actual_pe_assembly then
                    (element_index - actual_pe_source_offset_elements)
                        as PackedTileElementIndex
                    else element;
                tile = TileInfoWithLogicalElement(tile, destination_element,
                    LoadTileMemoryElement(translated, tile.data_type,
                        high_nibble));
                tile.defined_valid_elements =
                    (tile.defined_valid_elements + 1)
                        as integer {0..524288};
            end;
        end;
    end;
    if !actual_pe_assembly && (single_issuer || pe_mask == '1111') then
        tile.defined_valid_elements =
            (tile.valid_rows * tile.valid_columns) as integer {0..524288};
        tile.contents_defined = TRUE;
    end;
    let updated = AtomicUpdateSharedTile(shared_tile_id, tile, pe_mask);
    assert updated;
end;
