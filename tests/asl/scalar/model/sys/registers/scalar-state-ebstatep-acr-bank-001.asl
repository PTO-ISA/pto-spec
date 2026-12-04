// PTO-TEST: {"id":"PTO-AVS-EBSTATEP-ACR-BANK-001","source":"asl/scalar/model/sys/registers.asl","requirements":["PTO-SCALAR-EBSTATEP-STORAGE-001"],"kind":"state-transition","summary":"EBSTATEP is manager-only per-ACR aligned pointer storage with no implicit memory action.","pass_condition":"ACR0 reads and writes 0xF04 and 0x1F04 independently, clears low six bits, emits no memory event, and a non-manager ACR access rejects.","related_sources":["asl/arch/system-registers/addressing.asl","asl/arch/data-types/system-registers.asl"]}
func main() => integer
begin
    ResetProfileState();
    SetCurrentACR(0);
    let reset_acr0 = ReadSystemRegisterAddress(Zeros{24} + 0x0f04);
    let reset_acr1 = ReadSystemRegisterAddress(Zeros{24} + 0x1f04);
    assert reset_acr0 == Zeros{PTO_XLEN};
    assert reset_acr1 == Zeros{PTO_XLEN};
    let memory_events_before = _MemoryEventCount;
    WriteSystemRegisterAddress(Zeros{24} + 0x0f04,
        Zeros{PTO_XLEN} + 0x403f);
    assert _LastFault == Fault_None;
    WriteSystemRegisterAddress(Zeros{24} + 0x1f04,
        Zeros{PTO_XLEN} + 0x8000);
    assert _LastFault == Fault_None;
    let acr0_value = ReadSystemRegisterAddress(Zeros{24} + 0x0f04);
    let acr1_value = ReadSystemRegisterAddress(Zeros{24} + 0x1f04);
    assert acr0_value == Zeros{PTO_XLEN} + 0x4000;
    assert acr1_value == Zeros{PTO_XLEN} + 0x8000;
    let swapped = SwapSystemRegisterAddress(Zeros{24} + 0x1f04,
        Zeros{PTO_XLEN} + 0xc03f);
    let swapped_value = ReadSystemRegisterAddress(Zeros{24} + 0x1f04);
    assert swapped == Zeros{PTO_XLEN} + 0x8000;
    assert swapped_value == Zeros{PTO_XLEN} + 0xc000;
    assert _MemoryEventCount == memory_events_before;

    SetCurrentACR(1);
    let rejected = ReadSystemRegisterAddress(Zeros{24} + 0x1f04);
    assert _LastFault == Fault_IllegalInstruction;
    assert rejected == Zeros{PTO_XLEN};
    ClearFault();
    WriteSystemRegisterAddress(Zeros{24} + 0x1f04,
        Zeros{PTO_XLEN} + 0xdeadbeef);
    assert _LastFault == Fault_IllegalInstruction;
    SetCurrentACR(0);
    ClearFault();
    let preserved = ReadSystemRegisterAddress(Zeros{24} + 0x1f04);
    assert preserved == Zeros{PTO_XLEN} + 0xc000;
    return 0;
end;
