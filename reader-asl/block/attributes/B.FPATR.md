---
id: PTO-BLOCK-B-FPATR
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let pre_quant = PreQuantMode;
let activation = ReluMode;
let group_n_code = GroupNCode;
let row_max = RowMaxEn == '1';
let group_max = GroupMaxEn == '1';
let row_max_init = RowMaxInit == '1';
let max_abs = MaxAbsEn == '1';
let trans_a = TransA == '1';
let trans_b = TransB == '1';
let scale_c = CScaleEn == '1';
// Shared Decode checks PreQuantMode, ReluMode and GroupNCode domains.
// The encoding fixes Func=2, ElementWiseEn=0, Reserved=0, Opc1=2, Opcode=1, W=1.
```

## Operation

```asl
// Placement and local reduction-control checks precede the latch.
SetFixedPointAttributes(pre_quant, activation, group_n_code, row_max,
    group_max, row_max_init, max_abs, trans_a, trans_b, scale_c);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/attributes/B.FPATR.asl) — accepted fields, encoding forms and contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`.
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated `CommandFormOperandsLegal`.
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — `BundleFixedPointAttributesCanBePlaced` and `CommandHandler_SetBundleFixedPointAttributes`.
- [attributes.asl](../../../asl/block/model/schema/attributes.asl) — `SetBundleFixedPointAttributeState`.
- [cube-tmatmul.asl](../../../asl/block/model/dispatch/cube-tmatmul.asl) — matrix post-processing parameter routing.
- [cube-destination.asl](../../../asl/block/model/dispatch/cube-destination.asl) — effective destination and publication preparation.
- [block-fault-b-fpatr-controls-010.asl](../../../tests/asl/block/attributes/B.FPATR/block-fault-b-fpatr-controls-010.asl) — field relationship checks.
- [block-exec-b-fpatr-commit-006.asl](../../../tests/asl/block/attributes/B.FPATR/block-exec-b-fpatr-commit-006.asl) — complete output group.

The command requires an active CUBE Matrix header and precedes effective scalar,
Local and Shared bindings. Before latching, the setter requires RowMaxEn for
RowMaxInit, agreement between GroupMaxEn and nonzero GroupNCode, and at least
one maximum reduction for MaxAbsEn. The descriptor preserves raw mode selections,
including the all-disabled encoding. A participating CUBE Matrix operation
requires a present descriptor. The completed operation validates numeric formats,
CCTRL, Shared-only transpose and eligible accumulator scaling. D conversion and
any auxiliary results belong to the completed operation.
