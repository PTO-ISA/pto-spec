---
id: PTO-SCALAR-SETC-TGT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
```

## Operation

```asl
let value = Reg5[n];
SetCommitTarget(value, FALSE);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/SETC.TGT.asl) — accepted fields, placement, effects and catalog form `setc_tgt_32_c02656d3a2b8`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ScalarOperationApplicable`, `BundleCommitTargetWritable`, `SetCommitTarget`.
- [validation.asl](../../../asl/block/model/commit/validation.asl) — `CompleteBundleAtWithAcceptedApplicabilityRules`.
- [scalar-decode-setc-tgt-canonical-001](../../../tests/asl/scalar/sys/SETC.TGT/scalar-decode-setc-tgt-canonical-001.asl)
- [scalar-exec-setc-tgt-direct-001](../../../tests/asl/scalar/sys/SETC.TGT/scalar-exec-setc-tgt-direct-001.asl)

Common scalar dispatch enters the active body and admits only Standard or Floating placement before the source read. Success advances TPC by 4 bytes.

Publish the complete source word as BARG.BPCN. The ordinary form does not set the compressed occurrence marker. No alignment check belongs to the write; block commit checks the selected continuation.
