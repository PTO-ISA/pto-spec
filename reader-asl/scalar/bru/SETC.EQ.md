---
id: PTO-SCALAR-SETC-EQ
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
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
let equal = left == operand;

SetCommitCondition(equal);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/SETC.EQ.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm → ExecuteDecodedSetCommitRegister`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `DecodeCompareModifier`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ApplyRestrictedCompareModifier`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `ExecuteSetCommit`
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ScalarOperationApplicable`

The active body must be a Conditional block and the successful-occurrence marker must be clear before operand reads. Selector values 00 and 11 both preserve SrcR on the executed restricted-comparison path. 01 and 10 extend the low word. Both operands are read before the sole comparison effect.
