---
id: PTO-SCALAR-CMP-GEU
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
let modifier = SrcRType;
```

## Operation

```asl
let right = Reg5[m];
var operand = right;
if modifier == '01' then
    operand = SignExtend{PTO_XLEN}(right[31:0]);
elsif modifier == '10' then
    operand = ZeroExtend{PTO_XLEN}(right[31:0]);
end;
let left = Reg5[n];
let condition = UInt(left) >= UInt(operand);

let result = if condition then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/CMP.GEU.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `ExecuteCompare`, `ConditionHolds`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `DecodeCompareModifier`
- [ALU semantics](../../../asl/scalar/model/alu/semantics.asl) — `ApplyRestrictedCompareModifier`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ScalarImplicitSourceOperandsLegal`, `ReadReg5`, `WriteReg5`
- [Canonical AVS witness](../../../tests/asl/scalar/bru/CMP.GEU/scalar-decode-cmp-geu-canonical-001.asl) and [execution AVS](../../../tests/asl/scalar/bru/CMP.GEU/scalar-exec-cmp-geu-direct-001.asl)

Right source is snapshotted before the left. Modifier 01 sign-extends the low word and 10 zero-extends it. 00 and 11 both preserve the source. The comparison publishes a full XLEN zero or one through Reg5.
