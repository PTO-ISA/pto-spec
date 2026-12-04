---
id: PTO-BLOCK-B-HINT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let trace = FieldPresent(B/E);
let target = !trace && FieldPresent(simm16);
let trace_end = if trace then B/E == '1' else FALSE;
let valid = !trace && !target && V == '1';
let likely = !trace && !target && L/UL == '1';
let temperature = if trace || target then Zeros{2} else temp;
let lines = if trace || target then Zeros{12} else prefetch_size;
let target_valid = target && V == '1';
let target_offset = if target_valid then simm16 else Zeros{16};
let payload = EncodedInstruction;
```

## Operation

```asl
if trace then
    let start = TPC;
    let next = start + 4;
    if Block.active then
        if !CommitBlock(start) then return; end;
        if TPC != start then return; end;
    end;
    OpenBlock(start, Standard, Fallthrough, next, next, next, TRUE, NoDescriptor);
elsif !Block.in_header || Hint.present then
    RaiseTrap(Fault_BundleControl, TPC);
    return;
end;

Hint.payload = payload;
Hint.present = TRUE;
Hint.trace = trace;
Hint.trace_end = trace_end;
Hint.branch_valid = valid;
Hint.branch_likely = likely;
Hint.temperature = temperature;
Hint.prefetch_size = lines;
Hint.target_valid = target_valid;
Hint.target_offset = target_offset;
Hint.epoch = Hint.epoch + 1;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/lifecycle/B.HINT.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [validation.asl](../../../asl/block/model/commit/validation.asl) — LinxTraceBoundaryHintApplies, CompleteBundleAt
- [begin.asl](../../../asl/block/model/lifecycle/begin.asl) — BeginBundle
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — BundleTransformHint

Ordinary and BR.LIKELY forms latch one advisory record and use shared four-byte retirement. BR.LIKELY records V and the signed halfword displacement from the block BPC as target-prediction state. V=0 clears target validity and discards the displacement. The record cannot change the functional indirect target, legality, or fault behavior. TRACE first completes a predecessor and opens a new Standard block only on the selected path. BeginBundle advances TRACE to its next header PC. The opened block stays live with no installed operation descriptor. LinxTraceBoundaryHintApplies is false in the portable profile. Field spellings B/E and L/UL are catalog names; ASL decoder symbols are B_E and L_UL. The epoch increments for every installed form.
