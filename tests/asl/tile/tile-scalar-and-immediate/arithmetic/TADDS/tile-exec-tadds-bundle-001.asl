// PTO-TEST: {"id":"PTO-AVS-TILE-TADDS-BUNDLE-001","source":"asl/tile/tile-scalar-and-immediate/arithmetic/TADDS.asl","requirements":["PTO-INST-TILE-TADDS"],"kind":"execution","summary":"TADDS resolves RegSrc0 and publishes one renamed Local destination","pass_condition":"the selected private GPR scalar is added to both U32 operation views of the TF32 carrier despite one noncanonical backing value, and omitted LB2 selects two columns","related_sources":["asl/block/model/dispatch/tile-scalar-schema.asl","asl/block/model/dispatch/destination-shape.asl"]}
func main() => integer
begin
    ResetProfileState();
    ConfigureTile(
        1,
        128,
        16,
        2,
        1,
        2,
        TileDataType_TF32,
        TileLayout_RowMajor);
    WriteTileElement(1, 0, 0, Zeros{PTO_XLEN} + 0x3f800001);
    WriteTileElement(1, 0, 1, Zeros{PTO_XLEN} + 9);
    WriteGPR(2, Zeros{PTO_XLEN} + 5);

    let started = ExecuteCommandInstruction(
        Zeros{PTO_XLEN} + 0xca019181,
        32);
    assert started == CommandExecution_Executed;
    SetBundleDimension(0, Zeros{PTO_XLEN} + 2);
    SetBundleDimension(1, Zeros{PTO_XLEN} + 1);
    AddBundleTileBinding(
        TRUE,
        0,
        1,
        '1111',
        TRUE,
        FALSE,
        1,
        0,
        TRUE);
    SetBundleScalarBinding(0, 0, 2, 0, 0, 3);

    let operation = DecodeTileOperation(
        TileDecode_TEPL,
        Zeros{12} + 0x020)
        as integer {0..PTO_TILE_OPERATION_COUNT-1};
    assert BundleOperationBindingsComplete(operation);
    assert BundleOperationGPRBindingValuesLegal(operation);
    let attributes_legal =
        SelectedBundleTileDataAttributesLegal(operation);
    assert attributes_legal;
    assert SelectedBundleClosedTileScalarBinarySchemaLegal(operation);
    assert SelectedBundleTileMasksLegal();

    let completed = ExecuteBundleTileOperation();
    assert completed;
    let destination = _BundleTileBindings[[0]].destination;
    assert _Tiles[[destination]].data_type == TileDataType_U32;
    assert _Tiles[[destination]].columns == 2;
    assert ReadTileElement(destination, 0, 0) == Zeros{PTO_XLEN} + 0x3f800006;
    assert ReadTileElement(destination, 0, 1) == Zeros{PTO_XLEN} + 14;
    assert ReadTileElement(1, 0, 0) == Zeros{PTO_XLEN} + 0x3f800001;
    return 0;
end;
