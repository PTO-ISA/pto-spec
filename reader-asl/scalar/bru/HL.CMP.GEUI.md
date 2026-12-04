---
id: PTO-SCALAR-HL-CMP-GEUI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let immediate = ZeroExtend{PTO_XLEN}(uimm24);
```

## Operation

```asl
let left = Reg5[n];
let condition = UInt(left) >= UInt(immediate);

let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/HL.CMP.GEUI.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `ExecuteCompare`, `ConditionHolds`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ScalarImplicitSourceOperandsLegal`, `ReadReg5`, `WriteReg5`
- [Canonical AVS witness](../../../tests/asl/scalar/bru/HL.CMP.GEUI/scalar-decode-hl-cmp-geui-canonical-001.asl) and [execution AVS](../../../tests/asl/scalar/bru/HL.CMP.GEUI/scalar-exec-hl-cmp-geui-direct-001.asl)

uimm24 is zero-extended to XLEN. The comparison publishes a full XLEN zero or one through Reg5.
