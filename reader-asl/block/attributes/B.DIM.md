---
id: PTO-BLOCK-B-DIM
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

The accepted binary forms fix the destination slot. The common operand
binding follows the selected form.

| Form | Fixed bits 14:12 | Decode binding |
| --- | --- | --- |
| LB0 | `000` | `let d = 0;` |
| LB1 | `001` | `let d = 1;` |
| LB2 | `010` | `let d = 2;` |

```asl
let n = UInt(RegSrc);
let imm = ZeroExtend{PTO_XLEN}(uimm17);
// Shared Decode requires RegSrc in 0..23.
```

## Operation

Shared primitives [`GPR`](../../SHARED_PRIMITIVES.md#primitive-gpr)
and [`LB`](../../SHARED_PRIMITIVES.md#primitive-lb).

```asl
let sum : bits(PTO_XLEN) = GPR[n] + imm;
LB[d] = ZeroExtend{PTO_XLEN}(sum[15:0]);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/attributes/B.DIM.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated `CommandFormOperandsLegal`
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — `CommandHandler_SetBundleDimension`
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — `CommandDecodedBundleDimension`
- [dimensions.asl](../../../asl/block/model/schema/dimensions.asl) — `SetBundleDimension`
- [block-bound-b-dim-gpr-001.asl](../../../tests/asl/block/attributes/B.DIM/block-bound-b-dim-gpr-001.asl) — selector 23/24 boundary

The generated guard rejects selectors 24–31 before the dispatch arm reads the register. Active-header placement precedes that read. The setter changes the selected value and presence once, with the duplicate check at the setter. The completed operation determines the LB slot meanings.
