// PTO-INSTRUCTION: {"assembly":["TSHUF <bundle operands>"],"block":["BSTART.SFU TSHUF, DataType","B.DATR Layout (optional)","B.DIM LB0 (optional)","B.IOT source, controls, ->destination","B.IOR shuffle_control","BSTOP"],"catalog_indices":[95],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"source0"},{"operand":"source1"},{"operand":"scalar0"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["Layout"],"pad_union":"must-zero"},"disposition":"accepted-direct-operation","effect_contract":"TSHUF","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":22,"legality_handler":"TileOperandsLegal_TSHUF","mode":3,"name":"TSHUF","operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source"},{"field":"source1","role":"controls"},{"field":"scalar0","role":"shuffle-control"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x076","semantic_handler":"TSHUF","state_effects":["operand:destination0:destination","operand:source0:source","operand:source1:controls","operand:scalar0:shuffle-control"]}],"classification":["layout-and-rearrangement","layout"],"contract":{"block_composition":["BSTART.SFU TSHUF, DataType","B.DATR Layout (optional)","B.DIM LB0/LB1/LB2 (optional)","B.IOT source, controls, ->destination","B.IOR shuffle_control","BSTOP"],"canonical_assembly":["TSHUF <bundle operands>"],"defaults":["A nonzero PE mask requires exactly one B.IOR control input; RegSrc1, RegSrc2, and RegDst are zero."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.SFU TSHUF, U32; B.DATR Layout; B.IOT source, controls, ->destination; B.IOR a0; BSTOP"],"exceptions":["Reserved control encodings reject with Fault_TileLegality before effects.","CompleteBundleAtWithAcceptedApplicabilityRules supplies restart and completion behavior."],"field_contracts":{},"field_zero_meanings":{},"legality":["TSHUF accepts Local CUBE_M16 data and Local CUBE_M32 data, including FP64/S64/U64 and U32 control Tiles with matching geometry.","The control word selects UP, DOWN, BFLY, or IDX; segment and boundary fields are checked before execution.","Raw 32-bit words are shuffled without byte permutation; M32 64-bit low and high words use independent controls and publish coherently."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"source"},{"field":"source1","role":"controls"},{"field":"scalar0","role":"shuffle-control"}],"ordering":["Source and control snapshots precede destination publication."],"standalone_opcode":false,"state_effects":["Perform independent PTX-style word shuffles for each active CUBE row/group."]},"depends_on":["PTO-TILE-MODEL-EXECUTION-REARRANGEMENT","PTO-TILE-MODEL-LEGALITY-LAYOUT-REARRANGEMENT","PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-STATE-TYPES"],"engine":"SFU","id":"PTO-TILE-TSHUF","mnemonic":"TSHUF","summary":"Shuffle raw 32-bit words across Local CUBE rows with an explicit control GPR.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TSHUF-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TSHUF selects raw 32-bit words inside independent power-of-two row segments.
// For an M32 64-bit carrier, its low and high words use the corresponding two
// U32 control columns independently and are joined into one coherent 64-bit
// destination publication. Control mode, segment, and boundary fields are
// checked before publication; SELF and ZERO define out-of-segment behavior.
// NDF-END: PTO-TSHUF-CONTRACT-001
readonly func TSHUFOperation() => TileOperation
begin
    return TileOperation_TSHUF;
end;
readonly func TSHUFHandler() => TileSemanticHandler
begin
    return TileHandler_TSHUF;
end;

pure func TSHUFDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileCubeDataTypeSupported(data_type);
end;

readonly func TSHUFOperandsLegal(
    destination: TileIndex, source: TileIndex,
    controls: TileIndex, control: Word) => boolean
begin
    return TileOperandsLegal_TSHUF(destination, source, controls, control);
end;

func ExecuteTSHUF(
    destination: TileIndex, source: TileIndex,
    controls: TileIndex, control: Word)
begin
    assert TSHUFOperandsLegal(
        destination, source, controls, control);
    TSHUF(destination, source, controls, control);
end;

func ExecuteTSHUFToValue(destination: TileOutputValueTarget,
                  source: TileIndex, controls: TileIndex,
                  control: Word) => TileInfo
begin
    // DOC-BEGIN: decode
    let destination_tile = destination.value;
    let source_tile = _Tiles[[source]];
    let controls_tile = _Tiles[[controls]];
    let mode = UInt(control[7:0]);
    let segment_code = UInt(control[15:8]);
    let boundary = UInt(control[23:16]);
    let segment_width = if segment_code == 0 then 2
        else if segment_code == 1 then 4
        else if segment_code == 2 then 8
        else if segment_code == 3 then 16
        else 32;
    var result = destination_tile;
    // DOC-END: decode

    // DOC-BEGIN: operation
    for row = 0 to source_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to source_tile.valid_columns - 1 looplimit 65536 do
            var value = Zeros{PTO_XLEN};
            if BundleExecutionMaskActiveAt(
                   source_tile.layout, row as integer {0..65535},
                   column as integer {0..65535}) then
                let first_word = TileCellRearrangementElementWordIndex(
                    source_tile.data_type,
                    column as integer {0..65535});
                let raw_words = if TileElementBits(source_tile.data_type) == 64
                    then 2 else 1;
                for raw_word = 0 to raw_words - 1 looplimit 2 do
                    let word_index = (first_word + raw_word)
                        as integer {0..65535};
                    let control_element = TileLogicalLinearIndex(
                        controls_tile, row as integer {0..65535}, word_index);
                    let control_word = TileReadLogicalElement(
                        controls_tile, control_element);
                    let (source_required, source_row) = TileShuffleSelectedRow(
                        control_word, row as integer {0..65535},
                        source_tile.valid_rows as integer {1..65535},
                        source_tile.layout,
                        segment_width, mode as integer {0..3},
                        boundary as integer {0..1});
                    if source_required then
                        let source_element = TileLogicalLinearIndex(
                            source_tile, source_row,
                            column as integer {0..65535});
                        let source_value = TileReadLogicalElement(
                            source_tile, source_element);
                        if raw_words == 2 then
                            value = TileCubeM32B64WithRawPlaneWord(
                                value,
                                TileCubeM32B64RawPlaneWord(
                                    source_value, raw_word == 1),
                                raw_word == 1);
                        else value = source_value;
                        end;
                    end;
                end;
            else
                value = BundleExecutionMaskDestinationValue(
                    destination_tile.layout, row as integer {0..65535},
                    column as integer {0..65535}, Zeros{PTO_XLEN});
            end;
            let destination_element = TileLogicalLinearIndex(
                result, row as integer {0..65535},
                column as integer {0..65535});
            result = TileInfoWithLogicalElement(
                result, destination_element, value);
        end;
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, TilePad_Null);
    return result;
    // DOC-END: operation
end;

func TSHUF(destination: TileIndex, source: TileIndex,
           controls: TileIndex, control: Word)
begin
    let destination_tile = _Tiles[[destination]];
    let source_tile = _Tiles[[source]];
    let controls_tile = _Tiles[[controls]];
    assert TileOperandsLegal_TSHUF(destination, source, controls, control);
    let mode = UInt(control[7:0]);
    let segment_code = UInt(control[15:8]);
    let boundary = UInt(control[23:16]);
    let segment_width = if segment_code == 0 then 2
        else if segment_code == 1 then 4
        else if segment_code == 2 then 8
        else if segment_code == 3 then 16
        else 32;
    var result = destination_tile;
    for row = 0 to source_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to source_tile.valid_columns - 1 looplimit 65536 do
            var value = Zeros{PTO_XLEN};
            if BundleExecutionMaskActiveAt(
                   source_tile.layout, row as integer {0..65535},
                   column as integer {0..65535}) then
                let first_word = TileCellRearrangementElementWordIndex(
                    source_tile.data_type,
                    column as integer {0..65535});
                let raw_words = if TileElementBits(source_tile.data_type) == 64
                    then 2 else 1;
                for raw_word = 0 to raw_words - 1 looplimit 2 do
                    let word_index = (first_word + raw_word)
                        as integer {0..65535};
                    let control_element = TileLogicalLinearIndex(
                        controls_tile, row as integer {0..65535}, word_index);
                    let control_word = TileReadLogicalElement(
                        controls_tile, control_element);
                    let (source_required, source_row) = TileShuffleSelectedRow(
                        control_word, row as integer {0..65535},
                        source_tile.valid_rows as integer {1..65535},
                        source_tile.layout,
                        segment_width, mode as integer {0..3},
                        boundary as integer {0..1});
                    if source_required then
                        let source_element = TileLogicalLinearIndex(
                            source_tile, source_row,
                            column as integer {0..65535});
                        let source_value = TileReadLogicalElement(
                            source_tile, source_element);
                        if raw_words == 2 then
                            value = TileCubeM32B64WithRawPlaneWord(
                                value,
                                TileCubeM32B64RawPlaneWord(
                                    source_value, raw_word == 1),
                                raw_word == 1);
                        else value = source_value;
                        end;
                    end;
                end;
            else
                value = BundleExecutionMaskDestinationValue(
                    destination_tile.layout, row as integer {0..65535},
                    column as integer {0..65535}, Zeros{PTO_XLEN});
            end;
            let destination_element = TileLogicalLinearIndex(
                result, row as integer {0..65535},
                column as integer {0..65535});
            result = TileInfoWithLogicalElement(
                result, destination_element, value);
        end;
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, TilePad_Null);
    _Tiles[[destination]] = result;
end;
