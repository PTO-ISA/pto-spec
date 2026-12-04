---
id: PTO-BLOCK-B-IOT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

Select the operand roles and lifetime flags from the matched form. One-source
forms have fixed bit 26. In two-source forms bit 26 is part of SrcTile1.

| Fixed bits 14:12 | Bit 26 for one-source forms | Source roles | Reuse bindings in source order |
| --- | --- | --- | --- |
| `010` | — | source0, source1 | `let reuse0 = FALSE; let reuse1 = FALSE;` |
| `011` | — | source0, source1 | `let reuse0 = TRUE; let reuse1 = FALSE;` |
| `100` | — | source0, source1 | `let reuse0 = TRUE; let reuse1 = TRUE;` |
| `101` | `0` | source0 | `let reuse0 = TRUE; let reuse1 = FALSE;` |
| `101` | `1` | source0 | `let reuse0 = FALSE; let reuse1 = FALSE;` |
| `110` | — | none | `let reuse0 = FALSE; let reuse1 = FALSE;` |
| `111` | — | source0, source1 | `let reuse0 = FALSE; let reuse1 = TRUE;` |

The matching source-only forms fix the size and destination fields to zero.
Destination forms carry DstTile and require SizeCode in 1–10, including when
PEMode is zero. The `110` form always carries a destination.

```asl
let has_src0 = FieldPresent(SrcTile0);
let has_src1 = FieldPresent(SrcTile1);
let has_dst = FieldPresent(DstTile);
let src0 = if has_src0 then UInt(SrcTile0) else 0;
let src1 = if has_src1 then UInt(SrcTile1) else 0;
let dst = if has_dst then UInt(DstTile) else 0;
let size = if has_dst then UInt(SizeCode) else 0;
let mask = DecodePEMask(PEMode);
let last = L == '1';
```

## Operation

```asl
if mask == '0000' then
    if Block.in_header then
        RecordZeroParticipation();
        OpenRangeGroup(Local, TRUE, has_src0, has_src1, has_dst);
    end;
    return;
end;

// TGPR2T placement raises Fault_BundleControl before installing a
// participating destination if its B.IOR records are not adjacent.
// An open stream rejects a fifth effective binding with Fault_TileLegality.
// A binding after L raises Fault_BundleControl.
let appended = AppendLocalBinding(has_dst, dst, size, mask,
    has_src0, src0, has_src1, src1, reuse0, reuse1, last);
if !appended then return; end;
OpenRangeGroup(Local, FALSE, has_src0, has_src1, has_dst);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/operands/B.IOT.asl) — accepted encoding, `PTO-B-IOT-STREAM-001` and reuse functions.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`.
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated form and operand checks.
- [commands.asl](../../../asl/block/model/dispatch/commands.asl#L198) — `CommandHandler_BindBundleTileIO`.
- [bundle-encoding.asl](../../../asl/block/model/schema/bundle-encoding.asl) — `PEMaskOfPEMode`.
- [tile-bindings.asl](../../../asl/block/model/operands/tile-bindings.asl) — append, closing `L`, and relative source marking.
- [range-modifiers.asl](../../../asl/block/model/operands/range-modifiers.asl) — `OpenBundleRangeTileGroup`.
- [local-generation.asl](../../../asl/block/model/operands/local-generation.asl) — complete-block allocation and writer effects.
- [source-lifetime.asl](../../../asl/block/model/state/source-lifetime.asl) — retain-dominant payload lifetime at completion.
- [block-decode-b-iot-last-use-005.asl](../../../tests/asl/block/operands/B.IOT/block-decode-b-iot-last-use-005.asl) — reuse encodings.
- [block-exec-b-iot-zero-mask-001.asl](../../../tests/asl/block/operands/B.IOT/block-exec-b-iot-zero-mask-001.asl) — zero participation without an effective binding.

The effective binding records presence independently of selector code zero,
which names T#1 for a source and the T hand for a destination. Each relative
source resolves newest-first in its encoded hand before any destination is
allocated or published. The accepted block has at most four effective records
with the same mask. L closes the effective sequence. Source last-use is
controlled by its own reuse flag. A destination reserves the capacity selected by SizeCode
independently for each selected PE during completion. Successful publication
pushes a new generation in binding order. Ordinary last-use consumes the
selected-PE payload on successful non-squashed completion while preserving
generation identity. If several roles resolve to one generation, any reuse
occurrence retains the payload for the corresponding PE. A source promoted
to the B.ASSEMBLE Local ParentRef must carry reuse.

Shared command-stream guards run before the zero branch.
[The TIMG2COL parameter contract](../../../asl/block/model/operands/timg2col-parameters.asl#L208)
rejects physically interleaved commands. The pinned model accordingly rejects
a zero-mask B.IOT between its two B.IOR records.

**Stage 2 architecture decision A.** A zero-mask B.IOT may retire
between the TGPR2T B.IOR records through the zero-participation branch.
If the block subsequently binds a participating destination, the shared
placement check requires physical adjacency. An interleave raises
`Fault_BundleControl` before appending that destination binding. The
pinned stream guard admits the zero-mask word `0x0008e013` and does not
retain the adjacency needed by the later destination check. The Reader
uses the confirmed rule and remains `DRAFT` while the pinned model
differs.
[Stream guard](../../../asl/block/model/dispatch/scalar-schema.asl#L14),
[B.IOR witness](B.IOR.md),
[decision record](../../STAGE_2_BLOCK_HEADER_RANGES.md#confirmed-architecture-decision)

An open stream rejects a fifth effective B.IOT before adding the
record. Passing four-record and failing five-record AVS cases
cover the cap. A zero-mask B.IOT does not increase the effective
count. The command-level check preserves the model's backing
capacity and the direct operand fixture helpers.

Model commit `af25ac1e204b3e894ea35c485c4519deb10580a1` verifies
the TGPR2T adjacency and zero-only completion cases along with the
boundary above.
[Focused closure evidence](../../SCALAR_BLOCK_CLOSURE.md#block-operand-streams)
