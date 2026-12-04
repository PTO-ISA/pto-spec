// PTO-TEST: {"id":"PTO-AVS-TILE-ARG-REDUCTION-NAN-001","source":"asl/tile/model/execution/reduction.asl","requirements":["PTO-TILE-ARG-REDUCTION-NAN-001","PTO-TROWARGMAX-CONTRACT-001","PTO-TROWARGMIN-CONTRACT-001","PTO-TCOLARGMAX-CONTRACT-001","PTO-TCOLARGMIN-CONTRACT-001"],"kind":"execution","summary":"All-NaN arg-reduction axes select index zero and retain typed status","pass_condition":"row and column ARGMIN and ARGMAX produce zero for all-NaN axes and still set invalid for a signaling NaN participating in the scan","related_sources":["asl/arch/features/minmax.asl"]}
func CheckAllNaNAxis(first_signaling: boolean, operation: TileReductionOperation,
                     axis: TileAxis)
begin
    ResetProfileState();
    let rows = if axis == TileAxis_Row then 1 else 2;
    let columns = if axis == TileAxis_Row then 2 else 1;
    ConfigureTile(0, 128, rows, columns, rows, columns,
        TileDataType_FP32, TileLayout_RowMajor);
    ConfigureTile(1, 128, 32, 1, 1, 1,
        TileDataType_U32, TileLayout_RowMajor);
    let first = if first_signaling then 0x7f800001 else 0x7fc00001;
    WriteTileElement(0, 0, 0, Zeros{PTO_XLEN} + first);
    WriteTileElement(0, rows - 1, columns - 1,
        Zeros{PTO_XLEN} + 0x7fc00000);

    ExecuteTileReduction(operation, axis, 1, 0);
    assert ReadTileElement(1, 0, 0) == Zeros{PTO_XLEN};
    assert NumericStatusFlags() ==
        (if first_signaling then '00001' else '00000');
end;

func main() => integer
begin
    CheckAllNaNAxis(FALSE, TileReduction_ARGMAX, TileAxis_Row);
    CheckAllNaNAxis(TRUE, TileReduction_ARGMIN, TileAxis_Row);
    CheckAllNaNAxis(TRUE, TileReduction_ARGMAX, TileAxis_Column);
    CheckAllNaNAxis(FALSE, TileReduction_ARGMIN, TileAxis_Column);
    return 0;
end;
