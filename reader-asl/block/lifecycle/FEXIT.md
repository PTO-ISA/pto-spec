---
id: PTO-BLOCK-FEXIT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// Common form decode admits endpoints 2..23.
let first = UInt(DstBegin);
let last = UInt(DstEnd);
let size = LSL(ZeroExtend{PTO_XLEN}(uimm), 3);
let kind = Exit;
```

## Operation

```asl
let request = MemRequest(Relaxed, Private, LegacyExcludedRequest);
if !Frame.active then
    let count = if last >= first then last - first + 1
                else 23 - first + last;
    if UInt(size) < 8 * count then IllegalInstruction(); return; end;
    let current_sp = GPR[1];
    let caller_sp = current_sp + size;
    let initial_target = Zeros{PTO_XLEN};
    Frame = FrameState {
        active = TRUE, pc = TPC, kind = kind, start = first, end_reg = last,
        count = count, size = size, caller_sp = caller_sp, stack_adjusted = FALSE,
        progress = 0, target = initial_target
    };
end;
if Frame.pc != TPC || Frame.kind != kind then IllegalInstruction(); return; end;

if !Frame.stack_adjusted then
    GPR[1] = Frame.caller_sp;
    Frame.stack_adjusted = TRUE;
end;
for j = Frame.progress to Frame.count-1 do
    let address = Frame.caller_sp - (8 * (j + 1));
    let (ok, access) = ProbeMem(address, 8, 8, FALSE, request);
    if !ok then return; end;
    let value = MemRead(access);
    let register = 2 + ((Frame.start - 2 + j) MOD 22);
    GPR[register] = value;
    if register == 10 then ReturnAddress = value; end;
    Frame.progress = j + 1;
end;
FrameCompleted(Frame.start, Frame.end_reg, Frame.size, FALSE);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/lifecycle/FEXIT.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [lifetime.asl](../../../asl/block/model/lifecycle/lifetime.asl) — FrameRegisterRangeCount, FrameRegisterAt, FrameSlotAddress, StartFrameTemplate, AdjustFrameStackPointer, ExecuteFrameStoreStep, ExecuteFrameLoadStep and CompleteFrameTemplate
- [memory.asl](../../../asl/scalar/model/agu/memory.asl) — ProbeDataAccess, LoadTranslatedUnsigned and StoreTranslatedForMemoryRequest

The inclusive endpoint range wraps from GPR 23 to GPR 2. The natural 8-byte-aligned little-endian frame access is classified legacy-excluded/Relaxed. A trap preserves the frame context and earlier completed effects. Progress records one slot only after its complete effect. The pinned profile maps sp to GPR[1]. FrameCompleted publishes the last-frame tuple and adjusts depth subject to the model bounds. Shared command dispatch advances TPC by four bytes after successful completion.
