---
id: PTO-BLOCK-MCOPY
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// All three selectors are absolute GPRs (0..23).
let d = UInt(RegSrc0);
let s = UInt(RegSrc1);
let n = UInt(RegSrc2);
```

## Operation

```asl
if !Copy.active then
    let dst = GPR[d];
    let src = GPR[s];
    let length = GPR[n];
    let dst_end = dst + length;
    let src_end = src + length;
    if length != Zeros{PTO_XLEN} &&
       (UInt(dst_end) < UInt(dst) || UInt(src_end) < UInt(src) ||
        (UInt(dst) < UInt(src_end) && UInt(src) < UInt(dst_end))) then
        IllegalInstruction();
        return;
    end;
    Copy = MemoryCopyState { active = TRUE, pc = TPC, dst = dst,
                            src = src, length = length, progress = Zeros{PTO_XLEN} };
end;
if Copy.pc != TPC then IllegalInstruction(); return; end;

let request = MemRequest(Relaxed, Private, LegacyExcludedRequest);
while Copy.progress != Copy.length do
    let remaining = UInt(Copy.length - Copy.progress);
    let bytes = if remaining >= 8 then 8 elsif remaining >= 4 then 4
                elsif remaining >= 2 then 2 else 1;
    let source = Copy.src + Copy.progress;
    let destination = Copy.dst + Copy.progress;
    let (read_ok, read) = ProbeMem(source, bytes, 1, FALSE, request);
    if !read_ok then return; end;
    let (write_ok, write) = ProbeMem(destination, bytes, 1, TRUE, request);
    if !write_ok then return; end;
    let value = MemRead(read);
    MemWrite(write, value);
    Copy.progress = Copy.progress + bytes;
end;

LastMemoryCommand.address = Copy.dst;
LastMemoryCommand.size = Copy.length;
Copy.active = FALSE;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/lifecycle/MCOPY.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [effects.asl](../../../asl/block/model/commit/effects.asl) — MemoryRangeWraps, MemoryCopyRangesOverlap, ExecuteMemoryCopyStep, ExecuteMemoryCopyTemplate and ExecuteMemorySet
- [memory.asl](../../../asl/scalar/model/agu/memory.asl) — ProbeDataAccess, RaiseDataAccessFault, StoreTranslatedFillModelBoundedForMemoryRequest and reservation invalidation

The source and destination intervals are unsigned half-open ranges. Both pure access probes run in the executable step before source-first fault selection; the sequential checked probes shown select the same fault and expose no effects before both succeed. MemRead and MemWrite preserve little-endian byte width, legacy-excluded events, and reservation invalidation. The unchecked loop bound is an executable memory-model bound. Earlier effects and the saved operand snapshot survive a trap. A zero count changes only the successful last-command state and retirement. Shared dispatch advances TPC by four bytes after completion.
