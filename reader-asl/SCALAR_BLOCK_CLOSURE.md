# PTO Reader ASL · Scalar and Block follow-up reconciliation

The reader corpus was authored at `da417d26816aaeaf859e68fa0df68ef1a43fefcb`.
The follow-up executable changes were developed on
`codex/reader-asl-scalar-block-closure`. The revisions and execution results
below are historical. A page's optional `reconciliation_commit` identifies
the source revision used for its current post-baseline disposition; it also
appears in [status.tsv](status.tsv).

Focused AVS used the pinned ASLRef revision
`5873cbb69312d92b4b97131cff840ec621b12ddf`.

## Compressed comparisons

Model commit `16e547753fcc0b1509b7b9619a4291579b969bf6` closes the
implicit T#1 readiness gap for C.CMP.EQI and C.CMP.NEI. The check uses
the existing implicit source legality point after successful decode
and body entry under `PTO-REQ-SCALAR-BODY-ENTRY-001`. Width, encoding,
comparison and queue writeback retain their existing definitions.
[Decision and baseline evidence](STAGE_2_SCALAR_CHAPTERS.md#confirmed-architecture-decision)

The two decoded fault cases, `PTO-AVS-SCALAR-C-CMP-EQI-READINESS-001`
and `PTO-AVS-SCALAR-C-CMP-NEI-READINESS-001`, failed at the rejection
assertion on the original model and passed after the fix. They assert the
fault type and the saved and live queue values, body state and PC
behavior. The focused page passed 11/11, also covering canonical decode
for both mnemonics, ready-source execution, boundary cases, the EQI
alias, the existing shift readiness case and the shared decoded-body
fault case. The test topology and independently reviewed bilingual guide
checks passed.
[C.CMP.EQI](scalar/bru/C.CMP.EQI.md), [C.CMP.NEI](scalar/bru/C.CMP.NEI.md)

## Block operand streams

Model commit `af25ac1e204b3e894ea35c485c4519deb10580a1` implements
`PTO-B-IOR-BINDING-001`, `PTO-B-IOT-STREAM-001` and the TGPR2T
closed-stream clause. A separated final Local CUBE GPR-mask B.IOR
raises BundleControl before binding. TGPR2T permits a zero-mask
B.IOT to retire between its B.IOR records. Before a participating
B.IOT binds the destination, the model rejects that separated pair.
A zero-only block can still complete. A fifth effective B.IOT in
an open stream raises TileLegality before append.
[Stage 2 decision](STAGE_2_BLOCK_HEADER_RANGES.md#confirmed-architecture-decision)

The three new negative cases reproduced the missing checks before
the fix. All 15 focused ASLRef points passed after it, including seven
new decoded cases. The companion positives cover adjacent TSELS and
TGPR2T inputs, zero-only completion and four effective bindings with
a zero-mask record. The existing regressions include indexed TLSU,
TIMG2COL, Local ParentRef and mixed GPR carriers. The bilingual guide
and AVS topology checks passed.
[B.IOR](block/operands/B.IOR.md), [B.IOT](block/operands/B.IOT.md)

## ACRE recovery

Model commit `c5742d1edd6111a18ebe7ab81ab7f1ea40b05f8f` closes
`PTO-ACRE-IMPLICIT-STOP-001` by preserving the prior same-ring trap
record and its exact ECSTATE and extended EBARG words on failed
validation or commit. The failing operation's diagnostics and vector
entry are retained. Missing-frame and cross-ring faults use normal
fault entry. A successful recovery consumes the old image after SYS
commit.
[ACRE](scalar/sys/ACRE.md)

Both same-ring regressions reproduced the EBARG.TPC overwrite on the
pre-fix model. All nine ACRE ASLRef points passed after repair. This
includes validation, missing-frame and cross-ring paths, both aliases,
reserved values, canonical decode and a successful retry after the
odd-continuation fault. The retry observes software-edited words and
consumes the original frame. The 32 AVS generator and 12 SYS Python
tests passed, along with the generated ASL and independently reviewed
bilingual documentation checks.

## Reader status at this follow-up

All 468 Scalar and 76 Block pages are RECONCILED. The Tile surface
has 42 RECONCILED and 77 DRAFT pages. The total is 591 RECONCILED,
77 DRAFT and zero BLOCKED. The model branch is at
`71161eb7cb22a1871f8930f92bb690fd4f43fa72` with refreshed layout-census and
development identity receipts.

At that follow-up, Reader validation covered all 663 pages and 1,836 fragments, including
3,496 registered calls and 187 shared anchors. The 34 integer and
bitwise reference points passed. The Reader source digest at that time was
`741c9446916e500142fb448a30f5afa6cdc0aa8ac04e7f5e97b3fcafec44b806`.
[Per-instruction status](status.tsv)

The combined 35-point ASLRef page passed with zero failures at
`b29d5c4821f936be3840b70435f92f7b467a77fb`, covering all three batches in one ASL
tree. The later development identity commit records that same source
tree digest.

The PR source checks passed across the initial run and the recertified
development identity check. The initial run passed ten source checks.
The final identity check passed after refreshing the source hash, with
the encoding fingerprint intact. The tooling run passed 907 of 908
tests. The only failed point required the locked NDF submodule in
the new worktree. It passed independently after the submodule was
initialized at `ed356980ce7ecb2e8482902988d5012fb54058b3`.
