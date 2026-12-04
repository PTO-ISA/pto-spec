// PTO-UNIT: {"id":"PTO-TILE-MODEL-MEMORY-GATHER-SCATTER-VALUES","surface":"tile","classification":["model","memory","gather-scatter-values"],"depends_on":["PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-MEMORY-LOAD-STORE","PTO-TILE-MODEL-LEGALITY-INDEXED-LAYOUT","PTO-TILE-MODEL-LEGALITY-MEMORY-SCHEMA","PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT-TYPES","PTO-TILE-MODEL-STATE-TYPES"]}
readonly func IndexedGatherInactiveDestinationValueForOutput(
    destination: TileOutputValueTarget,
    row: integer {0..65535}, column: integer {0..65535}) => Word
begin
    if _BundleExecutionMask.zero_inactive then
        return Zeros{PTO_XLEN};
    end;
    assert _BundleExecutionMask.merge_base_valid;
    if _BundleExecutionMask.merge_base == destination.destination then
        let element = TileLogicalLinearIndex(destination.value, row, column);
        return TileReadLogicalElement(destination.value, element);
    end;
    let base = _Tiles[[_BundleExecutionMask.merge_base]];
    let element = TileLogicalLinearIndex(base, row, column);
    return TileReadLogicalElement(base, element);
end;
