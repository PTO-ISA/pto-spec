---
id: PTO-SCALAR-FSQRT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let t = if SrcType == '00' then FP64 else FP32;
// Shared Decode admits SrcType '00' and '01'.
let width = if t == FP64 then 64 else 32;
```

## Operation

```asl
let source = Reg5[n];
let (result, flags) = FPSqrt(t, FPRounding(), source[width-1:0]);

RaiseFPFlags(flags);
Reg5[d] = ZeroExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/fsu/FSQRT.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [fsu.asl](../../../asl/scalar/model/dispatch/fsu.asl) — `ExecuteDecodedFSUForm → ExecuteDecodedFPUnary`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ReadReg5`, `WriteReg5`
- [scalar-fp.asl](../../../asl/scalar/model/fsu/scalar-fp.asl) — `ScalarFPUnaryProfile`
- [reference-scalar-fp-specials.asl](../../../asl/scalar/model/fsu/reference-scalar-fp-specials.asl) — `ReferenceScalarFPUnarySpecial`, `ReferenceScalarFPUnaryProfile`
- [arithmetic.asl](../../../asl/scalar/model/fsu/arithmetic.asl) — `FloatingUnary`, `FloatingExponential`
- [reference-quantization.asl](../../../asl/scalar/model/fsu/reference-quantization.asl) — `ReferenceScalarFPFiniteEncoding`
- [numeric-status.asl](../../../asl/arch/state/numeric-status.asl) — `RecordNumericStatusFlags`
- [Canonical AVS witness](../../../tests/asl/scalar/fsu/FSQRT/scalar-decode-fsqrt-canonical-001.asl), [AVS values](../../../tests/asl/scalar/fsu/FSQRT/scalar-bound-fsqrt-values-001.asl), [AVS flags](../../../tests/asl/scalar/fsu/FSQRT/scalar-state-fsqrt-flags-001.asl), [AVS round](../../../tests/asl/scalar/fsu/FSQRT/scalar-bound-fsqrt-round-001.asl)

For positive finite input the reference uses SqrtRounded(value, 100) and packs with active rounding. Signed zeros and positive infinity are preserved. A negative nonzero input yields canonical quiet NaN and NV. Any NaN yields canonical quiet NaN and NV for a signaling input. Type legality and encoded-source readiness precede operand reads. Numeric flags merge before Reg5 publication even when the destination discards.
