// PTO-UNIT: {"id":"PTO-TILE-MODEL-MEMORY-LOAD-STORE","surface":"tile","classification":["model","memory","load-store"],"depends_on":["PTO-ARCH-MEMORY-MODEL-FAULT-PRECISION","PTO-ARCH-MEMORY-MODEL-GM-OBLIGATIONS","PTO-ARCH-STATE-CORE-SYNCHRONIZATION","PTO-BLOCK-MODEL-OPERANDS-PORTABLE-CARRIERS","PTO-TILE-MODEL-DEFINEDNESS-ELEMENTS","PTO-TILE-MODEL-LEGALITY-EXECUTION-MASK-SOURCE-SCHEMA","PTO-TILE-MODEL-MEMORY-STRIDE"]}
pure func DecodeTileMemoryElementRaw(raw: Word,
                                     data_type: TileDataType,
                                     high_nibble: boolean) => Word
begin
    let element_bytes = TileMemoryElementBytes(data_type);
    if TileDataTypeIsFourBit(data_type) then
        if high_nibble then
            return ZeroExtend{PTO_XLEN}(raw[7:4]);
        else
            return ZeroExtend{PTO_XLEN}(raw[3:0]);
        end;
    else
        return NormalizeLoadedValue(raw, element_bytes,
            TileDataTypeIsSigned(data_type));
    end;
end;

readonly func LoadTileMemoryElement(translated_address: Word,
                                    data_type: TileDataType,
                                    high_nibble: boolean) => Word
begin
    let element_bytes = TileMemoryElementBytes(data_type);
    let raw = LoadTranslatedUnsigned(translated_address, element_bytes);
    return DecodeTileMemoryElementRaw(raw, data_type, high_nibble);
end;

func StoreTileMemoryElement(original_address: Word,
                            translated_address: Word,
                            data_type: TileDataType,
                            high_nibble: boolean,
                            value: Word) => Word
begin
    let element_bytes = TileMemoryElementBytes(data_type);
    if TileDataTypeIsFourBit(data_type) then
        let old_byte = LoadTranslatedUnsigned(translated_address, 1);
        var stored_byte: Byte = old_byte[7:0];
        if high_nibble then stored_byte[7:4] = value[3:0];
        else stored_byte[3:0] = value[3:0];
        end;
        let stored_value = ZeroExtend{PTO_XLEN}(stored_byte);
        StoreTranslatedForMemoryRequest(original_address, translated_address,
            1, stored_value, MemoryShareability_IntraCore,
            MemoryRequestClass_Tile);
        return stored_value;
    else
        let stored_value = NormalizeMemoryAccessValue(value, element_bytes);
        StoreTranslatedForMemoryRequest(original_address, translated_address,
            element_bytes, stored_value, MemoryShareability_IntraCore,
            MemoryRequestClass_Tile);
        return stored_value;
    end;
end;

func StoreIndexedMemoryElement(original_address: Word,
                               translated_address: Word,
                               data_type: TileDataType,
                               high_nibble: boolean,
                               value: Word) => Word
begin
    let element_bytes = TileMemoryElementBytes(data_type);
    if TileDataTypeIsFourBit(data_type) then
        let old_byte = LoadTranslatedUnsigned(translated_address, 1);
        var stored_byte: Byte = old_byte[7:0];
        if high_nibble then stored_byte[7:4] = value[3:0];
        else stored_byte[3:0] = value[3:0];
        end;
        let stored_value = ZeroExtend{PTO_XLEN}(stored_byte);
        StoreTranslatedForMemoryRequest(original_address, translated_address,
            1, stored_value, MemoryShareability_IntraCore,
            MemoryRequestClass_IndexedGenerated);
        return stored_value;
    else
        let stored_value = NormalizeMemoryAccessValue(value, element_bytes);
        StoreTranslatedForMemoryRequest(original_address, translated_address,
            element_bytes, stored_value, MemoryShareability_IntraCore,
            MemoryRequestClass_IndexedGenerated);
        return stored_value;
    end;
end;

func ProbeTileMemoryAccess(address: Word, data_type: TileDataType,
                           write: boolean) => DataAccessProbe
begin
    let element_bytes = TileMemoryElementBytes(data_type);
    return ProbeDataAccess(address, element_bytes, element_bytes, write);
end;

func TileWithPhysicalRegionDefined(tile: TileInfo) => TileInfo
begin
    var result = tile;
    for row = 0 to tile.rows - 1 looplimit 65536 do
        for column = 0 to tile.columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(tile,
                row as integer {0..65535},
                column as integer {0..65535});
            result = TileInfoWithLogicalElement(result, element,
                TileReadLogicalElement(tile, element));
        end;
    end;
    if TilePackedRowsHavePhysicalSlack(tile) then
        for row = 0 to tile.rows - 1 looplimit 65536 do
            result = TileInfoWithPackedRowSlack(result,
                row as integer {0..65535},
                TileReadLogicalElement(tile,
                    TilePackedRowSlackIndex(tile,
                        row as integer {0..65535})), TRUE);
        end;
    end;
    result.defined_valid_elements =
        (tile.valid_rows * tile.valid_columns) as integer {0..524288};
    result.contents_defined = TRUE;
    return result;
end;

readonly func TileStoreSourceGeneration(source: TileIndex) => Word
begin
    let slot = BundleLocalGenerationSlotForSource(source);
    if slot < 64 && _LocalGenerations[[slot]].generation_identity_valid then
        return _LocalGenerations[[slot]].generation_instance;
    end;
    return Zeros{PTO_XLEN};
end;

readonly func TileStoreHasActiveElements(tile: TileInfo,
                                        execution_mask:
                                            BundleExecutionMaskBinding)
                                        => boolean
begin
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            if BundleExecutionMaskActiveAt(tile.layout,
                   row as integer {0..65535},
                   column as integer {0..65535}) then return TRUE; end;
        end;
    end;
    return FALSE;
end;

func TileStoreFootprintIsValidated(tile: TileInfo,
    base_address: Word, row_stride_bytes: Word,
    execution_mask: BundleExecutionMaskBinding) => boolean
begin
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            if BundleExecutionMaskActiveAt(tile.layout,
                   row as integer {0..65535},
                   column as integer {0..65535}) then
                let address = TileElementAddress(base_address,
                    row as integer {0..65535},
                    column as integer {0..65535}, row_stride_bytes,
                    tile.data_type);
                let probe = ProbeTileMemoryAccess(address,
                    tile.data_type, TRUE);
                if probe.fault != Fault_None then return FALSE; end;
            end;
        end;
    end;
    return TRUE;
end;

type TileStoreProgressResult of enumeration {
    TileStoreProgress_Faulted,
    TileStoreProgress_Pending,
    TileStoreProgress_Completed
};
