---
id: PTO-BLOCK-MSET
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// All three selectors are absolute GPRs (0..23).
let d = UInt(RegSrc0);
let v = UInt(RegSrc1);
let n = UInt(RegSrc2);
```

## Operation

```asl
let destination = GPR[d];
let value = GPR[v];
let length = GPR[n];
let bytes = UInt(length);
if UInt(destination + length) < UInt(destination) then
    IllegalInstruction();
    return;
end;

// The executable memory profile bounds the checked whole-range access.
if bytes > 262144 || bytes > PTO_MODEL_MEMORY_BYTES then
    RaiseTrap(Fault_DataPage, destination);
    return;
end;
if bytes != 0 then
    let request = MemRequest(Relaxed, Private, LegacyExcludedRequest);
    let (ok, access) = ProbeMem(destination, bytes, 1, TRUE, request);
    if !ok then return; end;
    MemFill(access, value[7:0]);
end;
LastMemoryCommand.address = destination;
LastMemoryCommand.size = length;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/lifecycle/MSET.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [effects.asl](../../../asl/block/model/commit/effects.asl) — MemoryRangeWraps, MemoryCopyRangesOverlap, ExecuteMemoryCopyStep, ExecuteMemoryCopyTemplate and ExecuteMemorySet
- [memory.asl](../../../asl/scalar/model/agu/memory.asl) — ProbeDataAccess, RaiseDataAccessFault, StoreTranslatedFillModelBoundedForMemoryRequest and reservation invalidation

CommandFormOperandsLegal restricts all fields to absolute GPRs before the handler’s ReadReg5 calls. The nonzero range is probed in one operation before any fill byte changes. MemFill writes that repeated low byte at each translated address, then invalidates overlapping reservations, with no explicit load or store event. The model bound guards the finite memory profile. A successful zero-length fill reports address and size with no access. Common command retirement advances TPC by four bytes.
