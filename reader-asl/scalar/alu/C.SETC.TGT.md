---
id: PTO-SCALAR-C-SETC-TGT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
```

## Operation

```asl
let target = Reg5[n];

SetCommitTarget(target, TRUE);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/C.SETC.TGT.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `c_setc_tgt_16_736be9cada01`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ScalarOperationApplicable → BundleCommitTargetWritable`, `SetCompressedCommitTarget`

An active Standard or Floating block and a clear compressed-success marker are required
before source readiness. Success captures the whole source word, replaces BARG.BPCN and sets
the marker without changing the commit condition. Alignment is deferred until block commit
selects that target. The shared Scalar boundary covers decoding, applicability, operand
readiness and sequential retirement.
