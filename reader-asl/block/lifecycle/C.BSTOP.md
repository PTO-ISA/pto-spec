---
id: PTO-BLOCK-C-BSTOP
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// Fixed 16-bit stop form with no operand fields.
let bytes = 2;
```

## Operation

```asl
let continuation = TPC + bytes;
if !CommitBlock(continuation) then return; end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/lifecycle/C.BSTOP.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [validation.asl](../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules
- [barg.asl](../../../asl/block/model/state/barg.asl) — BARGCommitPC
- [enter-stop.asl](../../../asl/block/model/lifecycle/enter-stop.asl) — StopBundleAt

The default continuation is the byte address after this stop. BARGCommitPC can select the block target. CommitBlock owns active-block and alignment checks, readiness and atomic drain, operation effects, header clear, selected TPC publication, and a possible post-commit trap taken from the already cleared block state. On incomplete non-Atomic completion, no state is cleared and the pinned command can return Executed with the block still live.
