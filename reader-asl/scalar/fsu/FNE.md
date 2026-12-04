---
id: PTO-SCALAR-FNE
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
let x = left[width-1:0];
let y = right[width-1:0];

let unordered = FPIsNaN(t, x) || FPIsNaN(t, y);
if FPIsSignalingNaN(t, x) || FPIsSignalingNaN(t, y) then
    RaiseFPFlags(Zeros{5} + 1);
end;

var condition = FALSE;
if !unordered then
    let both_zero = x[width-2:0] == Zeros{width-1} &&
                    y[width-2:0] == Zeros{width-1};
    let equal = x == y || both_zero;
    condition = !equal;
end;
let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/fsu/FNE.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [fsu.asl](../../../asl/scalar/model/dispatch/fsu.asl) — `ExecuteDecodedFSUForm → ExecuteDecodedFPCompare`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ReadReg5`, `WriteReg5`
- [scalar-fp.asl](../../../asl/scalar/model/fsu/scalar-fp.asl) — `ScalarFPEncodingCompare`, `ScalarFPEncodingEqual`, `ScalarFPEncodingLess`, NaN classification
- [numeric-status.asl](../../../asl/arch/state/numeric-status.asl) — `RecordNumericStatusFlags`
- [Canonical AVS witness](../../../tests/asl/scalar/fsu/FNE/scalar-decode-fne-canonical-001.asl), [AVS values](../../../tests/asl/scalar/fsu/FNE/scalar-bound-fne-values-001.asl), [AVS flags](../../../tests/asl/scalar/fsu/FNE/scalar-state-fne-flags-001.asl)

Snapshot both source carriers. Every unordered input yields false, including ordered inequality. The two signs of zero compare equal. Sticky NV is recorded for a signaling NaN in this quiet form. Type legality and encoded-source readiness precede operand reads. Numeric flags merge before Reg5 publication even when the destination discards.
