// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-REARRANGEMENT-VALUES","surface":"tile","classification":["model","execution","rearrangement-values"],"depends_on":["PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-EXECUTION-REARRANGEMENT","PTO-TILE-MODEL-LEGALITY-LAYOUT-REARRANGEMENT","PTO-TILE-MODEL-STATE-TYPES","PTO-TILE-TPACK","PTO-TILE-TUNPACK","PTO-TILE-TPERMUTE","PTO-TILE-TSHUF"]}

func TPERMUTEToValue(destination: TileOutputValueTarget,
                     source0: TileIndex, source1: TileIndex,
                     indices: TileIndex) => TileInfo
begin
    return ExecuteTPERMUTEToValue(destination, source0, source1, indices);
end;

func TSHUFToValue(destination: TileOutputValueTarget,
                  source: TileIndex, controls: TileIndex,
                  control: Word) => TileInfo
begin
    return ExecuteTSHUFToValue(destination, source, controls, control);
end;

func TPACKToValue(destination: TileOutputValueTarget,
                  source0: TileIndex, source1: TileIndex,
                  control: Word) => TileInfo
begin
    return ExecuteTPACKToValue(destination, source0, source1, control);
end;

func TUNPACKToValue(destination: TileOutputValueTarget,
                    source: TileIndex, control: Word) => TileInfo
begin
    return ExecuteTUNPACKToValue(destination, source, control);
end;
