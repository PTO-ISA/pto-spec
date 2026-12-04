---
id: PTO-SCALAR-FRECIP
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
let (result, flags) = FPReciprocal(t, FPRounding(), source[width-1:0]);

RaiseFPFlags(flags);
Reg5[d] = ZeroExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/fsu/FRECIP.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [fsu.asl](../../../asl/scalar/model/dispatch/fsu.asl) — `ExecuteDecodedFSUForm → ExecuteDecodedFPUnary`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ReadReg5`, `WriteReg5`
- [scalar-fp.asl](../../../asl/scalar/model/fsu/scalar-fp.asl) — `ScalarFPUnaryProfile`
- [reference-scalar-fp-specials.asl](../../../asl/scalar/model/fsu/reference-scalar-fp-specials.asl) — `ReferenceScalarFPUnarySpecial`, `ReferenceScalarFPUnaryProfile`
- [arithmetic.asl](../../../asl/scalar/model/fsu/arithmetic.asl) — `FloatingUnary`, `FloatingExponential`
- [reference-quantization.asl](../../../asl/scalar/model/fsu/reference-quantization.asl) — `ReferenceScalarFPFiniteEncoding`
- [numeric-status.asl](../../../asl/arch/state/numeric-status.asl) — `RecordNumericStatusFlags`
- [Canonical AVS witness](../../../tests/asl/scalar/fsu/FRECIP/scalar-decode-frecip-canonical-001.asl), [AVS values](../../../tests/asl/scalar/fsu/FRECIP/scalar-bound-frecip-values-001.asl), [AVS flags](../../../tests/asl/scalar/fsu/FRECIP/scalar-state-frecip-flags-001.asl), [AVS round](../../../tests/asl/scalar/fsu/FRECIP/scalar-bound-frecip-round-001.asl)

For finite nonzero input the reference divides one by the source, then packs with active rounding. A signed zero gives a same-sign infinity and DZ. A signed infinity gives a same-sign zero. Any NaN yields canonical quiet NaN and NV for a signaling input. Type legality and encoded-source readiness precede operand reads. Numeric flags merge before Reg5 publication even when the destination discards.
