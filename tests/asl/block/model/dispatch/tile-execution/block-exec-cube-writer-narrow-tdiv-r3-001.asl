// PTO-TEST: {"id":"PTO-AVS-BLOCK-CUBE-WRITER-NARROW-TDIV-R3-001","source":"asl/block/model/dispatch/tile-execution.asl","requirements":["PTO-TDIV-CONTRACT-001","PTO-TILE-NARROW-ARITHMETIC-001","PTO-B-ASSEMBLE-CUBE-PARENT-GEOMETRY-001","PTO-INST-BLOCK-B-IOT","PTO-INST-BLOCK-B-ASSEMBLE"],"kind":"execution","summary":"Encoded E4M3 TDIV publishes narrow arithmetic through the prepared CUBE writer value.","pass_condition":"Encoded BSTART, Local B.IOT, and INIT_LAST B.ASSEMBLE route E4M3 one divided by negative zero to 0x7f in a 128-byte writer merged into a 256-byte CUBE_M32 parent, add DZ to existing sticky overflow status, and preserve both source carriers.","related_sources":["asl/tile/elementwise-tile-tile/transcendental/TDIV.asl","asl/block/model/operands/local-generation-cube-writer-effects.asl"]}

pure func NarrowWriterOperationStart() => bits(64)
begin
    var instruction: bits(64) = Zeros{64} + 0x00019181;
    instruction[26:25] = '00';
    instruction[24:20] = Zeros{5} + 3; // TEPL Mode 0, Function 3: TDIV.
    instruction[31:27] = TileDataTypeToEncoding(TileDataType_E4M3);
    return instruction;
end;

pure func NarrowWriterM32Attribute() => bits(64)
begin
    var instruction: bits(64) = Zeros{64} + 0x00001023;
    instruction[24:20] = DTYPE_NONE;
    instruction[11:7] = Zeros{5} + 29;
    return instruction;
end;

pure func NarrowWriterInputs() => bits(64)
begin
    var instruction = Zeros{64} + 0x00004013;
    instruction[25:20] = Zeros{6} + 1;
    instruction[31:26] = Zeros{6} + 2;
    instruction[19] = '1';
    instruction[18:15] = Zeros{4} + 2;
    instruction[11:9] = '111';
    instruction[8:7] = '01';
    return instruction;
end;

pure func NarrowWriterAssemble() => bits(64)
begin
    var instruction = Zeros{64} + 0x00001053;
    instruction[31] = '1';
    instruction[11] = '1';
    instruction[10:7] = Zeros{4} + 1;
    instruction[30:20] = Zeros{11};
    return instruction;
end;

func main() => integer
begin
    ResetProfileState();
    let numerator = ConfigureCubeTile(1, 128, 1, 1,
        TileDataType_E4M3, TileLayout_CUBE_M32);
    let denominator = ConfigureCubeTile(2, 128, 1, 1,
        TileDataType_E4M3, TileLayout_CUBE_M32);
    assert numerator && denominator;
    WriteTileElement(1, 0, 0, Zeros{PTO_XLEN} + 0x38); // E4M3 +1
    WriteTileElement(2, 0, 0, Zeros{PTO_XLEN} + 0x80); // E4M3 -0
    MarkTileValidRegionDefined(1);
    MarkTileValidRegionDefined(2);
    InstallRelativeTileFixture(1, 1);
    InstallRelativeTileFixture(2, 2);
    RecordNumericStatusFlags('00100');

    let started = ExecuteCommandInstruction(NarrowWriterOperationStart(), 32);
    let attributes = ExecuteCommandInstruction(NarrowWriterM32Attribute(), 32);
    assert started == CommandExecution_Executed &&
           attributes == CommandExecution_Executed;
    SetBundleDimension(0, Zeros{PTO_XLEN} + 1);
    SetBundleDimension(1, Zeros{PTO_XLEN} + 1);
    SetBundleDimension(2, Zeros{PTO_XLEN} + 4);
    let bound = ExecuteCommandInstruction(NarrowWriterInputs(), 32);
    let assembled = ExecuteCommandInstruction(NarrowWriterAssemble(), 32);
    assert bound == CommandExecution_Executed &&
           assembled == CommandExecution_Executed;
    assert _BundleTileBindings[[0]].destination_assemble.valid &&
           _BundleTileBindings[[0]].destination_assemble.init &&
           _BundleTileBindings[[0]].destination_assemble.last &&
           _BundleTileBindings[[0]].destination_assemble.size_code == 1;
    let operation = DecodeTileOperation(
        TileDecode_TEPL, Zeros{12} + 3)
        as integer {0..PTO_TILE_OPERATION_COUNT-1};
    assert BundleOperationBindingsComplete(operation) &&
           SelectedBundleClosedBinarySchemaLegal(operation);

    let completed = ExecuteBundleTileOperation();
    assert completed && _LastFault == Fault_None;
    let destination = _BundleTileBindings[[0]].destination;
    assert _Tiles[[destination]].capacity_bytes == 256 &&
           _Tiles[[destination]].rows == 32 &&
           _Tiles[[destination]].columns == 8 &&
           _Tiles[[destination]].valid_rows == 1 &&
           _Tiles[[destination]].valid_columns == 1;
    assert ReadTileElement(destination, 0, 0) ==
        Zeros{PTO_XLEN} + 0x7f;
    assert NumericStatusFlags() == '00110';
    assert ReadTileElement(1, 0, 0) == Zeros{PTO_XLEN} + 0x38 &&
           ReadTileElement(2, 0, 0) == Zeros{PTO_XLEN} + 0x80;
    return 0;
end;
