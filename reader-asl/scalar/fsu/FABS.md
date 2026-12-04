---
id: PTO-SCALAR-FABS
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let single = SrcType == '01';
// Shared Decode admits SrcType '00' and '01'.
```

## Operation

```asl
var result : bits(PTO_XLEN) = Reg5[n];
if single then
    result[63:32] = Zeros{32};
    result[31] = '0';
else
    result[63] = '0';
end;
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/fsu/FABS.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [fsu.asl](../../../asl/scalar/model/dispatch/fsu.asl) — `ExecuteDecodedFSUForm → ExecuteDecodedFPUnary`, ABS arm
- [scalar-fp.asl](../../../asl/scalar/model/fsu/scalar-fp.asl) — type decoding, carrier normalization and selected profile
- [numeric-status.asl](../../../asl/arch/state/numeric-status.asl) — `RecordNumericStatusFlags`

FP32 uses the low word and FP64 uses the full carrier. The sign-bit clear preserves NaN payloads and clears the sign of zero and infinity. The modeled zero flag vector preserves sticky status.
