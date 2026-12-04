---
id: PTO-SCALAR-SLLW
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
```

## Operation

```asl
let left = Reg5[n];
let right = Reg5[m];
let shift = UInt(right[4:0]);

let result = LSL(left[31:0], shift);
Reg5[d] = SignExtend{PTO_XLEN}(result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/SLLW.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `sllw_32_a37b63c16b27`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteDecodedSimpleBinary`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarBinaryW`

The five-bit low slice of the right source gives the shift amount. The shift acts on the low
32 bits and the result sign-extends. Shift zero preserves the selected bits. The shared
Scalar boundary covers decoding, applicability, operand readiness and sequential retirement.
