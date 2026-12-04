---
id: PTO-BLOCK-B-DATR
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let type_code = DataType;
let layout = Layout;
let pad_or_id = PadValueOrByteId;
let mode = CMode;
let rounding = RMode;
let sat = Sat == '1';
let canonicalize = Canonicalize == '1';
let invert = PredInv == '1';
let zero = Zero == '1';
```

## Operation

```asl
// The active header has no previous B.DATR.
let atomic_store = Block.operation_valid &&
    Block.operation_class == TileMemory &&
    Block.selector_valid && Block.selector[4:0] == '00001' &&
    canonicalize;
if UInt(mode) > 5 && !atomic_store then
    IllegalInstruction();
    return;
end;

SetDataAttributes(type_code, layout, pad_or_id, mode, rounding,
    sat, canonicalize, invert, zero);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/attributes/B.DATR.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated `CommandFormOperandsLegal`
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — `CommandHandler_SetBundleDataAttributes`
- [command-data-attributes.asl](../../../asl/block/model/dispatch/command-data-attributes.asl) — `SetBundleDataAttributesFromCommand`
- [control-state.asl](../../../asl/block/model/state/control-state.asl) — `SetBundleDataAttributeState`
- [descriptor-legality.asl](../../../asl/block/model/dispatch/descriptor-legality.asl) — `BundleDataTypeFieldValid`

Fixed bit 12 and form legality precede header placement. Raw CMode 6–7 only pass the command check for the Atomic TSTORE context. Type/layout validation precedes latching; on success the raw union, controls and presence become bundle state. Later operation schemas interpret those values, including CCTRL, PadValue and broadcast-byte-offset uses.
