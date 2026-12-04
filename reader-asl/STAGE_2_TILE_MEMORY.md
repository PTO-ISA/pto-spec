# PTO Reader ASL · Stage 2 Tile memory

**Non-normative Reader Pseudocode · Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`**

This batch adds 25 pages and revises the Stage 1 TLOAD and TSTORE examples.
Each page binds the selected BSTART form and describes its operation at
bundle completion. The review follows the specialized dispatch before
consulting any direct-operation wrapper. [Tile completion](../asl/block/model/dispatch/tile-execution.asl#L258)

| Group | Active owners | Pages | RECONCILED | DRAFT | BLOCKED |
| --- | ---: | ---: | ---: | ---: | ---: |
| Regular load, store, and prefetch | 3 | 3 | 1 | 2 | 0 |
| PE-local movement | 1 | 1 | 0 | 1 | 0 |
| Indexed load and store | 4 | 4 | 0 | 4 | 0 |
| Indexed ATOM and RED | 19 | 19 | 14 | 5 | 0 |
| **Batch** | **27** | **27** | **15** | **12** | **0** |

All 27 owners have Reader fragments and a status. The Tile surface now
has 97 pages for 119 active owners. The original review marked 12 pages DRAFT for differences with its
pinned model or older owner text. The shared
registry resolves every helper called in this chapter. [Registry v0.8.0](SHARED_PRIMITIVES.md)

## Reviewed patterns

| Representative | Rule carried through the family |
| --- | --- |
| [TLOAD](tile/memory-and-data-movement/regular/TLOAD.md) | Normal and transport forms use a byte stride, show nibble selection, and preserve allowable first-fault progress. Weight Shared computes the OHWI/OIHW address and channel-tail zero explicitly. |
| [TSTORE](tile/memory-and-data-movement/regular/TSTORE.md) | Read the selected source rectangle. Ordinary packed stores preserve the companion nibble. Atomic TSTORE captures operands at admission, then samples GM at each scheduled reduction. |
| [TPREFETCH](tile/memory-and-data-movement/regular/TPREFETCH.md) | Compute the element-stride footprint for all four PEs before the first prefetch event. Each packed coordinate visits its containing byte. |
| [GMOV](tile/memory-and-data-movement/pe-movement/GMOV.md) | Snapshot four peer-resolved Local sources before any destination write. Use the PE mask at publication and preserve payload and definedness. |
| [MGATHER_MASK](tile/memory-and-data-movement/irregular/MGATHER_MASK.md), [MSCATTER_MASK](tile/memory-and-data-movement/irregular/MSCATTER_MASK.md) | Use signed or unsigned byte displacements. Check the active predicate intersection before address generation. A packed byte lane reads or writes both nibbles. Gather publishes one fully defined destination. |
| [MGATHER_CAS](tile/memory-and-data-movement/irregular/MGATHER_CAS.md), [MSCATTER_POPC](tile/memory-and-data-movement/irregular/MSCATTER_POPC.md) | Check all active read and write targets before RMWs. Preserve duplicate occurrences. CAS conditionally writes and returns each sampled old value. POPC adds one modulo 2^32 for each active address. |

## Repository dispositions

- **Regular TSTORE.** Normal Local NORM validates and snapshots the
  top-left requested rectangle before any GM effect. Effective Col bounds
  the request and supplies the omitted dense GM pitch. Atomic Local NORM
  uses Col=1 on omission and requires explicit LB2 for multi-column sources.
  [Normal crop AVS](../tests/asl/block/execution/BSTART.TSTORE/block-exec-bstart-tstore-local-rectangle-001.asl),
  [Atomic omission AVS](../tests/asl/block/execution/BSTART.TSTORE/block-bound-bstart-tstore-atomic-norm-columns-001.asl).
- **Regular TLOAD and CUBE transport.** Ordinary Shared TLOAD uses
  Col=ValidCol on omission. Normal CUBE transport uses positive effective
  LB0/LB1 and effective LB2=1. Atomic CUBE preserves its explicit binding
  contract. M32 double-CELL supports FP64, S64, and U64, and ND2N8 TLOAD
  separately admits U64. [Shared omission AVS](../tests/asl/block/execution/BSTART.TLOAD/block-exec-bstart-tload-shared-columns-001.asl),
  [Normal CUBE dimension AVS](../tests/asl/block/model/dispatch/tlsu-layout-conversion/block-bound-tload-tstore-cube-dimensions-001.asl),
  [transport selector owner](../asl/block/attributes/B.DATR.asl).
- **GMOV.** Omitted B.IOR selects peer zero for every destination in the
  Core4 preflight. Explicit B.DIM values of one are legal.
  [Private peer selection](../asl/block/model/dispatch/tlsu-gmov.asl),
  [peer omission AVS](../tests/asl/block/execution/BSTART.GMOV/block-exec-bstart-gmov-default-peer-001.asl).
- **Indexed signed ranges and dimensions.** The command owners use
  effective dimensions and the accepted B.IOR optional signed-range schema.
  Canonical macros supply LB2 explicitly. A combined range and GPR mask
  use an unflagged Base/Min/Max record followed by the final flagged mask
  record. [Dimension owner](../asl/block/model/schema/dimensions.asl),
  [range binding](../asl/block/model/dispatch/scalar-schema.asl),
  [combined decoded form](../tests/asl/block/execution/BSTART.MGATHER/block-exec-bstart-mgather-range-gpr-mask-001.asl).
- **Independent masks.** The MASK operation's eligible PredicateCell
  ExecutionMask gates the operation MaskTile read. ExecutionMask-inactive
  gather output uses ZERO or MERGE. An active output with operation
  predicate zero uses PadValue. [Masked gather owner](../asl/tile/memory-and-data-movement/irregular/MGATHER_MASK.asl),
  [decoded dual-mask AVS](../tests/asl/block/execution/BSTART.MGATHER.MASK/block-exec-bstart-mgather-mask-dual-mask-bundle-001.asl).
- **Indexed INC and DEC.** Both forms use the low U32 element bits for
  their limit comparisons. [Integer operation owner](../asl/tile/model/memory/gm-atom-red.asl),
  [indexed ATOM width AVS](../tests/asl/tile/model/memory/gm-atom-red/tile-exec-gm-atom-width-001.asl).

## Confirmed architecture decision

**Decision 1A — MGATHER_MIN and MGATHER_MAX.** The old GM element and Tile
source use their DataType-width bits. The comparison is signed for S32/S64
and unsigned for U32/U64. With old S32 zero and the zero-extended S32
carrier `0x00000000FFFFFFFF` for `-1`, MIN stores `0xFFFFFFFF` and MAX
stores zero. Both return the sampled old value zero. [Integer operation owner](../asl/tile/model/memory/gm-atom-red.asl),
[indexed ATOM width AVS](../tests/asl/tile/model/memory/gm-atom-red/tile-exec-gm-atom-width-001.asl).

## Chapter checks

- Compared all 27 selector encodings against both the owning Tile metadata
  and the generated TLSU decoder's operation and engine mapping.
- `python3 reader-asl/check_samples.py --tile-memory` checks exact chapter
  membership, per-page front matter, shared calls and bound local names,
  source links, TLSU selectors, and the visible preflight and publication
  boundaries. The source paths and linked AVS were reviewed by reading.
- The original Reader batch used source review. The reconciliation adds
  focused AVS for the updated executable contracts.
