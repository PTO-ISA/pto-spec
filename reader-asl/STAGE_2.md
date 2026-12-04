# PTO Reader ASL · Stage 2 authoring coverage

**Non-normative Reader Pseudocode · Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`**

Each of the 663 active mnemonic owners has one Reader page at the path
listed in the inventory. Each page contains Decode, Operation and an
internal reconciliation section. Alternate encoded forms share their
owning page. [Mnemonic inventory](inventory.tsv)

| Surface | Active owners | Reader pages | RECONCILED | DRAFT | BLOCKED | Missing |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Scalar | 468 | 468 | 465 | 3 | 0 | 0 |
| Block | 76 | 76 | 74 | 2 | 0 | 0 |
| Tile | 119 | 119 | 42 | 77 | 0 | 0 |
| **Total** | **663** | **663** | **581** | **82** | **0** | **0** |

DRAFT records a documented source difference or an incomplete model
agreement. The status for each mnemonic appears in its page header.
All calls in the pseudocode are builtins or appear in the shared
registry. [Registry v0.10.0](SHARED_PRIMITIVES.md)

## Completion batches

| Family | New pages | RECONCILED | DRAFT | Authoring and source checks |
| --- | ---: | ---: | ---: | --- |
| Scalar SYS | 34 | 33 | 1 | Bind the exact SSR address or request operand. Trace device effects and wait or trap boundaries. Cache and TLB commands show the selected completion state and operand. SYNC.CORE shows arrival, release and retirement. |
| Remaining Block commands | 65 | 65 | 0 | Separate matched fields, transfer selection and target snapshot from predecessor commit. Distinguish frame entry, restore and return, queue effects, copy progress and whole-range fill. BSTART.TIMG2COL shows GM coordinate mapping and Shared generation or Local fragment publication at completion. |
| Remaining Tile operations | 11 | 10 | 1 | Show generation, raw-bit index and CELL rearrangement, four-GPR predicate materialization, address generation, and Local/Shared movement. Keep padding, definedness and writeback visible. |
| **New pages** | **110** | **108** | **2** | |

- Scalar representatives show [ACRE](scalar/sys/ACRE.md),
  [BSE](scalar/sys/BSE.md), and [SYNC.CORE](scalar/sys/SYNC.CORE.md).
- Block representatives show [BSTART.ICALL](block/execution/BSTART.ICALL.md),
  [BSTART.TIMG2COL](block/execution/BSTART.TIMG2COL.md),
  [FRET.RA](block/lifecycle/FRET.RA.md), [HL.QPOP](block/lifecycle/HL.QPOP.md),
  and [MCOPY](block/lifecycle/MCOPY.md).
- Tile representatives show [TCI](tile/irregular-and-complex/initialization/TCI.md),
  [TSCATTER](tile/irregular-and-complex/layout/TSCATTER.md),
  [TPERMUTE](tile/layout-and-rearrangement/layout/TPERMUTE.md),
  [TPACK](tile/layout-and-rearrangement/layout/TPACK.md),
  [TMOV](tile/layout-and-rearrangement/layout/TMOV.md), and
  [TLEA](tile/tile-scalar-and-immediate/arithmetic/TLEA.md).

## Repository dispositions

- **ACRE recovery.** The accepted ordering validates the complete saved
  context before committing SYS, then restores and consumes it after
  successful commit. On a same-ring failed commit, pinned trap entry
  overwrites the extended context registers and ACRE restores only the
  internal record. A saved TPC of `0x240`, a faulting SYS TPC of `0x180`,
  and an odd continuation of `0x181` distinguish the images. The existing
  witness checks the internal record. The Reader is DRAFT and records
  both the complete-image rule and the register-bank discrepancy.
  [ACRE contract](../asl/scalar/sys/ACRE.asl#L3),
  [failure witness](../tests/asl/scalar/sys/ACRE/scalar-fault-acre-commit-001.asl),
  [Reader findings](scalar/sys/ACRE.md#internal-reconciliation)
- **TMOV ordinary Shared extraction.** The accepted command governs
  defined valid data and waits for whole-parent publication. Pinned
  whole-parent extraction traverses the physical rectangle, including a
  deterministic fallback on undefined input lanes. The per-PE subview
  path sets the aggregate definedness bit only for `PE_MASK=1111`, even
  when a selected PE's valid coordinates were all copied. The Reader
  shows the defined valid dataflow and records both model details as
  DRAFT. The explicit ND-to-CUBE form separately fixes its raw-zero
  undefined physical tail in the contract.
  [TMOV command owner](../asl/block/execution/BSTART.TMOV.asl),
  [extraction model](../asl/tile/model/memory/shared-movement-values.asl),
  [Reader findings](tile/layout-and-rearrangement/layout/TMOV.md#internal-reconciliation)
- **Return address.** Standard/Floating BSTART RET and FRET.RA snapshot
  the retained architectural return address at the specified boundary.
  SETRET and call entry also write the R10 operand. The architecture
  state lists `ReturnAddress` and the GPR file separately. The encoded
  FRET.RA witness exercises the saved target and restores R10 from a
  different value.
  [Architecture state](../asl/arch/programming-model/execution-context.asl),
  [SETRET publication](../asl/scalar/model/bru/semantics.asl#L80),
  [FRET.RA witness](../tests/asl/block/lifecycle/FRET.RA/block-exec-fret-ra-target-001.asl)
- **Dimension reduction.** B.CATR DR applies to operation-defined dimension
  reduction within VEC, SFU or TLSU. The current BSTART.GMOV uses a
  Standard BARG with a TileMemory descriptor. Its pinned commit rejects
  DR in Standard kind. No GMOV dimension-reduction form is assigned.
  [B.CATR](../asl/block/attributes/B.CATR.asl#L3),
  [commit gate](../asl/block/model/commit/validation.asl#L15),
  [GMOV start](block/execution/BSTART.GMOV.md)

The earlier cases stay with their owner pages and chapter reports.
[Scalar ALU](STAGE_2_SCALAR_ALU.md), [Scalar BRU/FSU/AGU/AMO](STAGE_2_SCALAR_CHAPTERS.md),
[Block header and ranges](STAGE_2_BLOCK_HEADER_RANGES.md),
[Tile arithmetic and conversion](STAGE_2_TILE_ARITHMETIC_CONVERSION.md),
[Tile reduction and broadcast](STAGE_2_TILE_REDUCTION_BROADCAST.md),
[Tile memory](STAGE_2_TILE_MEMORY.md), [Tile Cube](STAGE_2_TILE_CUBE.md).

## Stage 2 verification

- `python3 reader-asl/inventory.py --check` checks the one-to-one source
  and catalog inventory, including accepted aliases and scoped carriers.
- `python3 reader-asl/check_samples.py --stage-2-full` checks exact
  mnemonic coverage, page sections, bound names, encoded field usage,
  shared helper spelling, source links and TEPL selector fields. The
  existing chapter checks also exercise family-specific effects.
- The remaining Block comparison checked 41 fixed selectors plus their
  BARG kind and descriptor class against the pinned generator. The SYS
  reference points checked request routing, TLB operand boundaries and
  fence masks. The remaining Tile comparison checked each page's selector,
  binding and publication.
- The non-executable Reader checks and source review are Stage 2 authoring
  evidence. Stage 3 independent semantic verification follows a separate
  review. No ASLRef execution was performed for Stage 2.
