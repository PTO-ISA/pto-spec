// PTO-INSTRUCTION: {"assembly":["MSCATTER_MASK <bundle operands>"],"block":["BSTART.MSCATTER.MASK DataType","B.DATR Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT DataTile, IndexTile, mask=PE_MASK","B.IOT MaskTile, mask=PE_MASK, <last>","B.IOR BaseGPR, zero, zero, ->zero","BSTOP"],"catalog_indices":[79],"catalog_records":[{"arguments":[{"operand":"address"},{"operand":"source0"},{"operand":"source1"},{"operand":"source2"}],"command_mnemonic":"BSTART.MSCATTER.MASK","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["Layout"],"pad_union":"must-zero"},"disposition":"accepted-direct-operation","effect_contract":"MSCATTER_MASK","family":"TLSU","fault_contract":"ExecuteTileInstruction","function":7,"legality_handler":"TileOperandsLegal_MSCATTER_MASK","name":"MSCATTER_MASK","operands":[{"field":"address","role":"base-address"},{"field":"source0","role":"source"},{"field":"source1","role":"byte-displacement-indices"},{"field":"source2","role":"exact-predicate-mask"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","semantic_handler":"MSCATTER_MASK","semantic_summary":"Masked scatter using explicit byte displacements.","state_effects":["operand:address:base-address","operand:source0:source","operand:source1:byte-displacement-indices","operand:source2:exact-predicate-mask"]}],"classification":["memory-and-data-movement","irregular"],"contract":{"block_composition":["BSTART.MSCATTER.MASK DataType","B.DATR Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT DataTile, IndexTile, mask=PE_MASK","B.IOT MaskTile, mask=PE_MASK, <last>","B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)","BSTOP","When a GPR ExecutionMask is combined with a descriptor: B.IOR MaskLoGPR, MaskHiGPR, zero, ->zero, ExecMaskPresent (final record only; one/two mask words as required)"],"canonical_assembly":["MSCATTER_MASK <bundle operands>"],"defaults":["B.IOR is required: RegSrc0 selects the per-PE BaseGPR; RegSrc1, RegSrc2, and RegDst must encode zero.","LB0 supplies DataTile ValidCol, LB1 supplies ValidRow, and LB2 supplies the independent physical Col; canonical macros require Col and default ValidCol to Col. Physical B.DIM omission defaults remain owned by the B.DIM contract.","IndexTile entries are S32, U32, S64, or U64 byte displacements and are not scaled or decomposed.","For indexed TLSU, RegSrc0 is the unsigned per-PE GM base. When the first B.IOR is not a legacy GPR ExecutionMask record, the selector pair (RegSrc1, RegSrc2)=(0,0) means no range descriptor; any other pair selects full-width S64 MinIndexGPR and MaxIndexGPR relative byte displacements. The one-record ExecMaskPresent form keeps its legacy Base-plus-mask meaning. A descriptor with a GPR ExecutionMask uses an unflagged Base/Min/Max first record and one final contiguous mask record with ExecMaskPresent=1."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.MSCATTER.MASK DataType; B.DATR Layout (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT DataTile, IndexTile, mask=PE_MASK; B.IOT MaskTile, mask=PE_MASK, <last>; B.IOR BaseGPR, zero, zero, ->zero; BSTOP","B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)"],"exceptions":["Malformed bundle schema, nonzero unused B.IOR fields, unsupported datatype or layout, descriptor/shape mismatch, noncanonical predicate values, or an access fault rejects before effects."],"field_contracts":{"B.IOR.RegSrc0":{"ref":"PTO-FIELD-BLOCK-GPR-SELECTOR"}},"field_zero_meanings":{"B.IOR.RegSrc0":"The architectural zero register supplies GM base address zero."},"legality":["PredicateTile is an ordinary Local U8 predicate carrier with one 0x00 or 0x01 element per indexed transaction; every other value rejects before effects.","PredicateTile valid shape equals IndexTile valid shape and its producer DataType does not constrain the transfer DataType.","Packed four-bit uses Data.ValidCol == 2 * Index.ValidCol and one predicate controls the complete byte pair.","ROWMAJOR, CUBE_M16, and CUBE_M32 are accepted; CUBE_N8 is rejected.","Participating Local Tiles share the layout class and logical coordinates while retaining independent DataType, TSize, LB2, physical columns, and capacity.","B.IOR RegSrc0 supplies BaseGPR; RegSrc1, RegSrc2, and RegDst must encode zero.","A present range descriptor supplies signed 64-bit relative byte-displacement bounds, read from the current participating PE. The current request faults with Fault_TileLegality when MinIndex > MaxIndex, before its indexed memory or Tile destination effects; committed peer effects remain. Software certifies that every participating active indexed access start byte is within the inclusive bounds and that [Base+Min, Base+Max+AccessBytes) is nonwrapping in the 64-bit GM address domain; hardware does not validate each IndexTile value against the certificate."],"memory_effects":["Each enabled indexed transaction stores one transfer element, or one packed byte containing the low then high logical nibble, at BaseGPR plus the byte displacement.","A false predicate performs no address generation, translation, permission check, memory probe, event, access, or data-access fault."],"operands":[{"field":"address","role":"base-address"},{"field":"source0","role":"source data"},{"field":"source1","role":"byte-displacement indices"},{"field":"source2","role":"U8 PredicateTile"}],"ordering":["Existing PTO memory ordering and implementation-defined duplicate-address serialization are unchanged.","The optional descriptor is a conservative indexed access-set summary only. Absence or incomparable/possibly aliased translated ranges retain conservative dependence handling; interval disjointness may remove only conflict edges permitted by the existing PTO memory model and never weakens independent ordering constraints."],"standalone_opcode":false,"state_effects":["All three source descriptors and payloads persist unchanged after success or rejection.","On success only enabled-lane memory and event state changes; MSCATTER_MASK allocates no destination Tile."]},"depends_on":["PTO-ARCH-MEMORY-MODEL-ORDERING","PTO-BLOCK-MODEL-DISPATCH-INDEXED-TLSU-RANGE-SCHEMA","PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-MEMORY-ADDRESSING","PTO-TILE-MODEL-MEMORY-GATHER-SCATTER"],"engine":"TLSU","id":"PTO-TILE-MSCATTER-MASK","mnemonic":"MSCATTER_MASK","summary":"Masked scatter using explicit byte displacements.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-MSCATTER-MASK-PREDICATE-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// Operation MaskTile MUST use one U8 element per indexed transaction.
// RowMajor uses numeric U8. Local CUBE also admits U8 PredicateCell.
// The independent ExecutionMask MUST gate operation-mask reads and
// validation. Each active operation predicate MUST be 0x00 or 0x01.
// An active predicate of zero MUST suppress address generation,
// translation, permission checks, stores, and events.
// NDF-END: PTO-MSCATTER-MASK-PREDICATE-001
// NDF-BEGIN: PTO-MSCATTER-MASK-DUPLICATE-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// Duplicate enabled addresses MUST have an implementation-defined winner.
// B.CATR.atomic MUST NOT impose an internal enabled-lane order; it only makes
// the complete block effect non-interleavable.
// NDF-END: PTO-MSCATTER-MASK-DUPLICATE-001
// NDF-BEGIN: PTO-MSCATTER-MASK-TYPE-002
// ndf: kind=contract level=L1 layer=tile status=accepted
// MSCATTER_MASK MUST accept B8-NP, B16, B32, B64, and packed four-bit transfer
// data with S32, U32, S64, or U64 byte displacements. Packed four-bit data MUST
// use two adjacent logical nibbles per indexed byte and one predicate per pair.
// NDF-END: PTO-MSCATTER-MASK-TYPE-002
readonly func MSCATTERMASKOperation() => TileOperation
begin
    return TileOperation_MSCATTER_MASK;
end;
readonly func MSCATTERMASKHandler() => TileSemanticHandler
begin
    return TileHandler_MSCATTER_MASK;
end;

pure func MSCATTERMASKUsesByteDisplacements()
    => boolean
begin
    return TRUE;
end;

pure func MSCATTERMASKUsesMaskTile()
    => boolean
begin
    return TRUE;
end;

pure func MSCATTERMASKIsAtomicMemoryOperation()
    => boolean
begin
    return FALSE;
end;

pure func MSCATTERMASKWritesMemory()
    => boolean
begin
    return TRUE;
end;

func MSCATTER_MASK(base_address: Word, source: TileIndex,
                   indices: TileIndex, mask: TileIndex)
begin
    // DOC-BEGIN: decode
    let source_tile = _Tiles[[source]];
    let index_tile = _Tiles[[indices]];
    let mask_tile = _Tiles[[mask]];
    assert IndexedTLSUExecutionMaskContentsDefined(source);
    assert IndexedTLSUExecutionMaskContentsDefined(indices);
    assert IndexedTLSUPredicateValuesLegal(mask);
    assert IndexedTLSUDataShapeMatchesIndex(
        source_tile.valid_rows, source_tile.valid_columns,
        index_tile.valid_rows, index_tile.valid_columns,
        source_tile.data_type);
    assert index_tile.valid_rows == mask_tile.valid_rows;
    assert index_tile.valid_columns == mask_tile.valid_columns;
    assert source_tile.layout == index_tile.layout;
    assert source_tile.layout == mask_tile.layout;
    assert IndexedTLSUMemoryIndexDataTypeLegal(index_tile.data_type);
    assert IndexedTLSUOrdinaryTransferDataTypeLegal(source_tile.data_type);
    // DOC-END: decode

    // DOC-BEGIN: operation
    var lane_order: ScatterLaneOrder;
    var lane_count: integer {0..PTO_MODEL_TILE_ELEMENTS} = 0;
    var original_addresses: TilePayload;
    var translated_addresses: TilePayload;
    var values: TilePayload;
    for row = 0 to index_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to index_tile.valid_columns - 1 looplimit 65536 do
            let index_element = TileStorageIndex(index_tile,
                row as integer {0..65535}, column as integer {0..65535});
            if BundleExecutionMaskActiveAt(
                   index_tile.layout, row as integer {0..65535},
                   column as integer {0..65535}) &&
               ReadIndexedTLSUPredicate(mask,
                row as integer {0..65535},
                column as integer {0..65535}) then
                let address = TileMemoryByteDisplacementAddress(base_address,
                    index_tile.payload[[index_element]], index_tile.data_type);
                let probe = ProbeTileMemoryAccess(address,
                    source_tile.data_type, TRUE);
                if RaiseDataAccessFault(probe, address) then return; end;
                original_addresses[[index_element]] = address;
                translated_addresses[[index_element]] = probe.translated_address;
                let first_column = if TileDataTypeIsFourBit(
                    source_tile.data_type) then 2 * column else column;
                let first = TileLogicalLinearIndex(source_tile,
                    row as integer {0..65535},
                    first_column as integer {0..65535});
                values[[index_element]] = TileReadLogicalElement(
                    source_tile, first);
                if TileDataTypeIsFourBit(source_tile.data_type) then
                    let second = TileLogicalLinearIndex(source_tile,
                        row as integer {0..65535},
                        (first_column + 1) as integer {0..65535});
                    values[[index_element]][7:4] =
                        TileReadLogicalElement(source_tile, second)[3:0];
                end;
                lane_order[[lane_count]] = NaturalToWord(index_element);
                lane_count = (lane_count + 1) as
                    integer {0..PTO_MODEL_TILE_ELEMENTS};
            end;
        end;
    end;
    CommitIndexedScatterTransactions(source_tile.data_type, lane_order,
        lane_count, original_addresses, translated_addresses, values);
    // DOC-END: operation
end;
