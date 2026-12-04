---
id: PTO-SCALAR-FMUL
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

let (result, flags) = FPMul(t, FPRounding(), x, y);

RaiseFPFlags(flags);
Reg5[d] = ZeroExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/fsu/FMUL.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [fsu.asl](../../../asl/scalar/model/dispatch/fsu.asl) — `ExecuteDecodedFSUForm → ExecuteDecodedFPBinary`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ReadReg5`, `WriteReg5`
- [scalar-fp.asl](../../../asl/scalar/model/fsu/scalar-fp.asl) — `ScalarFPBinaryProfile`
- [reference-quantization.asl](../../../asl/scalar/model/fsu/reference-quantization.asl) — `ReferenceScalarFPBinarySpecial`, `ReferenceScalarFPFiniteBinary`
- [numeric-status.asl](../../../asl/arch/state/numeric-status.asl) — `RecordNumericStatusFlags`
- [Canonical AVS witness](../../../tests/asl/scalar/fsu/FMUL/scalar-decode-fmul-canonical-001.asl), [AVS values](../../../tests/asl/scalar/fsu/FMUL/scalar-bound-fmul-values-001.asl), [AVS flags](../../../tests/asl/scalar/fsu/FMUL/scalar-state-fmul-flags-001.asl), [AVS round](../../../tests/asl/scalar/fsu/FMUL/scalar-bound-fmul-round-001.asl)

The signed-zero and infinity result sign is the XOR of input signs. Zero times infinity produces canonical quiet NaN with NV. Any NaN is canonicalized and signaling NaN contributes NV. Finite results use active rounding. Type legality and encoded-source readiness precede operand reads. Numeric flags merge before Reg5 publication even when the destination discards.
