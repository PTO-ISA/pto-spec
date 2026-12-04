// PTO-TEST: {"id":"PTO-AVS-ARCH-CORE-SYNC-ENCODED-BRANCH-BYPASS-001","source":"asl/arch/state/core-synchronization.asl","requirements":["PTO-ARCH-CORE-SYNCHRONIZATION-001","PTO-ARCH-PE-EXECUTION-CONTEXT-001","PTO-REQ-INSTRUCTION-DISPATCH-001"],"kind":"state-transition","summary":"an encoded per-PE conditional block transfer that skips a valid SYNC.CORE envelope cannot arrive at its barrier","pass_condition":"three peers remain parked at the encoded barrier while a fourth commits the encoded conditional block to a target around the complete SYS bundle, leaving the generation incomplete","related_sources":["asl/arch/dispatch/top-level.asl","asl/block/execution/BSTART.STD.asl","asl/scalar/bru/SETC.EQ.asl","asl/scalar/sys/SYNC.CORE.asl"]}

func WriteBranchBypassProgram(entry: Word)
begin
    // BSTART.STD COND,+24; SETC.EQ r1,r0; BSTOP;
    // BSTART.SYS FALL; SYNC.CORE; BSTOP; continuation.
    WritePhysicalMemoryByte(entry, Zeros{8} + 0x01);
    WritePhysicalMemoryByte(entry + 1, Zeros{8} + 0x30);
    WritePhysicalMemoryByte(entry + 2, Zeros{8} + 0x06);
    WritePhysicalMemoryByte(entry + 3, Zeros{8});
    WritePhysicalMemoryByte(entry + 4, Zeros{8} + 0x65);
    WritePhysicalMemoryByte(entry + 5, Zeros{8} + 0x80);
    WritePhysicalMemoryByte(entry + 6, Zeros{8});
    WritePhysicalMemoryByte(entry + 7, Zeros{8});
    WritePhysicalMemoryByte(entry + 8, Zeros{8} + 0x01);
    WritePhysicalMemoryByte(entry + 9, Zeros{8});
    WritePhysicalMemoryByte(entry + 10, Zeros{8});
    WritePhysicalMemoryByte(entry + 11, Zeros{8});
    WritePhysicalMemoryByte(entry + 12, Zeros{8} + 0x81);
    WritePhysicalMemoryByte(entry + 13, Zeros{8} + 0x10);
    WritePhysicalMemoryByte(entry + 14, Zeros{8});
    WritePhysicalMemoryByte(entry + 15, Zeros{8});
    WritePhysicalMemoryByte(entry + 16, Zeros{8} + 0x2b);
    WritePhysicalMemoryByte(entry + 17, Zeros{8} + 0xa0);
    WritePhysicalMemoryByte(entry + 18, Zeros{8} + 0x30);
    WritePhysicalMemoryByte(entry + 19, Zeros{8} + 0x03);
    WritePhysicalMemoryByte(entry + 20, Zeros{8} + 0x01);
    WritePhysicalMemoryByte(entry + 21, Zeros{8});
    WritePhysicalMemoryByte(entry + 22, Zeros{8});
    WritePhysicalMemoryByte(entry + 23, Zeros{8});
end;

func TestEncodedBranchBypassDoesNotArrive()
begin
    ResetProfileState();
    let entry = Zeros{PTO_XLEN} + 0x100;
    WriteBranchBypassProgram(entry);
    let launch = LaunchKernelInvocation(0, entry);
    assert launch == KernelLifecycle_Started;

    // Every PE executes the same conditional block. PE3 compares equal and
    // commits to entry+24, while PE0..2 fall through to the SYS envelope.
    for pe_number = 0 to PTO_MODEL_MEMORY_AGENTS - 1 do
        let pe = pe_number as MemoryAgentId;
        SelectExecutionContext(0, pe);
        WriteGPR(1, if pe_number == 3 then Zeros{PTO_XLEN} else Ones{PTO_XLEN});
        let start_status = ExecuteNextPTOInstruction();
        assert start_status == PTOInstruction_Executed;
        assert ReadTPC() == entry + 4;
        let condition_status = ExecuteNextPTOInstruction();
        assert condition_status == PTOInstruction_Executed;
        assert ReadTPC() == entry + 8;
        let stop_status = ExecuteNextPTOInstruction();
        assert stop_status == PTOInstruction_Executed;
        assert ReadTPC() == if pe_number == 3 then entry + 24 else entry + 12;
    end;

    for pe_number = 0 to PTO_MODEL_MEMORY_AGENTS - 2 do
        let pe = pe_number as MemoryAgentId;
        SelectExecutionContext(0, pe);
        let start_status = ExecuteNextPTOInstruction();
        assert start_status == PTOInstruction_Executed;
        assert ReadTPC() == entry + 16;
        let sync_status = ExecuteNextPTOInstruction();
        assert sync_status == PTOInstruction_Blocked;
        assert ReadTPC() == entry + 16;
    end;

    let slot = FindCoreSyncGenerationRecord(0, _CurrentKernelInvocation, 0);
    assert slot < PTO_MODEL_SYNC_GENERATIONS;
    for pe_number = 0 to PTO_MODEL_MEMORY_AGENTS - 2 do
        let bit_index = PTOPEMaskBitOfPEIdentity(pe_number);
        assert _CoreSyncRecords[[0]][[slot]].arrived[bit_index] == '1';
    end;
    let skipped_bit = PTOPEMaskBitOfPEIdentity(3);
    assert _CoreSyncRecords[[0]][[slot]].arrived[skipped_bit] == '0';
    assert !_CoreSyncRecords[[0]][[slot]].released;
    SelectExecutionContext(0, 3);
    assert ReadTPC() == entry + 24;
    assert _PEBarrierNextGeneration[[0]][[3]] == 0;

    let aborted = AbortKernelInvocation(0);
    assert aborted == KernelLifecycle_Started;
end;

func main() => integer
begin
    TestEncodedBranchBypassDoesNotArrive();
    return 0;
end;
