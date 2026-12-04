// PTO-INSTRUCTION: {"assembly":["TROWEXPANDDIV <bundle operands>"],"block":["BSTART.SFU TROWEXPANDDIV, DataType","B.DATR Layout, PadValue (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, BroadcastTile, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"catalog_indices":[48],"catalog_records":[{"arguments":[{"constant":"TileExpand_DIV"},{"constant":"TileAxis_Row"},{"operand":"destination0"},{"operand":"source0"},{"operand":"source1"}],"command_mnemonic":"BSTART.TEPL","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["Layout","PadValueOrByteId","RMode"],"pad_union":"pad-value","conditional_nonzero_fields":{"RMode":{"semantic_name":"BroadcastByteOffset","encoded_bits":"B.DATR[17:15]","applies_when":["CUBE_M16","CUBE_M32"],"otherwise":"RowMajor requires zero","default":0}}},"disposition":"accepted-direct-operation","effect_contract":"ExecuteTileExpand","family":"TEPL","fault_contract":"ExecuteTileInstruction","function":8,"legality_handler":"TileOperandsLegal_ExecuteTileExpand","mode":2,"name":"TROWEXPANDDIV","operands":[{"field":"destination0","role":"new Local same-type numeric destination"},{"field":"source0","role":"persistent Local full-shape numeric source"},{"field":"source1","role":"persistent Local row-broadcast source; CUBE_M16/M32 select an operation-typed slot within the first bound CELL"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","selector":"0x048","semantic_handler":"ExecuteTileExpand","state_effects":["operand:destination0:new-local-same-type-destination","operand:source0:persistent-local-full-shape-source","operand:source1:persistent-local-row-broadcast-source","runtime:CurrentBundlePadValue:numeric-padding"]}],"classification":["reduce-and-expand","row-expansion"],"contract":{"block_composition":["BSTART.SFU TROWEXPANDDIV, DataType","B.DATR Layout, RMode=BroadcastByteOffset for CUBE_M16/M32, PadValue (optional)","B.DIM LB0=ValidCol","B.DIM LB1=ValidRow (optional)","B.DIM LB2=Col (optional)","B.IOT SrcTile, BroadcastTile, mask=PE_MASK, <last>, ->DstTile<TSize>","BSTOP"],"canonical_assembly":["TROWEXPANDDIV <bundle operands>"],"defaults":["LB0 is required and supplies nonzero ValidCol. Omitted LB1 selects ValidRow=1. Omitted LB2 selects Col=ValidCol; every explicitly present dimension must be nonzero.","Omitted B.DATR selects PadValue=Null. Explicit PadValue 00, 01, 10, and 11 select Zero, Max, Min, and Null.","For every valid destination element, compute source0[r,c] / BroadcastTile[r,BroadcastSlot] at the selected element width.","Integer width, floating rounding, exceptional values, signed-zero behavior, and numeric status are exactly the corresponding TDIV typed operation.","A selected zero integer broadcast element is illegal before effects; floating positive and negative zero use the floating profile.","For CUBE_M32 and CUBE_M16, B.DATR.RMode[2:0] is the unsigned BroadcastByteOffset 0..7, not a numeric rounding selector. Omitted B.DATR selects offset zero. The offset is interpreted using the source operation DataType and selects a logical slot within the first CELL of the bound broadcast Tile; B.SUBVIEW selects a CELL/range before this in-CELL selection."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.SFU TROWEXPANDDIV, DataType; B.DATR Layout, PadValue (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT SrcTile, BroadcastTile, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP"],"exceptions":["A malformed binding stream, B.IOR or B.IOS presence, missing or zero dimension, unsupported DataType or EXPDIF pair, unsupported or mixed layout, undefined source element, mismatched source geometry, or invalid consumed arithmetic/EXPDIF operation-view encoding raises Fault_TileLegality before effects. Ignored extra broadcast elements remain defined but are not encoding-validated.","An unrepresentable destination shape, insufficient TSize, unavailable renamed destination, or exhausted Tile capacity raises Fault_TileAllocation before destination publication.","All valid results, numeric status, selected padding definedness, and the renamed destination descriptor publish atomically; rejection publishes none.","After existing bundle and B.SUBVIEW preparation succeeds, an illegal CUBE byte offset, alignment, CELL slot, or valid-column selection raises Fault_TileLegality before source snapshot, destination allocation or publication, numeric status, or payload effects. PE_MASK=0000 keeps the strict no-effect path and skips this operation-specific selector check."],"field_contracts":{"B.DATR.PadValueOrByteId":{"ref":"PTO-FIELD-BLOCK-PADVALUE-OR-BYTEID"}},"field_zero_meanings":{"B.DATR.PadValueOrByteId":"Zero padding when B.DATR is present; omission selects Null.","B.DIM.LB0":"Zero is illegal because LB0 is required and ValidCol is nonzero.","B.DIM.LB1":"Omission selects ValidRow one; an explicitly encoded zero is illegal.","B.DIM.LB2":"Omission selects Col equal to ValidCol; an explicitly encoded zero is illegal.","B.DATR.RMode":"Omission or zero selects BroadcastByteOffset=0; CUBE_M16/M32 row expansion uses the operation-typed byte offset, while RowMajor requires zero."},"legality":["TROWEXPANDDIV is selected by the TEPL raw encoding carrier Mode 2 Function 8; canonical execution-engine assembly is BSTART.SFU and there is no standalone opcode.","Exactly one terminating Local B.IOT supplies one persistent full-shape source, one persistent row broadcast source with at least one valid column, and one newly allocated Local destination.","The exact legal DataTypes are FP64, FP32, TF32, HF32, FP16, BF16, E4M3, E5M2, S64, S32, S16, S8, U64, U32, U16, and U8.","The BSTART DataType is both the source operation DataType and destination DataType. Each source backing DataType may differ only through an equal-width non-packed carrier view; raw bits are interpreted under the operation DataType without retagging or numeric conversion.","The broadcast source has ValidRows equal to destination.ValidRows and ValidColumns >= 1. Without ExecutionMask its entire valid region remains required to be defined; with ExecutionMask, only the selected BroadcastTile[r,BroadcastSlot] for a row with an active destination coordinate must be defined. Other columns supply no broadcast value.","The full-shape source and destination have identical logical valid geometry and the selected layout; physical geometry is derived per layout.","Without ExecutionMask, each source valid region remains fully defined. With ExecutionMask, only full-shape source coordinates consumed by active destinations and the selected broadcast element for each row with an active destination coordinate must be defined. Numeric encoding validation uses the source operation DataType for consumed full-shape elements and the selected broadcast element; unselected broadcast columns are not encoding-validated. Inactive rows contribute no source read, encoding validation, or numeric-status flags.","Layout, PadValueOrByteId, and operation-specific RMode are applicable as encoded by the selected layout; RMode means BroadcastByteOffset only for CUBE_M16/M32 and must be zero for RowMajor. B.IOR and B.IOS are illegal.","All operands share one PE_MASK; PE_MASK=0000 is a strict no-op before descriptor reads, allocation, faults, status, or payload effects.","For CUBE_M32/CUBE_M16, the source-operation-typed BroadcastSlot is BroadcastByteOffset DIV ElementBytes. The offset must be less than the 4-byte lower-width M32 or 8-byte M16 per-row CELL slice (a b64 M32 group spans 8 bytes across the pair), aligned to ElementBytes, and select a slot below both TileCubeCellColumns(Layout, SourceOperationDataType) and BroadcastTile.ValidColumns. The selector addresses only the first logical CELL group of the bound broadcast Tile, including both planes for b64 M32; B.SUBVIEW selects a later CELL/range when needed. RowMajor requires RMode zero.","A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage."],"memory_effects":["none"],"operands":[{"field":"destination0","role":"new Local same-type numeric destination"},{"field":"source0","role":"persistent Local full-shape numeric source"},{"field":"source1","role":"persistent Local row broadcast source; only the selected BroadcastSlot supplies values through the BSTART operation view"}],"ordering":["Complete schema, attribute, dimension, type, descriptor, source-definedness, source-encoding, mask, capacity, name-allocation, and storage preflight precedes every source snapshot.","All source payloads are snapshotted before result construction; sources persist and legal aliases use read-old/write-new behavior.","Numeric status, all valid results, selected padding definedness, and the renamed destination descriptor publish atomically; rejection publishes none."],"standalone_opcode":false,"state_effects":["For every valid destination element, compute source0[r,c] / operation-view BroadcastTile[r,BroadcastSlot] at the selected element width.","Integer width, floating rounding, exceptional values, signed-zero behavior, and numeric status are exactly the corresponding TDIV typed operation.","A selected zero integer broadcast element is illegal before effects; floating positive and negative zero use the floating profile.","Apply the selected PadValue to physical destination coordinates outside the valid result rectangle.","Publish the complete renamed destination atomically after every element succeeds.","For CUBE_M32/M16 row expansion, splat the source-operation-typed BroadcastTile[r,BroadcastSlot] selected by B.DATR.RMode; RowMajor continues to use BroadcastTile[r,BroadcastSlot]."]},"depends_on":["PTO-BLOCK-MODEL-DISPATCH-EXPANSION-SCHEMA","PTO-TILE-MODEL-EXECUTION-EXPANSION","PTO-TILE-MODEL-LEGALITY-REDUCTION-AND-EXPANSION","PTO-ARCH-STATE-NUMERIC-STATUS"],"engine":"SFU","id":"PTO-TILE-TROWEXPANDDIV","mnemonic":"TROWEXPANDDIV","summary":"Divide a full-shape source by a selected row-broadcast element with exact typed semantics.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TROWEXPANDDIV-CONTRACT-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// The selected Local CUBE_M32/CUBE_M16 layout interprets B.DATR.RMode[2:0] as unsigned BroadcastByteOffset 0..7, not rounding; omission selects zero. The operation-typed slot is offset DIV ElementBytes within the first CELL of the bound broadcast descriptor, after any CELL/range selection by B.SUBVIEW.
// The offset must be within the 4-byte M32 or 8-byte M16 per-row CELL slice, element-aligned, and select a slot below the CELL column count and BroadcastTile.ValidColumns. RowMajor still requires zero, and PE_MASK=0000 skips this operation-specific legality check.
// TROWEXPANDDIV uses BSTART DataType as both the source operation DataType and destination DataType. Each Tile source descriptor keeps its backing DataType; a differing backing is legal only for equal-width non-packed carriers, whose raw bits are interpreted under the selected operation type without retagging or numeric conversion.
// The full-shape source has the destination valid geometry. The broadcast geometry requires ValidRows equal to destination.ValidRows and ValidColumns >= 1. Without ExecutionMask, each source valid region retains its existing full-definedness requirement. With ExecutionMask, only full-shape source elements consumed by active destinations and the selected BroadcastTile[r,BroadcastSlot] for each row with an active destination coordinate need be defined and encoding-valid. Unselected broadcast columns retain their existing definedness treatment and are not encoding-validated. Inactive rows contribute no source read, encoding validation, or numeric-status flags.
// The complete BSTART, B.DIM, B.DATR, layout, PE-mask, integer DIV, numeric-status, padding, alias, snapshot, and atomic-publication rules remain unchanged.
// The byte-offset legality check follows successful bundle and B.SUBVIEW preparation and precedes source snapshots, destination allocation/publication, numeric status, and payload effects.
// ExecutionMask, Predicate-GPR/PredicateCell, PredInv, and Zero retain their existing meanings; inactive destination coordinates continue to use the existing MERGE/ZERO policy.
// Integer divide-by-zero preflight checks the selected broadcast slot only for rows consumed by active outputs.
// NDF-END: PTO-TROWEXPANDDIV-CONTRACT-001
readonly func TROWEXPANDDIVOperation() => TileOperation
begin
    return TileOperation_TROWEXPANDDIV;
end;
pure func TROWEXPANDDIVDataTypeLegal(
    data_type: TileDataType) => boolean
begin
    return TileVecArithmeticDataTypeSupported(data_type);
end;

readonly func TROWEXPANDDIVOperandsLegal(
    destination: TileIndex,
    source: TileIndex,
    broadcast: TileIndex) => boolean
begin
    return TileOperandsLegal_ExecuteTileExpand(
        TileExpand_DIV,
        TileAxis_Row,
        destination,
        source,
        broadcast);
end;

readonly func TROWEXPANDDIVHandler() => TileSemanticHandler
begin
    return TileHandler_ExecuteTileExpand;
end;

func ExecuteTROWEXPANDDIVToValue(target: TileOutputValueTarget,
    source: TileIndex, broadcast_source: TileIndex) => TileInfo
begin
    // DOC-BEGIN: decode
    // Shared dispatch has validated source bindings and prepared the target.
    let input = _Tiles[[source]];
    let broadcast = _Tiles[[broadcast_source]];
    let destination = target.value;
    let (type_valid, selected_type) = ResolveTileSelectedOperationType(destination.data_type);
    assert type_valid;
    let broadcast_slot = TileExpansionBroadcastSlot(
        TileAxis_Row, broadcast.layout, selected_type);
    let rows = destination.valid_rows;
    let columns = destination.valid_columns;
    // DOC-END: decode

    // DOC-BEGIN: operation
    var result = destination;
    var flags = Zeros{5};
    for row = 0 to rows - 1 looplimit 65536 do
        for column = 0 to columns - 1 looplimit 65536 do
            let r = row as integer {0..65535};
            let c = column as integer {0..65535};
            let element = TileLogicalLinearIndex(result, r, c);
            var value: Word;
            if BundleExecutionMaskActiveAt(result.layout, r, c) then
                let broadcast_element = TileLogicalLinearIndex(broadcast, r, broadcast_slot);
                let broadcast_value = TileReadLogicalElement(broadcast, broadcast_element);
                let input_element = TileLogicalLinearIndex(input, r, c);
                let input_value = TileReadLogicalElement(input, input_element);
                let (expanded, step_flags) = TileProfileBinaryWithFlags(
                        TileBinary_DIV,
                        selected_type, input_value, broadcast_value);
                value = expanded;
                flags = flags OR step_flags;
            else
                value = BundleExecutionMaskDestinationValue(result.layout, r, c, Zeros{PTO_XLEN});
            end;
            result = TileInfoWithLogicalElement(result, element, value);
        end;
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, CurrentBundlePadValue());
    RecordNumericStatusFlags(flags);
    return result;
    // DOC-END: operation
end;

func ExecuteTROWEXPANDDIV(destination: TileIndex,
    source: TileIndex, broadcast: TileIndex)
begin
    assert TROWEXPANDDIVOperandsLegal(destination, source, broadcast);
    let target = TileOutputValueTarget {
        destination = destination,
        value = _Tiles[[destination]]
    };
    _Tiles[[destination]] = ExecuteTROWEXPANDDIVToValue(target, source, broadcast);
end;
