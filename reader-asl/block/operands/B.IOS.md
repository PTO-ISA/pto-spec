---
id: PTO-BLOCK-B-IOS
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

| Matched form | Size binding | Reuse |
| --- | --- | --- |
| Bit 26 is zero | SizeCode 0–12 | `let reuse = TRUE;` |
| Bit 26 is one, source only | zero | `let reuse = FALSE;` |

```asl
let id = UInt(SharedTileID);
let size = if FieldPresent(SizeCode) then UInt(SizeCode) else 0;
let source = size == 0;
let mask = DecodePEMask(PEMode);
```

## Operation

```asl
if mask == '0000' then
    if Block.in_header then
        RecordZeroParticipation();
        OpenRangeGroup(Shared, TRUE, source, FALSE, !source);
    end;
    return;
end;

let appended = AppendSharedBinding(id, size, mask, reuse);
if !appended then return; end;
OpenRangeGroup(Shared, FALSE, source, FALSE, !source);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/operands/B.IOS.asl) — accepted encoding, `PTO-B-IOS-SHARED-STATE-001` and `BIOSSharedSourceReuse`.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`.
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated form and operand checks.
- [commands.asl](../../../asl/block/model/dispatch/commands.asl#L140) — `CommandHandler_BindBundleSharedIO`.
- [bundle-encoding.asl](../../../asl/block/model/schema/bundle-encoding.asl) — `PEMaskOfPEMode`.
- [shared-bindings.asl](../../../asl/block/model/operands/shared-bindings.asl) — `BindBundleSharedIOWithReuse` and payload readiness.
- [range-modifiers.asl](../../../asl/block/model/operands/range-modifiers.asl) — `OpenBundleRangeSharedGroup`.
- [shared-generation.asl](../../../asl/block/model/operands/shared-generation.asl) — Shared generation selection and publication.
- [source-lifetime.asl](../../../asl/block/model/state/source-lifetime.asl) — deferred consumption of the complete Shared payload.
- [block-exec-b-ios-last-use-decode-003.asl](../../../tests/asl/block/operands/B.IOS/block-exec-b-ios-last-use-decode-003.asl) — source and destination encodings.

S0 is an ordinary Shared ID. Size zero binds an ordinary source unless that
binding is reclassified as an exact reused destination by a contiguous
B.ASSEMBLE continuation. Reclassification requires reuse. Nonzero size fixes
the complete Core-wide destination capacity. The mask selects participants
without scaling capacity or implying payload offsets. No fifth effective
binding or duplicate Shared ID is accepted. Successful last-use captures the
generation and mask. Each successful participant can retire, and the last
declared successful participant consumes the complete generation's payload
once, retaining Sx identity and descriptor. A singleton destination may
publish a complete parent without a B.ASSEMBLE modifier. A multi-PE
destination requires the modifier and collective publication. Reuse, fault, retry, squash and
zero participation preserve payload lifetime.

The shared command-stream guard runs before zero participation. For example,
a zero-mask source word `0x00001013` physically between the two TIMG2COL
B.IOR records raises Fault_BundleControl before marking a discarded group.
The [TIMG2COL parameter contract](../../../asl/block/model/operands/timg2col-parameters.asl#L208)
rejects such interleaves. The pinned TGPR2T stream guard also rejects that
zero B.IOS while a second B.IOR is pending without a prior zero-participation
marker. [TGPR2T decision for a zero-mask B.IOT](../../STAGE_2_BLOCK_HEADER_RANGES.md#confirmed-architecture-decision)
