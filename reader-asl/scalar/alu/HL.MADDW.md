---
id: PTO-SCALAR-HL-MADDW
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d0 = UInt(RegDst0);
let d1 = UInt(RegDst1);
let a = UInt(SrcD);
let n = UInt(SrcL);
let m = UInt(SrcR);
```

## Operation

```asl
let addend = Reg5[a];
let left = Reg5[n];
let right = Reg5[m];

let product = SInt(left[31:0]) * SInt(right[31:0]);
let result : bits(PTO_XLEN) = Zeros{PTO_XLEN} + (product + SInt(addend[31:0]));

Reg5[d0] = SignExtend{PTO_XLEN}(result[31:0]);
Reg5[d1] = SignExtend{PTO_XLEN}(result[63:32]);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/HL.MADDW.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `hl_maddw_48_6fac897f0264`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ExecuteScalarMultiplyAddPair` → `MultiplyWideSigned`, `MultiplyWideUnsigned`

The signed low 32-bit source values produce a 64-bit result. Include the signed addend at
the selected width before splitting the result. The two 32-bit halves each sign-extend to
XLEN. All sources are read before either write. Publish the low half first and the high half
second. On a destination alias the high half is the final GPR value or the newest queue
entry. The shared Scalar boundary covers decoding, applicability, operand readiness and
sequential retirement.
