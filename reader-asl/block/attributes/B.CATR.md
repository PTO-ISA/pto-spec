---
id: PTO-BLOCK-B-CATR
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let trap_enabled = trap == '1';
let atomic = atom == '1';
let acquire = aq == '1';
let release = rl == '1';
let remote = far == '1';
let dimension_reduction = DR == '1';
```

## Operation

```asl
// Placement requires an active header with no previous B.CATR.
SetControlAttributes(trap_enabled, atomic, acquire, release, remote,
    dimension_reduction);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/attributes/B.CATR.asl) — accepted fields, encoding forms and contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`.
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated `CommandFormOperandsLegal`.
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — `CommandHandler_SetBundleControlAttributes`.
- [attributes.asl](../../../asl/block/model/schema/attributes.asl) — `SetBundleControlAttributeState`.
- [enter-stop.asl](../../../asl/block/model/lifecycle/enter-stop.asl) — `StopBundleAt`.
- [block-fault-b-catr-post-trap-001.asl](../../../tests/asl/block/attributes/B.CATR/block-fault-b-catr-post-trap-001.asl) — post-commit trap with atom=0.

All six bits are independent. Omitting the record leaves the controls clear. The
command sets presence even when every control is zero. The controls take effect
at block execution or commit. Acquire and release impose their respective
later-block and earlier-block memory ordering. The far control routes execution
but leaves result commit on the initiating core. Only eligible VEC, SFU and
TLSU operations consume dimension reduction. Participating Atomic TSTORE
rejects atom=1 in its own preflight. With trap=1, successful commit clears the
block and saves its selected continuation for trap return, including when
atom=0.
