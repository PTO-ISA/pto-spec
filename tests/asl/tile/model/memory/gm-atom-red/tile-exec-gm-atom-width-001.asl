// PTO-TEST: {"id":"PTO-AVS-TILE-GM-ATOM-WIDTH-001","source":"asl/tile/model/memory/gm-atom-red.asl","requirements":["PTO-ATOM-RED-INC-DEC-SEMANTICS-001","PTO-ATOM-RED-MIN-MAX-SEMANTICS-001"],"kind":"execution","summary":"Indexed ATOM operations interpret old and input values at the architectural element width.","pass_condition":"Signed MIN/MAX use a zero-extended negative S32 input correctly, unsigned comparisons ignore high carrier bits, and U32 INC/DEC compare only the low 32-bit limit while returning each old GM element; S64 comparisons retain bits above 32.","related_sources":["asl/tile/model/memory/gm-atom-red-execution.asl"]}
func CheckIndexedAtomElementWidth(operation: GMAtomicOperation,
    data_type: TileDataType, old: Word, input: Word, expected: Word)
begin
    ResetProfileState();
    let base = Zeros{PTO_XLEN} + 0x80;
    ConfigureTile(0, 128, 1, 1, 1, 1, data_type, TileLayout_RowMajor);
    ConfigureTile(1, 128, 1, 1, 1, 1, TileDataType_U32, TileLayout_RowMajor);
    ConfigureTile(2, 128, 1, 1, 1, 1, data_type, TileLayout_RowMajor);
    WriteTileElement(1, 0, 0, Zeros{PTO_XLEN});
    WriteTileElement(2, 0, 0, input);
    let width_bytes = TileMemoryElementBytes(data_type);
    Store(base, width_bytes, old);
    assert TileOperandsLegal_GM_ATOM_VALUE(operation, 0, base,
        1, 2, TilePad_Zero);
    StartMemoryEventCapture(0);
    GM_ATOM_VALUE(operation, 0, base, 1, 2, TilePad_Zero);
    assert _LastFault == Fault_None && _MemoryEventCount == 1;
    assert _MemoryEvents[[0]].kind == MemoryEvent_Atomic;
    StopMemoryEventCapture();
    let result = LoadUnsigned(base, width_bytes);
    assert result == expected;
    // The returned S32 element retains its existing sign-extended representation.
    let returned_old = if data_type == TileDataType_S32 then
        SignExtend{PTO_XLEN}(old[31:0]) else old;
    assert ReadTileElement(0, 0, 0) == returned_old;
end;

func main() => integer
begin
    let zero = Zeros{PTO_XLEN};
    let negative_s32 = zero + 0xffffffff;
    CheckIndexedAtomElementWidth(GMAtomic_MIN, TileDataType_S32,
        zero, negative_s32, negative_s32);
    CheckIndexedAtomElementWidth(GMAtomic_MAX, TileDataType_S32,
        zero, negative_s32, zero);
    let wide_limit = zero + 0x0000000100000003;
    CheckIndexedAtomElementWidth(GMAtomic_MIN, TileDataType_U32,
        zero + 4, wide_limit, zero + 3);
    CheckIndexedAtomElementWidth(GMAtomic_MAX, TileDataType_U32,
        zero + 4, wide_limit, zero + 4);
    CheckIndexedAtomElementWidth(GMAtomic_INC, TileDataType_U32,
        zero + 4, wide_limit, zero);
    CheckIndexedAtomElementWidth(GMAtomic_DEC, TileDataType_U32,
        zero + 4, wide_limit, zero + 3);
    CheckIndexedAtomElementWidth(GMAtomic_MAX, TileDataType_S32,
        negative_s32, zero, zero);
    let positive_s64 = zero + 0x0000000080000000;
    let negative_s64 = zero + 0xffffffff00000001;
    CheckIndexedAtomElementWidth(GMAtomic_MIN, TileDataType_S64,
        positive_s64, negative_s64, negative_s64);
    return 0;
end;
