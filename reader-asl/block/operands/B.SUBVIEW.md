---
id: PTO-BLOCK-B-SUBVIEW
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let second = SrcSelect == '1';
let n = UInt(RegSrc);
let imm = uimm11;
let size = UInt(SubviewSizeCode);
// Shared Decode requires an absolute GPR and a raw size in 1..12.
```

## Operation

```asl
// Placement resolves the open B.IOT or B.IOS range group.
if RangeGroup.discarded then return; end;

let offset : bits(PTO_XLEN) = GPR[n] + ZeroExtend{PTO_XLEN}(imm);
BindSubview(second, n, imm, size, offset);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/operands/B.SUBVIEW.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated `CommandFormOperandsLegal`
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — `CommandHandler_ApplyBundleSubview`
- [range-modifiers.asl](../../../asl/block/model/operands/range-modifiers.asl) — `BundleRangeSubviewLegal` and `RecordBundleRangeSubview`
- [subview-descriptor.asl](../../../asl/block/model/operands/subview-descriptor.asl) — later resolution of a bound Local subview
- [shared-bindings.asl](../../../asl/block/model/operands/shared-bindings.asl) — `BundleSharedSubviewOffsetRawForPE`
- [shared-generation.asl](../../../asl/block/model/operands/shared-generation.asl) — `MaterializeBundleSharedSubviewForPE`

The raw fields and open group must be legal before this boundary. A zero-participation group retires the syntax without reading the GPR or publishing a range role. A live group enforces role order and applies the Local or Shared size domain. The command records the original operands and computed offset. Local consumers use the captured offset. Shared consumers derive each
participating PE’s view from the raw selector and immediate in that PE’s
private GPR context under `PTO-B-SUBVIEW-SHARED-PER-PE-001`.
