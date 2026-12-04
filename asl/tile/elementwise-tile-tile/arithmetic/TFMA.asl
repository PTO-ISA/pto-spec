// PTO-INSTRUCTION: {"assembly":["TFMA <bundle operands>"],"block":["BSTART.VEC TFMA, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcLeft, SrcRight, mask=PE_MASK","B.IOT SrcAddend, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"catalog_indices":[24],"catalog_records":[{"arguments":[{"operand":"destination0"},{"operand":"source0"},{"operand":"source1"},{"operand":"source2"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"TFMA","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":28,"legality_handler":"TileOperandsLegal_TFMA","mode":0,"name":"TFMA","operands":[{"field":"destination0","role":"destination"},{"field":"source0","role":"multiplicand-left"},{"field":"source1","role":"multiplicand-right"},{"field":"source2","role":"addend"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x01C","semantic_handler":"TFMA","state_effects":["operand:destination0:destination","operand:source0:multiplicand-left","operand:source1:multiplicand-right","operand:source2:addend"]}],"classification":["elementwise-tile-tile","arithmetic"],"contract":{"block_composition":["BSTART.VEC TFMA, DataType","B.DATR PadValue, Layout (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcLeft, SrcRight, mask=PE_MASK","B.IOT SrcAddend, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"canonical_assembly":["TFMA <bundle operands>"],"defaults":["LB0 is required and supplies nonzero ValidCol; omitted LB1 defaults ValidRow to one and omitted LB2 defaults Col to ValidCol. Physical rows derive exactly from TSize, Col, and DataType.","Omitted B.DATR selects PadValue=Null; explicit 00, 01, 10, and 11 select Zero, Max, Min, and Null.","TFMA uses the selected numeric profile's fixed/default arithmetic rounding. It does not consume encoded RMode, Sat, or Canonicalize fields."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.VEC TFMA, FP32; B.DIM LB0=ValidCol; B.IOT SrcLeft, SrcRight, mask=PE_MASK; B.IOT SrcAddend, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP"],"exceptions":["Malformed or surplus bindings, B.IOR or B.IOS, unequal masks, missing or invalid dimensions, unsupported DataType, non-selected layout, undefined source elements, mismatched descriptors, or invalid floating encodings raise Fault_TileLegality before effects.","An unrepresentable destination shape, unavailable renamed destination, insufficient per-PE TSize, or exhausted architectural Tile capacity raises Fault_TileAllocation before allocation.","A signaling NaN, zero multiplied by infinity, infinity multiplied by zero, or an infinite product added to an opposite-signed infinity produces a quiet NaN and records floating invalid without a synchronous trap."],"field_contracts":{},"field_zero_meanings":{},"legality":["TFMA is selected by the TEPL encoding carrier Mode 0 Function 28, canonically assembled with BSTART.VEC, and has no standalone opcode.","Exactly two ordered Local B.IOT bindings are required: the first supplies two multiplicands without a destination or last marker; the second supplies the addend and one new destination and terminates the sequence.","DataType is exactly one of FP64, S64, U64, FP16, FP32, or BF16.","All three sources and the destination match physical shape, valid shape, selected layout, DataType, and PE_MASK; every valid source element is defined.","Only B.DATR PadValueOrByteId is applicable. Explicit nondefault CMode, Sat, Canonicalize, secondary DataType, RMode, is illegal.","B.IOR and B.IOS are illegal. All participating B.IOT masks are equal; PE_MASK zero is a strict no-op before source reads, allocation, arithmetic, flags, padding, or descriptor effects.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"new renamed Local destination"},{"field":"source0","role":"left multiplicand Local source"},{"field":"source1","role":"right multiplicand Local source"},{"field":"source2","role":"fused addend Local source"}],"ordering":["Complete schema, dimension, DataType, layout, source-definedness, source-encoding, PE_MASK, destination-name, and capacity preflight precedes all three source snapshots.","Duplicate sources and any source-to-destination alias observe complete pre-operation source payloads. Sources persist after both successful and rejected blocks.","The complete result payload, selected padding definedness, sticky numeric flags, and renamed destination descriptor publish as one architectural operation; rejection has no architectural effect."],"standalone_opcode":false,"state_effects":["For floating DataTypes, each valid destination element is one fused left multiplied by right plus addend operation with no rounded intermediate product and one final profile rounding.","For signed and unsigned integer DataTypes, each valid destination element is left multiplied by right plus addend modulo the element width; carrier bits above that width are zero.","The selected PadValue defines or leaves undefined the physical destination region outside ValidRow by ValidCol without changing any source descriptor or source payload."]},"depends_on":["PTO-TILE-MODEL-EXECUTION-FUSED-MULTIPLY-ADD","PTO-TILE-MODEL-LEGALITY-INDEXED-LAYOUT"],"engine":"VEC","id":"PTO-TILE-TFMA","mnemonic":"TFMA","summary":"Fused typed elementwise multiply-add over three Local Tile sources.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TFMA-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TFMA MUST select VEC Mode 0 Function 28 and MUST execute one same-type fused
// elementwise left multiplied by right plus addend operation. The supported
// DataTypes MUST be exactly FP64, S64, U64, FP16, FP32, and BF16; every other
// DataType MUST reject before effects. The closed two-B.IOT schema, PadValue,
// exceptional floating cases, complete preflight, three-source snapshot, and
// atomic publication MUST follow the owning TFMA legality and execution units.
// Rejection MUST precede every architectural effect.
// Omitted B.DATR or Layout=NORM MUST select RowMajor; Layout 29 MUST select CUBE_M32 and Layout 31 MUST select CUBE_M16. All numeric Local operands MUST use the selected layout; CUBE_N8, Shared and mixed layouts remain illegal.
// NDF-END: PTO-TFMA-CONTRACT-001
readonly func TFMAOperation() => TileOperation
begin
    return TileOperation_TFMA;
end;
pure func TFMADataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileFusedMultiplyAddDataTypeSupported(data_type);
end;

readonly func TFMAOperandsLegal(
    destination: TileIndex,
    source_left: TileIndex,
    source_right: TileIndex,
    addend: TileIndex) => boolean
begin
    return TileOperandsLegal_TFMA(
        destination,
        source_left,
        source_right,
        addend);
end;

func TFMAValue(
    data_type: TileDataType,
    left: Word,
    right: Word,
    addend: Word) => (Word, bits(5))
begin
    return TileFixedFusedMultiplyAddValue(
        data_type,
        left,
        right,
        addend);
end;

readonly func TFMAHandler() => TileSemanticHandler
begin
    return TileHandler_TFMA;
end;

func ExecuteTFMA(
    destination: TileIndex,
    source_left: TileIndex,
    source_right: TileIndex,
    addend: TileIndex)
begin
    TFMA(
        destination,
        source_left,
        source_right,
        addend);
end;

func TFMAWithDestinationValue(
    destination: TileOutputValueTarget,
    source_left: TileIndex,
    source_right: TileIndex,
    addend: TileIndex) => TileInfo
begin
    // DOC-BEGIN: decode
    let destination_tile = destination.value;
    let left_tile = _Tiles[[source_left]];
    let right_tile = _Tiles[[source_right]];
    let addend_tile = _Tiles[[addend]];
    // DOC-END: decode

    // DOC-BEGIN: operation
    var result_tile = destination_tile;
    var flags = Zeros{5};
    for row = 0 to destination_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to destination_tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(
                destination_tile,
                row as integer {0..65535},
                column as integer {0..65535});
            var result = Zeros{PTO_XLEN};
            var element_flags = Zeros{5};
            if BundleExecutionMaskActiveAt(
                   destination_tile.layout, row as integer {0..65535},
                   column as integer {0..65535}) then
                let (active_result, active_flags) =
                    TileFixedFusedMultiplyAddValue(
                        destination_tile.data_type,
                        TileReadLogicalElement(left_tile, element),
                        TileReadLogicalElement(right_tile, element),
                        TileReadLogicalElement(addend_tile, element));
                result = active_result;
                element_flags = active_flags;
            else
                result = BundleExecutionMaskDestinationValue(
                    destination_tile.layout, row as integer {0..65535},
                    column as integer {0..65535}, Zeros{PTO_XLEN});
            end;
            result_tile = TileInfoWithLogicalElement(result_tile, element,
                result);
            flags = flags OR element_flags;
        end;
    end;
    result_tile = TileWithValidRegionDefined(result_tile);
    result_tile = TileWithPadding(
        result_tile,
        CurrentBundlePadValue());
    ScalarFPRecordFlags(flags);
    return result_tile;
    // DOC-END: operation
end;

func TFMA(
    destination: TileIndex,
    source_left: TileIndex,
    source_right: TileIndex,
    addend: TileIndex)
begin
    assert TileOperandsLegal_TFMA(
        destination,
        source_left,
        source_right,
        addend);
    let target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = TFMAWithDestinationValue(
        target, source_left, source_right, addend);
end;
