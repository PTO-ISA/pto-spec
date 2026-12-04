// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-INDEXED-REARRANGEMENT","surface":"tile","classification":["model","execution","indexed-rearrangement"],"depends_on":["PTO-TILE-MODEL-LEGALITY-DESTINATION-VALUE","PTO-TILE-MODEL-LEGALITY-INDEXED-REARRANGEMENT","PTO-TILE-MODEL-EXECUTION-MASK-STATE","PTO-TILE-MODEL-STATE-TYPES","PTO-TILE-TGATHER"]}

func TGATHERToValue(
    destination: TileOutputValueTarget,
    source: TileIndex,
    indices: TileIndex) => TileInfo
begin
    return ExecuteTGATHERToValue(destination, source, indices);
end;
