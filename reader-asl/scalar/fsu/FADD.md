---
id: PTO-SCALAR-FADD
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
let t = if SrcType == '00' then FP64 else FP32;
// Shared Decode admits SrcType '00' and '01'.
let width = if t == FP64 then 64 else 32;
```

## Operation

```asl
let left = Reg5[n];
let right = Reg5[m];
let (result, flags) = FPAdd(t, FPRounding(),
    left[width-1:0], right[width-1:0]);

RaiseFPFlags(flags);
Reg5[d] = ZeroExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/fsu/FADD.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [fsu.asl](../../../asl/scalar/model/dispatch/fsu.asl) — `ExecuteDecodedFSUForm → ExecuteDecodedFPBinary`
- [scalar-fp.asl](../../../asl/scalar/model/fsu/scalar-fp.asl) — type decoding, carrier normalization and selected profile
- [numeric-status.asl](../../../asl/arch/state/numeric-status.asl) — `RecordNumericStatusFlags`
- [reference-quantization.asl](../../../asl/scalar/model/fsu/reference-quantization.asl) — `ReferenceScalarFPBinarySpecial` and `ReferenceScalarFPFiniteBinary`

Type legality precedes source reads. The chosen rounding mode applies once to the FP result. The shared FP step handles NaNs, infinities, exact-zero signs and flags. Sticky flags merge before publication even for a discarded destination.
