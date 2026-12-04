<!-- GENERATED FROM: asl/block/model/commit/effects.asl -->
# Effects

**Normative ASL source:** `asl/block/model/commit/effects.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-BLOCK-MODEL-COMMIT-EFFECTS}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: block-model-commit-effects-purpose role=purpose-scope -->
## Purpose and scope

This unit holds the effect routines of the standalone block commands that act directly on memory, queues, or control state instead of configuring a bundle. They are the queue-manager commands (`HL.QMT`, `HL.QPOP`, `HL.QPUSH`), the memory commands (`MCOPY`, `MSET`), and the cross-block transfer state routine.

<!-- PTO-READER-BLOCK: block-model-commit-effects-concepts role=concepts-state -->
## Concepts and visible state

- The queue-manager routines call the general queue manager (GQM) and write their results to scalar destinations (`HL.QPOP` writes two). They also record the address, second operand, and flags in `_LastQueueLeft`, `_LastQueueRight`, and `_LastQueueFlags`.
- `MCOPY` uses `_MemoryCopyTemplate`: an active flag, the instruction PC, the destination, source, and length snapshots, and `progress`, the first byte not yet copied.
- `MSET` fills a range with the low byte of its value operand.
- Successful `MCOPY` and `MSET` record `_LastMemoryCommandAddress` and `_LastMemoryCommandSize`.

<!-- PTO-READER-BLOCK: block-model-commit-effects-rules role=rules-interactions -->
## Rules and interactions

`HL.QMT` flag bits are, from high to low, initialize, event, suspend, and restore. Initialize creates a queue with the capacity in bits `9:0` of the second operand and returns `capacity * 8` with status `00`. Without initialize, a known and uncorrupted queue returns its remaining count; otherwise the status is `01`. Event, then suspend or restore, run only after a successful primary operation. The command dispatcher rejects suspend and restore together with `Fault_IllegalInstruction` before this routine runs.

`MCOPY` rejects a wrapping range or overlapping nonempty source and destination ranges with `Fault_IllegalInstruction`. It then copies forward in steps of 8, 4, 2, or 1 bytes, using the largest size not above the remaining length. `MSET` rejects a wrapping range with `Fault_IllegalInstruction`, and a length above 262144 bytes or above the model memory size with `Fault_DataPage`. It then probes and fills the whole range in one store.

Design point: each `MCOPY` step probes both source and destination before reading the source. The ASL comment gives the reason: a rejected destination then leaves no source read or memory event behind.

Design point: `MCOPY` is restartable at step granularity. A faulting step does not advance `progress`, and the template survives in the trap context. When the same instruction runs again, it reuses the snapshots and resumes at `progress`, so committed bytes are not copied twice. The template is reused only when its recorded PC matches the current `TPC`.

Design point: overlapping ranges are rejected before the first step. As a result, the stepwise forward copy never reads a byte that an earlier step of the same copy wrote, and the destination always receives the original source bytes.

<!-- PTO-READER-BLOCK: block-model-commit-effects-boundaries role=boundaries -->
## Architectural boundaries

These routines are not part of the bundle commit path in [validation](validation.md). They are executed by their own commands.

`ExecuteCrossBlockTransferState` would record an ACR and block ID and set the `BARG` transfer to `Indirect`. PTO never reaches it: `CommandHandlerSupported` returns false for the cross-block handler, so `XB` raises `Fault_IllegalInstruction` first.

Queue semantics, including push and pop results, are owned by the GQM unit.

<!-- PTO-READER-BLOCK: block-model-commit-effects-example role=example-usage -->
## Non-normative reading example

This example illustrates the current ASL owner and does not replace the normative operation.

`MCOPY` with a length of 13 bytes copies 8 bytes, then 4, then 1. If the 4-byte step faults on its destination, `progress` stays at 8 and no byte of that step is read or written. The retry copies bytes 8 to 11 and then byte 12.

<!-- PTO-READER-BLOCK: block-model-commit-effects-related role=related-owners-navigation -->
## Related owners

- [MCOPY](../../lifecycle/MCOPY.md) and [MSET](../../lifecycle/MSET.md) are the memory-command pages.
- [HL.QMT](../../lifecycle/HL.QMT.md), [HL.QPOP](../../lifecycle/HL.QPOP.md), and [HL.QPUSH](../../lifecycle/HL.QPUSH.md) are the queue-command pages.
- [General queue management](../../../arch/programming-model/general-queue-management.md) owns queue behavior.
- [XB](../../encoding/XB.md) is the rejected cross-block encoding.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/block/model/commit/effects.asl -->
```asl
// PTO-UNIT: {"id":"PTO-BLOCK-MODEL-COMMIT-EFFECTS","surface":"block","classification":["model","commit","effects"],"depends_on":["PTO-BLOCK-MODEL-LIFECYCLE-LIFETIME"]}
pure func MemoryRangeWraps(address: Word, length: Word) => boolean
begin
    if length == Zeros{PTO_XLEN} then
        return FALSE;
    end;
    let end_address = address + length;
    return UInt(end_address) < UInt(address);
end;

func ExecuteCrossBlockTransferState(acr_id: bits(10), block_id: bits(7))
begin
    _LastCrossBlockACR = acr_id;
    _LastCrossBlockID = block_id;
    _BARG.transfer_type = BundleTransfer_Indirect;
end;
```
<!-- GENERATED-ASL-END: unit -->
