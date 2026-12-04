---
id: PTO-SCALAR-HL-CMP-ANDI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let immediate = SignExtend{PTO_XLEN}(simm24);
```

## Operation

```asl
let left = Reg5[n];
let combined = left AND immediate;
let condition = combined != Zeros{PTO_XLEN};

let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/HL.CMP.ANDI.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `ExecuteCompareLogical`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ScalarImplicitSourceOperandsLegal`, `ReadReg5`, `WriteReg5`
- [Canonical AVS witness](../../../tests/asl/scalar/bru/HL.CMP.ANDI/scalar-decode-hl-cmp-andi-canonical-001.asl) and [execution AVS](../../../tests/asl/scalar/bru/HL.CMP.ANDI/scalar-exec-hl-cmp-andi-direct-001.asl)

simm24 is sign-extended to XLEN. Test the full bitwise combination for nonzero after reading the sources. The comparison publishes a full XLEN zero or one through Reg5.
