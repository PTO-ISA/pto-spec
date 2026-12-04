---
id: PTO-SCALAR-SYNC-CORE
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// Fixed L32 encoding with no register or immediate operand.
// This envelope check runs before ordinary scalar body entry.
if !PreflightCoreSyncEnvelope() then
    return;
end;
```

## Operation

```asl
if !ProgressEarlierCoreGM() then
    return;
end;
if ConsumeCoreSyncRelease() then
    return;
end;
if !CoreSyncArrivalReady() then
    ParkScalar();
    return;
end;

let (present, phase) = CoreSyncPhase(TPC);
if !present then
    ParkScalar();
    return;
end;
RecordCoreSyncArrival(phase);

// Every Core PE participates, regardless of PE_MASK.
if CoreSyncAllArrived(phase) && CoreSyncGMComplete(phase) then
    ReleaseCoreSyncPhase(phase);
end;
if !ConsumeCoreSyncRelease() then
    ParkScalar();
end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/SYNC.CORE.asl) — accepted fields, placement, effects and catalog form `sync_core_32_0330a02b7c32`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [SYNC.CORE.asl](../../../asl/scalar/sys/SYNC.CORE.asl) — `PreflightSyncCoreEnvelope` and `ExecuteSyncCore`.
- [core-synchronization.asl](../../../asl/arch/state/core-synchronization.asl) — `PTO-ARCH-CORE-SYNCHRONIZATION-001`, `SyncCore`, `TryCompleteCoreSynchronization`, `ReleaseCoreSyncGeneration` and `ConsumeCoreSyncRelease`.
- [gm-obligations.asl](../../../asl/arch/memory-model/gm-obligations.asl) — arrival eligibility and earlier-obligation completion.
- [scalar-decode-sync-core-canonical-001](../../../tests/asl/scalar/sys/SYNC.CORE/scalar-decode-sync-core-canonical-001.asl)
- [scalar-exec-sync-core-direct-001](../../../tests/asl/scalar/sys/SYNC.CORE/scalar-exec-sync-core-direct-001.asl)
- [scalar-state-sync-core-rendezvous-001](../../../tests/asl/scalar/sys/SYNC.CORE/scalar-state-sync-core-rendezvous-001.asl)
- [arch-state-sync-core-site-mismatch-001](../../../tests/asl/arch/state/core-synchronization/arch-state-sync-core-site-mismatch-001.asl)

Preflight precedes normal scalar placement. A parked or faulted attempt does not advance normally. After consuming the token, retire the L32 scalar operation and then encounter the separate BSTOP.

The exact 32-bit encoding 0x0330a02b binds no fields. The pre-body check validates the kernel invocation, current fallthrough SYS state and exact sequence of fetched BSTART.SYS FALL, SYNC.CORE and BSTOP, plus the continuation fetch. It preserves the separate placement and fetch faults. Phases are keyed by Core, invocation, current PE’s next generation and matching static TPC. Each of PE0–PE3 arrives once with its own program order; PE_MASK never changes membership. Earlier fault-capable work must permit irrevocable arrival and all earlier GM work must reach its completion/visibility point before release. The phase release records cross-agent ordering, invalidates all four reservations, and retains each PE’s token until one consumption. Other admitted service progress may release a complete phase while a participant waits. Record capacity and site mismatch park the PE.
