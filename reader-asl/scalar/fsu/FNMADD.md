---
id: PTO-SCALAR-FNMADD
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
let a = UInt(SrcA);
let t = if SrcType == '00' then FP64 else FP32;
// Shared Decode admits SrcType '00' and '01'.
let width = if t == FP64 then 64 else 32;
```

## Operation

```asl
let addend = Reg5[a];
let left = Reg5[n];
let right = Reg5[m];

let (result, flags) = FPFused(t, FPRounding(),
    addend[width-1:0], left[width-1:0], right[width-1:0], FALSE, TRUE);

RaiseFPFlags(flags);
Reg5[d] = ZeroExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/fsu/FNMADD.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [fsu.asl](../../../asl/scalar/model/dispatch/fsu.asl) — `ExecuteDecodedFSUForm → ExecuteFPMulAdd`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ReadReg5`, `WriteReg5`
- [scalar-fp.asl](../../../asl/scalar/model/fsu/scalar-fp.asl) — `FPMulAdd`
- [reference-scalar-fp-specials.asl](../../../asl/scalar/model/fsu/reference-scalar-fp-specials.asl) — `ReferenceScalarFPFusedSpecial`, `ReferenceFPMulAdd`
- [reference-quantization.asl](../../../asl/scalar/model/fsu/reference-quantization.asl) — `ReferenceScalarFPFusedFinite`, `ReferenceScalarFPFiniteEncoding`
- [numeric-status.asl](../../../asl/arch/state/numeric-status.asl) — `RecordNumericStatusFlags`
- [Canonical AVS witness](../../../tests/asl/scalar/fsu/FNMADD/scalar-decode-fnmadd-canonical-001.asl), [AVS values](../../../tests/asl/scalar/fsu/FNMADD/scalar-bound-fnmadd-values-001.asl), [AVS flags](../../../tests/asl/scalar/fsu/FNMADD/scalar-state-fnmadd-flags-001.asl), [AVS round](../../../tests/asl/scalar/fsu/FNMADD/scalar-bound-fnmadd-round-001.asl)

The finite profile computes −(left × right + addend) with one rounding. Its rational exact-zero path returns +0. The special profile classifies the original operands before applying the variant signs. An input NaN selects canonical quiet NaN and raises NV for signaling NaN. Absent NaNs, infinity multiplied by zero or opposite-signed effective infinities returns canonical quiet NaN with NV. Type legality and encoded-source readiness precede operand reads. Numeric flags merge before Reg5 publication even when the destination discards.
