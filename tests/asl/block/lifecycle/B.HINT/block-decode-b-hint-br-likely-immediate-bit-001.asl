// PTO-TEST: {"id":"PTO-AVS-BLOCK-B-HINT-BR-LIKELY-IMMEDIATE-BIT-001","source":"asl/block/lifecycle/B.HINT.asl","requirements":["PTO-B-HINT-LIFECYCLE-001"],"kind":"decode-positive","summary":"BR.LIKELY instruction bit 19 is an immediate operand bit.","pass_condition":"The canonical form decodes with immediate bit 19 clear and set.","related_sources":["asl/block/model/dispatch/commands.asl"]}
func main() => integer
begin
    assert DecodeCommandForm(Zeros{64} + 0x00002033, 32) == 105;
    assert DecodeCommandForm(Zeros{64} + 0x00082033, 32) == 105;
    return 0;
end;
