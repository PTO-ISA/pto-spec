// PTO-TEST: {"id":"PTO-AVS-BLOCK-TLOAD-SHARED-COLUMNS-001","source":"asl/block/execution/BSTART.TLOAD.asl","requirements":["PTO-BSTART-TLOAD-MEMORY-001","PTO-TLOAD-MEMORY-001"],"kind":"execution","summary":"Ordinary Shared TLOAD derives Col and dense byte stride from ValidCol when LB2 is omitted.","pass_condition":"A singleton Shared destination publishes all four U32 elements in two rows with physical Col=2 and an eight-byte dense row stride.","related_sources":["asl/block/model/dispatch/shared-tlsu.asl","asl/tile/model/memory/shared-movement.asl"]}
func main() => integer
begin
    ResetProfileState();
    let shared = (Zeros{6} + 7) as SharedTileID;
    let started = ExecuteCommandInstruction(Zeros{64} + 0xc8011181, 32);
    SetBundleDimension(0, Zeros{PTO_XLEN} + 2);
    SetBundleDimension(1, Zeros{PTO_XLEN} + 2);
    var ios = Zeros{64} + 0x00001013;
    ios[25:20] = shared;
    ios[18:15] = '0001';
    ios[11:9] = '001';
    let destination = ExecuteCommandInstruction(ios, 32);
    assert started == CommandExecution_Executed &&
           destination == CommandExecution_Executed;
    _Memory[[0]] = Zeros{8} + 1;
    _Memory[[4]] = Zeros{8} + 2;
    _Memory[[8]] = Zeros{8} + 3;
    _Memory[[12]] = Zeros{8} + 4;
    let completed = ExecuteBundleTileOperation();
    assert completed && _LastFault == Fault_None && SharedTilePublished(shared);
    let tile = SharedTileRecord(shared).tile;
    assert tile.columns == 2 && tile.valid_rows == 2 && tile.valid_columns == 2;
    for element = 0 to 3 do
        assert ReadSharedTileWord(shared, element as PackedTileElementIndex) ==
            Zeros{PTO_XLEN} + element + 1;
    end;
    return 0;
end;
