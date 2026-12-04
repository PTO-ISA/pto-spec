---
id: PTO-SCALAR-ACRE
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

```asl
let request = RRA_Type;
// Shared decode admits 0000 and 0001, which select the same recovery operation.
```

## Operation

```asl
let ring = CurrentACR();
let saved = RecoveryContext[ring];
if !ValidRecoveryContext(ring) then
    RaiseTrap(Fault_ExecutionStateCheck, TPC);
    if saved.valid && CurrentACR() == ring then
        RecoveryContext[ring] = saved;
    end;
    return;
end;

if !CommitBlock(Block.sequential_pc) then
    if CurrentACR() == ring then
        RecoveryContext[ring] = saved;
    end;
    return;
end;

RestoreRecoveryContext(ring);
ArchitectureRequestEpoch = ArchitectureRequestEpoch + 1;
ControlRequestOperand[3:0] = request;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/ACRE.asl) — accepted fields, placement, effects and catalog form `acre_32_54b80944d32d`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ArchitectureEnterRequest`.
- [trap-context.asl](../../../asl/arch/state/trap-context.asl) — `TrapContextRecoverable`, `SaveTrapContext`, `RecoverTrapContext`.
- [fault-precision.asl](../../../asl/arch/memory-model/fault-precision.asl) — `SetFaultWithCause`.
- [validation.asl](../../../asl/block/model/commit/validation.asl) — `CompleteBundleAt`.
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarHandlerWritesTPC`.
- [scalar-decode-acre-canonical-001](../../../tests/asl/scalar/sys/ACRE/scalar-decode-acre-canonical-001.asl)
- [scalar-exec-acre-direct-001](../../../tests/asl/scalar/sys/ACRE/scalar-exec-acre-direct-001.asl)
- [scalar-fault-acre-commit-001](../../../tests/asl/scalar/sys/ACRE/scalar-fault-acre-commit-001.asl)
- [scalar-fault-acre-context-001](../../../tests/asl/scalar/sys/ACRE/scalar-fault-acre-context-001.asl)

Common placement requires an active SYS body. Successful recovery restores TPC directly and suppresses the ordinary scalar TPC increment. Validation and commit failures take their trap or incomplete path.

The two values restore the same context and record their distinct encoded low nibbles. Validate the current-ring image before attempting SYS commit. After successful commit, restore and consume the saved context, including the saved TPC and block state, queue values and validity, predicates, memory replay and provenance. Reserved request values fail common operand legality before recovery.

At the authoring baseline, same-ring fault entry overwrote the ECSTATE
and extended EBARG register bank while ACRE restored only the internal
record. Model commit `c5742d1edd6111a18ebe7ab81ab7f1ea40b05f8f`
preserves both portions of the prior image and retains the new fault's
diagnostics and vector entry. A missing prior frame follows normal fault
entry. Cross-ring entry saves the new trap record and register image in
the target ring and preserves the source ring's prior image.

The failed-commit AVS holds the saved TPC at 0x240, faults on odd
continuation 0x181, and retries to restore the preserved image including
software-edited BPC and queue words. Separate points cover validation
failure with an existing frame, a missing frame and cross-ring entry.
[Focused closure evidence](../../SCALAR_BLOCK_CLOSURE.md#acre-recovery)
