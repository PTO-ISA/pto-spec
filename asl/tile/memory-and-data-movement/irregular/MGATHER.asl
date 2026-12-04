// PTO-INSTRUCTION: {"assembly":["MGATHER <bundle operands>"],"block":["BSTART.MGATHER DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT IndexTile, mask=PE_MASK, <last>, ->DstTile<TSize>","B.IOR BaseGPR, zero, zero, ->zero","BSTOP"],"catalog_indices":[76],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"address"},{"operand":"source0"},{"runtime":"CurrentBundlePadValue"}],"command_mnemonic":"BSTART.MGATHER","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"MGATHER","family":"TLSU","fault_contract":"ExecuteTileInstruction","function":4,"legality_handler":"TileOperandsLegal_MGATHER","name":"MGATHER","operands":[{"field":"destination0","role":"destination"},{"field":"address","role":"base-address"},{"field":"source0","role":"indices"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","semantic_handler":"MGATHER","semantic_summary":"gather using explicit byte displacements.","state_effects":["operand:destination0:destination","operand:address:base-address","operand:source0:byte-displacement-indices","runtime:CurrentBundlePadValue:physical-padding"]}],"classification":["memory-and-data-movement","irregular"],"contract":{"block_composition":["BSTART.MGATHER DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT IndexTile, mask=PE_MASK, <last>, ->DstTile<TSize>","B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)","BSTOP","When a GPR ExecutionMask is combined with a descriptor: B.IOR MaskLoGPR, MaskHiGPR, zero, ->zero, ExecMaskPresent (final record only; one/two mask words as required)"],"canonical_assembly":["MGATHER <bundle operands>"],"defaults":["B.IOR is required: RegSrc0 selects the per-PE BaseGPR; RegSrc1, RegSrc2, and RegDst must encode zero.","LB0 supplies DataTile ValidCol, LB1 supplies ValidRow, and LB2 supplies the independent physical Col; canonical macros require Col and default ValidCol to Col. Physical B.DIM omission defaults remain owned by the B.DIM contract.","IndexTile entries are S32, U32, S64, or U64 byte displacements and are not scaled or decomposed.","For indexed TLSU, RegSrc0 is the unsigned per-PE GM base. When the first B.IOR is not a legacy GPR ExecutionMask record, the selector pair (RegSrc1, RegSrc2)=(0,0) means no range descriptor; any other pair selects full-width S64 MinIndexGPR and MaxIndexGPR relative byte displacements. The one-record ExecMaskPresent form keeps its legacy Base-plus-mask meaning. A descriptor with a GPR ExecutionMask uses an unflagged Base/Min/Max first record and one final contiguous mask record with ExecMaskPresent=1."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.MGATHER DataType; B.DATR PadValue, Layout (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT IndexTile, mask=PE_MASK, <last>, ->DstTile<TSize>; B.IOR BaseGPR, zero, zero, ->zero; BSTOP","B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)"],"exceptions":["Malformed bundle schema, nonzero unused B.IOR fields, unsupported datatype or layout, descriptor/shape mismatch, noncanonical predicate values, or an access fault rejects before effects."],"field_contracts":{"B.IOR.RegSrc0":{"ref":"PTO-FIELD-BLOCK-GPR-SELECTOR"}},"field_zero_meanings":{"B.IOR.RegSrc0":"The architectural zero register supplies GM base address zero."},"legality":["Non-packed transfer shapes match IndexTile; packed four-bit uses Data.ValidCol == 2 * Index.ValidCol and rejects incomplete pairs.","ROWMAJOR, CUBE_M16, and CUBE_M32 are accepted; CUBE_N8 is rejected.","Participating Local Tiles share the layout class and logical coordinates while retaining independent DataType, TSize, LB2, physical columns, and capacity.","B.IOR RegSrc0 supplies BaseGPR; RegSrc1, RegSrc2, and RegDst must encode zero.","A present range descriptor supplies signed 64-bit relative byte-displacement bounds, read from the current participating PE. The current request faults with Fault_TileLegality when MinIndex > MaxIndex, before its indexed memory or Tile destination effects; committed peer effects remain. Software certifies that every participating active indexed access start byte is within the inclusive bounds and that [Base+Min, Base+Max+AccessBytes) is nonwrapping in the 64-bit GM address domain; hardware does not validate each IndexTile value against the certificate."],"memory_effects":["Each indexed transaction loads one transfer element, or one packed byte containing the low then high logical nibble, at BaseGPR plus the byte displacement.","All valid addresses are preflighted before the first architectural effect."],"operands":[{"field":"destination0","role":"destination"},{"field":"address","role":"base-address"},{"field":"source0","role":"byte-displacement indices"}],"ordering":["Existing PTO memory ordering and implementation-defined duplicate-address serialization are unchanged.","The optional descriptor is a conservative indexed access-set summary only. Absence or incomparable/possibly aliased translated ranges retain conservative dependence handling; interval disjointness may remove only conflict edges permitted by the existing PTO memory model and never weakens independent ordering constraints."],"standalone_opcode":false,"state_effects":["The complete physical destination region is initialized to PadValue before active valid results are published.","On success the full physical destination region is defined; a failing attempt publishes no destination."]},"depends_on":["PTO-ARCH-MEMORY-MODEL-ORDERING","PTO-BLOCK-MODEL-DISPATCH-INDEXED-TLSU-RANGE-SCHEMA","PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-MEMORY-ADDRESSING","PTO-TILE-MODEL-MEMORY-GATHER-SCATTER-VALUES","PTO-TILE-MODEL-MEMORY-GATHER-SCATTER"],"engine":"TLSU","id":"PTO-TILE-MGATHER","mnemonic":"MGATHER","summary":"gather using explicit byte displacements.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-MGATHER-BYTE-DISPLACEMENT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// MGATHER MUST accept B8-NP, B16, B32, B64, and packed four-bit transfer data with
// S32, U32, S64, or U64 IndexTile elements. It MUST interpret each index as a
// full-width byte displacement, move raw carrier bits without numeric-validity
// rejection, probe the complete valid region before effects, and define the
// full physical destination using B.DATR padding outside the valid region.
// Packed four-bit transfers MUST map one index to one byte and two adjacent
// logical nibbles, with the low nibble first.
// NDF-END: PTO-MGATHER-BYTE-DISPLACEMENT-001
readonly func MGATHEROperation() => TileOperation
begin
    return TileOperation_MGATHER;
end;
readonly func MGATHERHandler() => TileSemanticHandler
begin
    return TileHandler_MGATHER;
end;

pure func MGATHERUsesByteDisplacements()
    => boolean
begin
    return TRUE;
end;

pure func MGATHERUsesMaskTile()
    => boolean
begin
    return FALSE;
end;

pure func MGATHERIsAtomicMemoryOperation()
    => boolean
begin
    return FALSE;
end;

pure func MGATHERWritesMemory()
    => boolean
begin
    return FALSE;
end;

func MGATHERToValue(destination: TileOutputValueTarget,
                    base_address: Word, indices: TileIndex,
                    pad_value: TilePadValue) => TileInfo
begin
    // DOC-BEGIN: decode
    let destination_tile = destination.value;
    let index_tile = _Tiles[[indices]];
    assert destination_tile.allocated &&
           destination_tile.storage_kind == TileStorage_Numeric &&
           IndexedTLSULayoutSupported(destination_tile.layout) &&
           (if TileLayoutIsCube(destination_tile.layout) then
                TileCubeDescriptorLegal(destination_tile)
            else
                TileDescriptorShapeLegal(destination_tile.capacity_bytes,
                    destination_tile.columns, destination_tile.valid_rows,
                    destination_tile.valid_columns,
                    destination_tile.data_type));
    assert IndexedTLSUExecutionMaskContentsDefined(indices);
    assert IndexedTLSUDataShapeMatchesIndex(
        destination_tile.valid_rows, destination_tile.valid_columns,
        index_tile.valid_rows, index_tile.valid_columns,
        destination_tile.data_type);
    assert destination_tile.layout == index_tile.layout;
    assert IndexedTLSUMemoryIndexDataTypeLegal(index_tile.data_type);
    assert IndexedTLSUOrdinaryTransferDataTypeLegal(destination_tile.data_type);
    // DOC-END: decode

    // DOC-BEGIN: operation
    var translated_addresses: TilePayload;
    for row = 0 to index_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to index_tile.valid_columns - 1 looplimit 65536 do
            if BundleExecutionMaskActiveAt(
                   index_tile.layout, row as integer {0..65535},
                   column as integer {0..65535}) then
                let index_element = TileStorageIndex(index_tile,
                    row as integer {0..65535},
                    column as integer {0..65535});
                let address = TileMemoryByteDisplacementAddress(base_address,
                    index_tile.payload[[index_element]], index_tile.data_type);
                let probe = ProbeTileMemoryAccess(address,
                    destination_tile.data_type, FALSE);
                if RaiseDataAccessFault(probe, address) then
                    return destination.value;
                end;
                translated_addresses[[index_element]] =
                    probe.translated_address;
            end;
        end;
    end;
    var result = destination_tile;
    for row = 0 to destination_tile.rows - 1 looplimit 65536 do
        for column = 0 to destination_tile.columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(destination_tile,
                row as integer {0..65535}, column as integer {0..65535});
            var inactive = FALSE;
            if row < destination_tile.valid_rows &&
               column < destination_tile.valid_columns then
                let transfer_column = if TileDataTypeIsFourBit(
                    destination_tile.data_type) then column DIVRM 2 else column;
                inactive = !BundleExecutionMaskActiveAt(
                    destination_tile.layout,
                    row as integer {0..65535},
                    transfer_column as integer {0..65535});
            end;
            let value = if inactive then
                IndexedGatherInactiveDestinationValueForOutput(destination,
                    row as integer {0..65535},
                    column as integer {0..65535})
            else TilePadValueForDataType(
                pad_value, destination_tile.data_type);
            result = TileInfoWithLogicalElementAndDefined(
                result, element, value, TRUE);
        end;
    end;
    for row = 0 to index_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to index_tile.valid_columns - 1 looplimit 65536 do
            if BundleExecutionMaskActiveAt(
                   index_tile.layout, row as integer {0..65535},
                   column as integer {0..65535}) then
            let index_element = TileStorageIndex(index_tile,
                row as integer {0..65535}, column as integer {0..65535});
            let raw = LoadTranslatedUnsigned(
                translated_addresses[[index_element]],
                TileMemoryElementBytes(destination_tile.data_type));
            RecordIndexedLoadEvent(translated_addresses[[index_element]],
                TileMemoryElementBytes(destination_tile.data_type), raw,
                CurrentBundleMemoryOrder());
            let first_column = if TileDataTypeIsFourBit(
                destination_tile.data_type) then 2 * column else column;
            let first = TileLogicalLinearIndex(result,
                row as integer {0..65535},
                first_column as integer {0..65535});
            result = TileInfoWithLogicalElementAndDefined(result, first,
                DecodeTileMemoryElementRaw(
                    raw, destination_tile.data_type, FALSE), TRUE);
            if TileDataTypeIsFourBit(destination_tile.data_type) then
                let second = TileLogicalLinearIndex(result,
                    row as integer {0..65535},
                    (first_column + 1) as integer {0..65535});
                result = TileInfoWithLogicalElementAndDefined(result, second,
                    DecodeTileMemoryElementRaw(
                        raw, destination_tile.data_type, TRUE), TRUE);
            end;
            end;
        end;
    end;
    return TileWithPhysicalRegionDefined(result);
    // DOC-END: operation
end;

func MGATHER(destination: TileIndex, base_address: Word,
             indices: TileIndex, pad_value: TilePadValue)
begin
    assert TileOperandsLegal_MGATHER(
        destination, base_address, indices, pad_value);
    let target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = MGATHERToValue(
        target, base_address, indices, pad_value);
end;

func MGATHER(destination: TileIndex, base_address: Word, indices: TileIndex)
begin
    MGATHER(destination, base_address, indices, TilePad_Null);
end;
