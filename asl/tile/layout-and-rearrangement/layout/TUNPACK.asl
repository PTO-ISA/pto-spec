// PTO-INSTRUCTION: {"assembly":["TUNPACK <bundle operands>"],"block":["BSTART.SFU TUNPACK, U8/U16/U32/U64","B.DATR Layout (optional)","B.DIM LB0 (optional)","B.IOT source, ->destination","B.IOR unpack_control","BSTOP"],"catalog_indices":[97],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"source0"},{"operand":"scalar0"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["Layout"],"pad_union":"must-zero"},"disposition":"accepted-direct-operation","effect_contract":"TUNPACK","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":24,"legality_handler":"TileOperandsLegal_TUNPACK","mode":3,"name":"TUNPACK","operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source"},{"field":"scalar0","role":"unpack-control"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x078","semantic_handler":"TUNPACK","state_effects":["operand:destination0:destination","operand:source0:source","operand:scalar0:unpack-control"]}],"classification":["layout-and-rearrangement","layout"],"contract":{"block_composition":["BSTART.SFU TUNPACK, U8/U16/U32/U64","B.DATR Layout (optional)","B.DIM LB0/LB1/LB2 (optional)","B.IOT source, ->destination","B.IOR unpack_control","BSTOP"],"canonical_assembly":["TUNPACK <bundle operands>"],"defaults":["A nonzero PE mask requires exactly one B.IOR control input; RegSrc1, RegSrc2, and RegDst are zero."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.SFU TUNPACK, U8/U16/U32/U64; B.DATR Layout; B.DIM LB0; B.IOT source, ->destination; B.IOR a0; BSTOP"],"exceptions":["Unsupported storage, layout, or backing width; a selected interval outside a source word logical valid-byte span; an undefined selected byte; or illegal offset/count fields reject with Fault_TileLegality before effects.","CompleteBundleAtWithAcceptedApplicabilityRules supplies restart and completion behavior."],"field_contracts":{},"field_zero_meanings":{},"legality":["TUNPACK accepts Local Numeric CUBE_M16 or CUBE_M32 source backing with non-packed 8/16/32-bit or M32 64-bit elements.","BSTART selects U8, U16, U32, or U64 for the fresh destination. The control selects a contiguous byte field within each independent 32-bit source word.","Only selected source bytes are read. Every selected interval is inside its word logical valid-byte span and every selected byte has a defined containing element; each participating word produces one zero-filled result word; U64 joins complete low/high pairs and rejects odd tails."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source"},{"field":"scalar0","role":"unpack-control"}],"ordering":["Control and source validation precede destination publication."],"standalone_opcode":false,"state_effects":["Extract the selected byte field independently from each participating 32-bit raw-word slot, zero-fill the remainder, and publish one complete destination word per source word."]},"depends_on":["PTO-TILE-MODEL-EXECUTION-REARRANGEMENT","PTO-TILE-MODEL-LEGALITY-LAYOUT-REARRANGEMENT","PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-STATE-TYPES"],"engine":"SFU","id":"PTO-TILE-TUNPACK","mnemonic":"TUNPACK","summary":"Extract selected byte fields from 8/16/32-bit and M32 64-bit Local CUBE source carriers into U8/U16/U32/U64 destination words.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TUNPACK-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TUNPACK reads unchanged Local Numeric CUBE_M16 or CUBE_M32 source backing carriers with non-packed 8, 16, 32, or M32 64-bit elements. BSTART selects U8, U16, U32, or U64 for the destination operation type; source backing type need not equal it.
// The control selects one contiguous byte field within each independent 32-bit source word. A partial final source word participates when the selected interval lies within its logical valid-byte span. Only selected bytes are read, and each selected byte's containing element MUST be defined; unselected valid bytes and physical padding are not read.
// Each participating source word produces one complete valid 32-bit result word with selected bytes in its low bytes and zero in every remaining byte. U8/U16/U32 destinations publish that word directly; an M32 U64 destination joins each complete low/high result-word pair into one logical element and rejects an odd raw-word tail before effects. Destination columns are derived from raw-word count and BSTART element width. Validation precedes snapshot and atomic publication; TUNPACK performs no numeric conversion or status update.
// NDF-END: PTO-TUNPACK-CONTRACT-001
readonly func TUNPACKOperation() => TileOperation
begin
    return TileOperation_TUNPACK;
end;
readonly func TUNPACKHandler() => TileSemanticHandler
begin
    return TileHandler_TUNPACK;
end;

pure func TUNPACKDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return data_type == TileDataType_U8 ||
           data_type == TileDataType_U16 ||
           data_type == TileDataType_U32 ||
           data_type == TileDataType_U64;
end;

readonly func TUNPACKOperandsLegal(
    destination: TileIndex, source: TileIndex, control: Word) => boolean
begin
    return TileOperandsLegal_TUNPACK(destination, source, control);
end;

func ExecuteTUNPACK(
    destination: TileIndex, source: TileIndex, control: Word)
begin
    assert TUNPACKOperandsLegal(destination, source, control);
    TUNPACK(destination, source, control);
end;

func ExecuteTUNPACKToValue(destination: TileOutputValueTarget,
                    source: TileIndex, control: Word) => TileInfo
begin
    // DOC-BEGIN: decode
    let destination_tile = destination.value;
    let source_tile = _Tiles[[source]];
    let byte_offset = UInt(control[7:0]);
    let byte_count = UInt(control[15:8]);
    let words = TileCellRearrangementWordsPerRow(source_tile);
    var result = destination_tile;
    // DOC-END: decode

    // DOC-BEGIN: operation
    if destination_tile.data_type == TileDataType_U64 then
        for row = 0 to source_tile.valid_rows - 1 looplimit 65536 do
            for pair = 0 to (words DIVRM 2) - 1 looplimit 32768 do
                let column = pair as integer {0..65535};
                let destination_element = TileLogicalLinearIndex(
                    result, row as integer {0..65535}, column);
                var joined = Zeros{PTO_XLEN};
                if _BundleExecutionMask.valid &&
                   !_BundleExecutionMask.zero_inactive then
                    let base = _Tiles[[_BundleExecutionMask.merge_base]];
                    let base_element = TileLogicalLinearIndex(
                        base, row as integer {0..65535}, column);
                    joined = TileReadLogicalElement(base, base_element);
                end;
                for raw_word = 0 to 1 looplimit 2 do
                    let word_index = (pair * 2 + raw_word)
                        as integer {0..65535};
                    if BundleExecutionMaskActiveAt(
                           source_tile.layout, row as integer {0..65535},
                           word_index) then
                        let word_start = (word_index * 4)
                            as integer {0..262143};
                        var unpacked = Zeros{32};
                        for byte_index = 0 to byte_count - 1 looplimit 4 do
                            unpacked[(byte_index * 8) +: 8] =
                                TileReadCellByte(source_tile,
                                    row as integer {0..65535},
                                    (word_start + byte_offset + byte_index)
                                        as integer {0..262143});
                        end;
                        joined = TileCubeM32B64WithRawPlaneWord(
                            joined, unpacked, raw_word == 1);
                    end;
                end;
                result = TileInfoWithLogicalElementAndDefined(
                    result, destination_element, joined, TRUE);
            end;
        end;
        result = TileWithValidRegionDefined(result);
        result = TileWithPadding(result, TilePad_Null);
        return result;
    end;
    for row = 0 to source_tile.valid_rows - 1 looplimit 65536 do
        for word_index = 0 to words - 1 looplimit 65536 do
            let word_start = (word_index * 4) as integer {0..262143};
            if BundleExecutionMaskActiveAt(
                   source_tile.layout, row as integer {0..65535},
                   word_index as integer {0..65535}) then
                var unpacked = Zeros{PTO_XLEN};
                for byte_index = 0 to byte_count - 1 looplimit 4 do
                    unpacked[(byte_index * 8) +: 8] =
                        TileReadCellByte(source_tile,
                            row as integer {0..65535},
                            (word_start + byte_offset + byte_index)
                                as integer {0..262143});
                end;
                result = TileInfoWithCellWord(result,
                    row as integer {0..65535},
                    word_index as integer {0..65535}, unpacked);
            else
                let group_width = if destination_tile.data_type == TileDataType_U8 then 4
                    else if destination_tile.data_type == TileDataType_U16 then 2
                    else 1;
                for group_element = 0 to group_width - 1 looplimit 4 do
                    let column = (word_index * group_width + group_element)
                        as integer {0..65535};
                    let destination_element = TileLogicalLinearIndex(
                        result, row as integer {0..65535}, column);
                    var value = Zeros{PTO_XLEN};
                    if !_BundleExecutionMask.zero_inactive then
                        let base = _Tiles[[_BundleExecutionMask.merge_base]];
                        let base_element = TileLogicalLinearIndex(
                            base, row as integer {0..65535}, column);
                        value = TileReadLogicalElement(base, base_element);
                    end;
                    result = TileInfoWithLogicalElementAndDefined(
                        result, destination_element, value, TRUE);
                end;
            end;
        end;
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, TilePad_Null);
    return result;
    // DOC-END: operation
end;

func TUNPACK(destination: TileIndex, source: TileIndex, control: Word)
begin
    let destination_tile = _Tiles[[destination]];
    let source_tile = _Tiles[[source]];
    assert TileOperandsLegal_TUNPACK(destination, source, control);
    let byte_offset = UInt(control[7:0]);
    let byte_count = UInt(control[15:8]);
    let words = TileCellRearrangementWordsPerRow(source_tile);
    var result = destination_tile;
    if destination_tile.data_type == TileDataType_U64 then
        for row = 0 to source_tile.valid_rows - 1 looplimit 65536 do
            for pair = 0 to (words DIVRM 2) - 1 looplimit 32768 do
                let column = pair as integer {0..65535};
                let destination_element = TileLogicalLinearIndex(
                    result, row as integer {0..65535}, column);
                var joined = Zeros{PTO_XLEN};
                if _BundleExecutionMask.valid &&
                   !_BundleExecutionMask.zero_inactive then
                    let base = _Tiles[[_BundleExecutionMask.merge_base]];
                    let base_element = TileLogicalLinearIndex(
                        base, row as integer {0..65535}, column);
                    joined = TileReadLogicalElement(base, base_element);
                end;
                for raw_word = 0 to 1 looplimit 2 do
                    let word_index = (pair * 2 + raw_word)
                        as integer {0..65535};
                    if BundleExecutionMaskActiveAt(
                           source_tile.layout, row as integer {0..65535},
                           word_index) then
                        let word_start = (word_index * 4)
                            as integer {0..262143};
                        var unpacked = Zeros{32};
                        for byte_index = 0 to byte_count - 1 looplimit 4 do
                            unpacked[(byte_index * 8) +: 8] =
                                TileReadCellByte(source_tile,
                                    row as integer {0..65535},
                                    (word_start + byte_offset + byte_index)
                                        as integer {0..262143});
                        end;
                        joined = TileCubeM32B64WithRawPlaneWord(
                            joined, unpacked, raw_word == 1);
                    end;
                end;
                result = TileInfoWithLogicalElementAndDefined(
                    result, destination_element, joined, TRUE);
            end;
        end;
        result = TileWithValidRegionDefined(result);
        result = TileWithPadding(result, TilePad_Null);
        _Tiles[[destination]] = result;
        return;
    end;
    for row = 0 to source_tile.valid_rows - 1 looplimit 65536 do
        for word_index = 0 to words - 1 looplimit 65536 do
            let word_start = (word_index * 4) as integer {0..262143};
            if BundleExecutionMaskActiveAt(
                   source_tile.layout, row as integer {0..65535},
                   word_index as integer {0..65535}) then
                var unpacked = Zeros{PTO_XLEN};
                for byte_index = 0 to byte_count - 1 looplimit 4 do
                    unpacked[(byte_index * 8) +: 8] =
                        TileReadCellByte(source_tile,
                            row as integer {0..65535},
                            (word_start + byte_offset + byte_index)
                                as integer {0..262143});
                end;
                result = TileInfoWithCellWord(result,
                    row as integer {0..65535},
                    word_index as integer {0..65535}, unpacked);
            else
                let group_width = if destination_tile.data_type == TileDataType_U8 then 4
                    else if destination_tile.data_type == TileDataType_U16 then 2
                    else 1;
                for group_element = 0 to group_width - 1 looplimit 4 do
                    let column = (word_index * group_width + group_element)
                        as integer {0..65535};
                    let destination_element = TileLogicalLinearIndex(
                        result, row as integer {0..65535}, column);
                    var value = Zeros{PTO_XLEN};
                    if !_BundleExecutionMask.zero_inactive then
                        let base = _Tiles[[_BundleExecutionMask.merge_base]];
                        let base_element = TileLogicalLinearIndex(
                            base, row as integer {0..65535}, column);
                        value = TileReadLogicalElement(base, base_element);
                    end;
                    result = TileInfoWithLogicalElementAndDefined(
                        result, destination_element, value, TRUE);
                end;
            end;
        end;
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, TilePad_Null);
    _Tiles[[destination]] = result;
end;
