# PTO Reader ASL · Stage 3 verification

**Non-normative Reader Pseudocode**

The accepted instruction owners, concrete decode and execution paths,
and existing AVS evidence were read at repository commit
`da417d26816aaeaf859e68fa0df68ef1a43fefcb`. The input comprises the 663
Stage 2 pages, their inventory, and Shared Primitive Registry v0.13.0.
The chapter evidence describes the source comparisons and identifies
where existing tests cover the observed behavior.
[Stage 2 coverage](STAGE_2.md) · [Inventory](inventory.tsv) ·
[Shared primitives](SHARED_PRIMITIVES.md)

## Verification method

The independent GPT-6.2 Sol Medium reviewer worked through the chapters
in sequence. The review compared each Reader Decode with the concrete
field bindings, selector domains and encoding forms. It traced the
Operation to the owning clauses and the executed value and publication
paths. The chapter notes identify relevant widths, signedness, ordering
and numeric or memory corner cases, and check that the shared primitives
leave the core operation visible. Focused examples distinguish the
competing outcomes when source readings diverge.

The static checker verifies the one-to-one inventory, required sections,
links, encoded field coverage, local name binding, and TEPL and scoped
selector forms through the existing Stage 2 checker. It adds checks for
matching delimiters, statement block shape and registered helper
arities. With `--require-review` it checks that every mnemonic appears
once in the independent chapter evidence and that each chapter's recorded
SHA-256 digest still matches the exact Reader pages it reviewed. Dedicated name and arity
checks complement the independent review of helper meaning. Binding
and statement structure checks use textual heuristics. ASLRef execution
and end-to-end equivalence were outside this review.

Run the checks from the repository root.

```sh
python3 reader-asl/inventory.py --check
python3 reader-asl/check_stage3.py --require-review
python3 reader-asl/check_samples.py --stage-2-full --scalar-alu --scalar-chapters \
  --block-header-ranges --tile-arithmetic-conversion --tile-reduction-broadcast \
  --tile-memory --tile-cube
```

The original independent review used digest
`9985fa64b95602a8d423188dea54c7a5ffe51546e5c712489ac83bc87a7208dc`
for its 668-page baseline. Its chapter files are byte-preserved under
`review/stage3/`; `review/original-*-lineage.tsv` records their exact
SHA-256 identities and page-body lineage. The final 663-page corpus contains
1,826 ASL fragments and 3,491 registered calls and has
source digest
`f0dafb2c633f05a16dd7bd6015bd6f6969db283e4c0a5d5b046e25a177e88c9c`.
The per-chapter records under `review/delta/` distinguish unchanged bodies,
changed bodies, retired mnemonics, and additions. A PENDING record would not
constitute independent review; every current record is CONFIRMED.
[Stage 3 checker](check_stage3.py) · [Reference cases](check_samples.py)

## Chapter coverage

| Chapter | Active owners | Independently reviewed | Evidence |
| --- | ---: | ---: | --- |
| Scalar ALU | 107 | 107 | [ALU](review/stage3/scalar-alu.md) |
| Scalar BRU | 56 | 56 | [Archived original BRU review](review/stage3/scalar-bru.md.txt) |
| Scalar FSU | 29 | 29 | [Archived original FSU review](review/stage3/scalar-fsu.md.txt) |
| Scalar AGU | 183 | 183 | [AGU](review/stage3/scalar-agu.md) |
| Scalar AMO | 59 | 59 | [AMO](review/stage3/scalar-amo.md) |
| Scalar SYS | 34 | 34 | [SYS](review/stage3/scalar-sys.md) |
| Block | 76 | 76 | [Block](review/stage3/block.md) |
| Tile arithmetic and conversion | 40 | 40 | [Arithmetic and conversion](review/stage3/tile-arithmetic-conversion.md) |
| Tile reduction and broadcast | 29 | 29 | [Reduction and broadcast](review/stage3/tile-reduction-broadcast.md) |
| Tile memory | 27 | 27 | [Memory](review/stage3/tile-memory.md) |
| Tile Cube | 12 | 12 | [Cube](review/stage3/tile-cube.md) |
| Other Tile instructions | 11 | 11 | [Other Tile instructions](review/stage3/tile-remaining.md) |
| **Total** | **663** | **663** | |

The 663 input pages carry Stage 2 authoring labels of 581 RECONCILED,
82 DRAFT, and zero BLOCKED. Findings below are recorded separately
for review.

## Source reconciliation

At the time of the original review, the Reader worktree and local
`origin/main` reference both pointed to
`da417d26816aaeaf859e68fa0df68ef1a43fefcb`. The separate local
`main` checkout was 24 commits older. This pass used the accepted
ASL and execution paths at the Reader baseline.

| Findings | Disposition and Reader result |
| --- | --- |
| ALU-03 | **Established.** The exact C.MOVI form excludes destination 10 and the narrow C.SETRET form owns it. Reconciliation now explains the additional retained return address write. [Reader](scalar/alu/C.MOVI.md), [form overlap](../asl/scalar/model/dispatch/top-level.asl) |
| BRU-03 | **Established.** The encoded Reg5 roles permit relative queue operands where admitted. The existing instructions already show the Reg5 accesses. [Reg5 definitions](../asl/scalar/model/types/operands.asl) |
| BRU-05, AGU-02 | **Established.** Successful decode can enter the body before a later failed check. Failure still prevents the instruction-specific effects and ordinary retirement. This boundary is now explicit in the shared Reader contract. [Scalar body-entry clause](../asl/scalar/model/dispatch/top-level.asl#L26), [registry](SHARED_PRIMITIVES.md#values-and-execution-boundaries) |
| FSU-01 | **Established.** FCVTA Decode now names RNA as nearest with ties away from zero. [Reader](scalar/fsu/FCVTA.md), [rounding implementation](../asl/scalar/model/fsu/arithmetic.asl#L85) |
| AGU-03 | **Established.** All 19 paired load Operations now use the existing split read/event helpers. Both probes precede both samples, followed by ordered events and destination writes. The chapter checker guards this sequence. [Reader example](scalar/agu/HL.LDP.md), [pair dispatch](../asl/scalar/model/dispatch/agu.asl#L100) |
| AGU-04 | **Established.** The common memory contract now distinguishes the saved restart TPC from the live handler TPC and identifies the saved outer TPC for a scoped form. [Registry](SHARED_PRIMITIVES.md#global-memory), [trap entry](../asl/arch/memory-model/fault-precision.asl#L121) |
| SYS-03 | **Established.** BWE publishes a nonblocking Scalar request. HSCB tracks message availability in the enabled platform worker separately. [Reader](scalar/sys/BWE.md), [HSCB clause](../asl/arch/state/hscb-dispatch.asl#L3) |
| BLOCK-04, BLOCK-05 | **Established.** BSTART.VEC checks next-PC alignment before predecessor completion. Both SYS start forms expose the published zero BPCN and false TAKEN after the independent next-PC check. [VEC Reader](block/execution/BSTART.VEC.md), [SYS Reader](block/execution/BSTART.SYS.md), [start checks](../asl/block/model/dispatch/start.asl#L67), [SYS initialization](../asl/block/model/lifecycle/begin.asl#L16) |
| TME-07 | **Established in the executable model.** EndAtomic records the explicit event value and whether a store occurred. On CAS mismatch Scalar supplies the replacement and MGATHER_CAS supplies the old sample. [Registry](SHARED_PRIMITIVES.md#global-memory), [Scalar CAS](../asl/scalar/model/amo/semantics.asl#L207), [indexed CAS](../asl/tile/model/memory/gm-atom-red.asl#L359) |
| TCU-05, TRM-04 | **Established.** Six TMATMUL forms and TMOV now show successful Shared binding completion using one primitive. The zero-row matrix path has no Local write. A nonempty TMOV Shared mask excluding this PE completes the installed binding without a transfer. [Matrix Reader](tile/matrix-and-matrix-vector/matrix-matrix/TMATMUL.md), [TMOV Reader](tile/layout-and-rearrangement/layout/TMOV.md), [Shared completion primitive](SHARED_PRIMITIVES.md#block-state-and-tile-views) |
| TRM-02 | **Established.** CUBE TCI requires Start and packed Step2D. Decode identifies the baseline zero fields and the separate GPR ExecutionMask stream. Missing B.IOR defaults apply to RowMajor. [Reader](tile/irregular-and-complex/initialization/TCI.md), [TCI clause](../asl/tile/irregular-and-complex/initialization/TCI.asl#L3), [binding schema](../asl/block/model/dispatch/scalar-schema.asl#L453) |
| TRM-03 | **Established.** The accepted dimension clause and closed TGPR2T schema require effective LB2=1. The current metadata retains an older absence rule. The Reader now admits omission and explicit one. [Reader](tile/layout-and-rearrangement/layout/TGPR2T.md), [dimension clause](../asl/block/model/schema/dimensions.asl#L2), [TGPR2T schema](../asl/block/model/dispatch/tgpr2t-schema.asl#L2) |

### Confirmed TMOV decisions

The user confirmed 1B and 2A for ordinary NORM Shared-to-Local TMOV
(TRM-01). The Reader uses the shared payload copy and derives the
aggregate bit before publishing the Local destination.
[TMOV Operation](tile/layout-and-rearrangement/layout/TMOV.md#operation)

1. **1B · Physical tail.** Copy the source parent's or subview's
   defined padding as raw bits and preserve each slot's definedness.
   A defined padding slot retains its value and an undefined slot stays
   undefined. The owning raw-copy path reads payload and definedness
   directly, while the separate ND-to-CUBE path retains its raw-zero,
   undefined-tail contract. [Ordinary extraction](../asl/tile/layout-and-rearrangement/layout/TMOV.asl#L215),
   [undefined Shared reads](../asl/tile/model/state/shared-registers.asl#L148)
2. **2A · Subview result validity.** A participating PE's Local
   result is fully defined when all elements of its own valid rectangle
   are defined. With mask 1000 and a fully defined selected subview,
   the owning model publishes aggregate definedness for that PE.
   [Subview extraction](../asl/tile/layout-and-rearrangement/layout/TMOV.asl#L251),
   [common valid-region definition](../asl/tile/model/definedness/elements.asl#L420)

The landed formal owners and Reader agree on the confirmed ordinary Shared
extraction decisions. Independent content-delta review and formal provenance
reconciliation are complete. The final corpus uses registry v0.13.0 and digest
`f0dafb2c633f05a16dd7bd6015bd6f6969db283e4c0a5d5b046e25a177e88c9c`.
The static check passed 663 pages, 1,826 fragments and 3,491 shared
calls. The 34 integer and bitwise reference cases passed.

## Original review findings

The entries below record the independent findings against the original
review digest. The linked chapter reports retain the compared sources
and the discriminating cases.

### Scalar

| Findings | Scope | Question for review |
| --- | --- | --- |
| ALU-03 | C.MOVI and C.SETRET | Reconcile the C.MOVI destination range with its own exclusion of code 10. At TPC 0x100, raw 0x5416 takes the C.SETRET path and updates the retained return address as well as GPR10. [Evidence](review/stage3/scalar-alu.md#findings-and-prior-dispositions) |
| BRU-03 | 53 BRU owners | Reconcile “absolute GPR” source and destination descriptions with legal relative T/U selectors. The existing comparison and condition setter cases distinguish the queue operands and push. [Archived evidence](review/stage3/scalar-bru.md.txt) |
| BRU-05, AGU-02 | 26 SETC condition forms and four long prefetch forms | Specify which effects the failure clauses exclude when common decoded entry can already have changed the active block to body mode. [Archived BRU evidence](review/stage3/scalar-bru.md.txt), [AGU evidence](review/stage3/scalar-agu.md#findings-and-prior-dispositions) |
| FSU-01 | FCVTA | Clarify whether “round-away” denotes nearest with ties away, as in the owner function, execution and Reader. FP64 +1.25 and +1.5 to S32 distinguish the interpretations. [Archived evidence](review/stage3/scalar-fsu.md.txt) |
| AGU-04 | 177 Scalar data-access mnemonics | Distinguish the saved restart PC from the live TPC after trap vector entry in the exception descriptions. [Evidence](review/stage3/scalar-agu.md#findings-and-prior-dispositions) |
| SYS-03 | BWE | Clarify the scope of the no-asleep-state wording relative to HSCB worker wait state. The Reader and executable both retire the instruction and update the enabled platform worker's wait flag based on queued-message availability. [Evidence](review/stage3/scalar-sys.md#findings-and-prior-dispositions) |

The review confirmed three earlier behavior gaps. The pinned execution
of C.CMP.EQI and C.CMP.NEI omits the readiness check for implicit T#1.
SC.B/H/W/D use SrcR as the execution address, while the obligation
record captures SrcL.
ACRE's failed same-ring commit restores the internal saved context
record while leaving the extended saved register bank overwritten by
trap entry. The chapter reports also record the known paired-load
sampling/event abstraction and earlier owner wording differences.
[Archived compressed-comparison review](review/stage3/scalar-bru.md.txt) ·
[SC bookkeeping](review/stage3/scalar-amo.md#findings-and-prior-dispositions) ·
[ACRE](review/stage3/scalar-sys.md#findings-and-prior-dispositions) ·
[Paired loads](review/stage3/scalar-agu.md#findings-and-prior-dispositions)

### Block

| Findings | Scope | Question for review |
| --- | --- | --- |
| BLOCK-04 | BSTART.VEC | The Reader alias reaches predecessor commit before an alignment check on the direct encoded entry with odd TPC. The model checks the odd next address first. Confirm whether the Reader must expose this boundary identically to the carrier and SFU alias. Normal fetch rejects the odd TPC earlier. [Evidence](review/stage3/block.md#findings-and-prior-dispositions) |
| BLOCK-05 | BSTART.SYS, C.BSTART.SYS | The initializer receives the next PC and a true taken argument. In System kind it publishes BPCN zero and TAKEN false. Decide where the Reader should make that override visible. [Evidence](review/stage3/block.md#findings-and-prior-dispositions) |

BLOCK-01 through BLOCK-03 confirm the previously tracked binder gaps.
The model can accept a zero-participation B.IOT between TGPR2T B.IOR
records before a participating destination, omits the physical
adjacency check for the Local CUBE GPR-mask stream, and can append a
fifth effective B.IOT before completion. The report includes the
relevant source and discriminating setups.
[Block binder evidence](review/stage3/block.md#findings-and-prior-dispositions)

### Tile

- **TAC-01–08 · Arithmetic and conversion.** The review confirmed the
  existing differences in omitted dimension defaults, backing versus
  operation types, dropped sticky flags, floor versus truncated
  remainder, inactive integer zero-divisors, and mixed EXPDIF status.
  It traced the previously confirmed reduced-format and TCVT type
  domains, rounding defaults, and GPR predicate geometry to their
  specific source and executable paths.
  [Arithmetic and conversion evidence](review/stage3/tile-arithmetic-conversion.md#findings-and-prior-dispositions)
- **TRB-01–06 · Reduction and broadcast.** The review confirmed
  differences around the reduced-format arithmetic domains, omitted
  LB2, all-NaN ARG indices, and mixed EXPDIF status. The TEXPANDS
  bit-carrier copy follows the earlier decision and agrees with
  the prepared executable path.
  [Reduction and broadcast evidence](review/stage3/tile-reduction-broadcast.md#findings-and-prior-dispositions)
- **TME-01–06 · Tile memory.** Prior source differences cover
  indexed signed ranges, omitted Col, independent masks, ordinary
  load/store defaults, GMOV peer binding and the typed update
  carrier for MIN, MAX, INC and DEC. The report records the
  established decisions and their executable counterparts.
  [Tile memory evidence](review/stage3/tile-memory.md#findings-and-prior-dispositions)
- **TME-07 · EndAtomic event value.** The registry's “proposed value”
  wording needs to express the event payload selected by each family.
  The Scalar CAS path can record the unapplied replacement on mismatch.
  The MGATHER_CAS Reader and executable use the old carrier with the
  write-performed flag clear. The indexed witness does not assert the
  mismatching event's value field.
  [EndAtomic evidence](review/stage3/tile-memory.md#findings-and-prior-dispositions)
- **TCU-01–04 · Cube arithmetic.** The review traced the earlier
  choices for FP32 contraction, MX scaling, C/D selector distinctness
  and CScale, and the final quantization controls. The pinned
  contraction still has format, special-value and signed packed
  integer gaps. The chapter gives example input and output carriers.
  [Cube arithmetic evidence](review/stage3/tile-cube.md#findings-and-prior-dispositions)
- **TCU-05 · Six TMATMUL forms.** The Reader's zero-row return omits
  Shared source consumption and last-use finalization. In the
  group_M=65 witness, PE3 has zero Local rows and can still retire a
  reused Shared source when the other PEs finish. The witness checks
  that Local state is unchanged and the Shared payload becomes non-live.
  [Cube writeback evidence](review/stage3/tile-cube.md#findings-and-prior-dispositions)
- **TRM-01, TRM-04, TRM-05 · TMOV, TGATHER and TSCATTER.** TMOV's
  physical extraction, per-PE definedness and completion findings are
  resolved by the owning raw-copy and Shared TLSU paths together with the
  confirmed 1B/2A decisions. TGATHER and TSCATTER
  move raw carriers, including noncanonical numeric encodings, subject to
  the index and definedness checks. [Remaining Tile evidence](review/stage3/tile-remaining.md#findings-and-prior-dispositions)
- **TRM-02 · TCI.** The Reader uses the missing-B.IOR fallback for both
  paths. The participating CUBE route requires a three-source
  B.IOR with StartGPR and Step2DGPR, a zero third source and a zero
  destination. The missing-record fallback applies to RowMajor.
  [TCI evidence](review/stage3/tile-remaining.md#findings-and-prior-dispositions)
- **TRM-03 · TGPR2T.** The Reader and owner metadata say LB2 is
  absent. The closed accepted schema and executable check test
  effective LB2=1. Compare otherwise identical legal bundles
  with omitted LB2 and an explicit LB2 of one.
  [TGPR2T evidence](review/stage3/tile-remaining.md#findings-and-prior-dispositions)
- **TRM-04 · TMOV.** Shared TLSU consumes the installed binding at the
  shared generation boundary for a nonparticipant PE under a nonempty
  mask, without a transfer. An entirely zero bundle mask has no effect.
  [TMOV completion evidence](review/stage3/tile-remaining.md#findings-and-prior-dispositions)


## Tile follow-up review

The original report named two branch-local follow-up objects that are absent
from the current repository graph. Those historical execution statements are
not current exact-commit evidence, and the original wording remains available
through the preserved review lineage. Final acceptance binds the reviewed
content through exact-input equivalence to the landed formal reconciliation
commit and its focused ASL results, including
the ordinary TMOV defined-padding command path and packed last-row coverage.

The operator confirmed the Atomic Local NORM Col default and the shared
floating modulo profile. The review checked the affected default, mask,
operation-type, transaction, and numeric-status paths against their
owners. It also confirmed that the CUBE reference rounds the product
and accumulation separately, applies scale before rounding, and
reserves RMode and Sat for final conversion. Each updated page records
its owner and source reconciliation.

The final Reader digest is
`f0dafb2c633f05a16dd7bd6015bd6f6969db283e4c0a5d5b046e25a177e88c9c`.
[Current status](status.tsv) · [Delivery report](STAGE_4.md)
