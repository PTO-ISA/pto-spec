# PTO Reader ASL · Stage 1 review

**Non-normative Reader Pseudocode · Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`.**

The representative set covers 28 of the 663 active mnemonics. Each page
contains Decode, Operation and internal source reconciliation. The
[registry v0.2.0](SHARED_PRIMITIVES.md) freezes the vocabulary exercised by
these samples. Family authoring awaits Stage 1 review.

| Surface | Active | Sample pages | RECONCILED | BLOCKED | Outstanding without a sample |
| --- | ---: | ---: | ---: | ---: | ---: |
| Scalar | 468 | 16 | 16 | 0 | 452 |
| Block | 76 | 4 | 4 | 0 | 72 |
| Tile | 119 | 8 | 1 | 7 | 111 |
| **Total** | **663** | **28** | **21** | **7** | **635** |

There are zero DRAFT pages. RECONCILED records the Stage 1 source
comparison. Independent review and full Reader lint remain Stage 3 work.
The [inventory](inventory.tsv) retains its Stage 0 finding column for
historical reference. The status in each sample front matter records the
Stage 1 disposition.

## Sample pages

| Pattern | Samples |
| --- | --- |
| Scalar integer and shift | [ADD](scalar/alu/ADD.md), [ADDW](scalar/alu/ADDW.md), [SLL](scalar/alu/SLL.md) |
| Scalar compare and transfer | [CMP.EQ](scalar/bru/CMP.EQ.md), [SETC.EQ](scalar/bru/SETC.EQ.md), [ADDTPC](scalar/bru/ADDTPC.md), [SETRET](scalar/bru/SETRET.md) |
| Scalar floating and conversion | [FABS](scalar/fsu/FABS.md), [FADD](scalar/fsu/FADD.md), [FCVT](scalar/fsu/FCVT.md) |
| Scalar GM and addressing | [LD](scalar/agu/LD.md), [SD](scalar/agu/SD.md), [HL.LDP](scalar/agu/HL.LDP.md), [HL.LDI.PO](scalar/agu/HL.LDI.PO.md) |
| Scalar atomic | [SWAPW](scalar/amo/SWAPW.md), [CASW](scalar/amo/CASW.md) |
| Block header and ranges | [B.DIM](block/attributes/B.DIM.md), [B.DATR](block/attributes/B.DATR.md), [BSTART.VEC](block/execution/BSTART.VEC.md), [B.SUBVIEW](block/operands/B.SUBVIEW.md) |
| Tile arithmetic and conversion | [TABS](tile/elementwise-tile-tile/logical/TABS.md), [TADD](tile/elementwise-tile-tile/arithmetic/TADD.md), [TCVT](tile/elementwise-tile-tile/format-conversion/TCVT.md) |
| Tile reduction and broadcast | [TROWMAX](tile/reduce-and-expand/row-reduction/TROWMAX.md), [TROWEXPAND](tile/reduce-and-expand/row-expansion/TROWEXPAND.md) |
| Tile memory | [TLOAD](tile/memory-and-data-movement/regular/TLOAD.md), [TSTORE](tile/memory-and-data-movement/regular/TSTORE.md) |
| CUBE | [TMATMUL](tile/matrix-and-matrix-vector/matrix-matrix/TMATMUL.md) |

## Patterns fixed by the samples

- Decode binds actual named fields, including split immediate fields and
  variants that supply a fixed value. Label the ordinary and scoped Scalar
  forms, then write one shared Operation. Use the family-specific
  `SrcRType` map. ALU and AGU use different encodings. The restricted BRU
  path gives 00 and 11 the same identity effect.
- Keep reads, operand transformation, arithmetic and publication visible.
  A fixed-width low-word operation shows its 32-bit truncation and
  extension. A pure sign-bit operation retains NaN payload bits. Numeric
  primitive calls name the format and rounding selection. Sticky flags
  publish at the actual Scalar or Tile boundary.
- Make effective address, byte width, first-fault boundary and writeback
  explicit. A pair preflights both addresses before either read. A
  post-indexed load accesses the original base and publishes the updated
  base after the data result. A CAS mismatch still returns the old value
  and records its atomic event. Packed nibble insertion preserves the
  other nibble without a separate load event.
- Block samples show the state update of the command itself. BSTART.VEC uses
  the predecessor-selected continuation before installing the new
  descriptor, B.DATR latches the union and controls, and a discarded
  B.SUBVIEW range group retires without reading its register. A Tile
  computation runs at block completion.
- Tile samples distinguish PE participation from the coordinate mask,
  selected operation type from backing format, and logical coordinates
  from physical layout. Inactive sources are visited only when the
  instruction's policy permits. A shared step can implement format-specific
  math and flags. Operation shows the traversal, source mapping, primary
  computation and selected destination. Whole-result publication differs
  from first-fault TLSU progress and from admitted atomic TSTORE service.
- CUBE shows the M/N/K dataflow, Shared A/B coordinate transforms and
  per-PE M slice. FPATR quantization/activation is one typed numeric step
  per output. Row and group folds run on final D, and their results publish
  together. Raw CCTRL outputs use the accumulator format and bypass those
  steps.

## Blocked forms

The pages show their agreeing cases so the dataflow can still be reviewed.
The omitted or disputed forms keep their source differences in the
internal reconciliation.

| Finding | Mnemonics | Disputed behavior |
| --- | --- | --- |
| TILE-LB0-PRESENCE | TABS, TADD, TCVT, TROWMAX, TROWEXPAND | Mnemonic contracts require LB0. The shared dimension NDF makes absence an effective one and limits presence to bookkeeping. These executable schemas use a nonzero effective value and lack the mnemonic-specific presence guard. [Dimension NDF](../asl/block/model/schema/dimensions.asl), [closed unary/binary schema](../asl/block/model/dispatch/tile-schema.asl), [reduction schema](../asl/block/model/dispatch/reduction-schema.asl), [expansion schema](../asl/block/model/dispatch/expansion-schema.asl) |
| TADD-FP-FORMATS | TADD | TF32, HF32, E4M3 and E5M2 are accepted by the owner but reach a narrower executable floating profile assertion. [Tile numeric step](../asl/tile/model/execution/elementwise.asl), [Scalar FP assertion](../asl/scalar/model/fsu/scalar-fp.asl) |
| TCVT-DEFAULT-ROUNDING | TCVT | Default selection consults the backing type while conversion interprets the source using the BSTART operation type. [Rounding resolver](../asl/block/model/dispatch/numeric-control.asl), [conversion value](../asl/tile/model/numeric/formats.asl) |
| TCVT-CUBE-LB2 | TCVT | CUBE NORM requires absent LB2 in the accepted clause. The executable schema accepts effective one, as supplied both by reset and by an explicit write of one. [Owner](../asl/tile/elementwise-tile-tile/format-conversion/TCVT.asl), [closed schema](../asl/block/model/dispatch/tcvt-schema.asl) |
| TCVT-ORDINARY-LB2 and TROWMAX-ROWMAJOR-LB2 | TCVT, TROWMAX | Claimed physical Col defaults to ValidCol. Ordinary TCVT and RowMajor reduction source-shape checks compare the descriptor against stored LB2, which resets to one. A wide source distinguishes the paths. [TCVT schema](../asl/block/model/dispatch/tcvt-schema.asl), [reduction shape check](../asl/block/model/dispatch/comparison-schema.asl) |
| TLOAD-SHARED-COL | TLOAD | With LB2 omitted, the ordinary Shared path receives stored Col=1 rather than the owner's Col=ValidCol. [Shared TLOAD path](../asl/block/model/dispatch/shared-tlsu.asl) |
| TSTORE-LOCAL-SHAPE | TSTORE | The ordinary Local owner describes checking the resolved shape against the source and the omission default of one. Generated legality checks the descriptor and backing-type support, TSTORE traverses the retained descriptor rectangle, and omitted pitch derives from ValidCol. [Owner](../asl/tile/memory-and-data-movement/regular/TSTORE.asl), [operand binding](../asl/block/model/dispatch/tile-instruction-operands.asl), [Local legality](../asl/tile/model/legality/memory-schema.asl), [Local traversal](../asl/tile/model/memory/load-store.asl) |

The new dimension findings are static source comparisons. Witness cases
for later review include omitted LB0 with a 1-column descriptor, omitted
LB2 with ValidCol=4 and physical Col=4, and a Local TSTORE whose retained
source rectangle differs from the B.DIM rectangle. They were not executed
as ASLRef cases.

## Repository dispositions for architecture review

The current remote main tip still matches the Stage 1 baseline. The table
records repository conclusions and the operator’s Stage 1 decision
separately from executable conformance.
The seven Stage 1 page statuses above record the original source review.

| Review question | Disposition from the pinned repository |
| --- | --- |
| 1. Omitted LB0 for TABS, TADD, TCVT, TROWMAX and TROWEXPAND | **Settled.** Omission supplies effective ValidCol=1. Explicit zero remains a checked value. The shared NDF and execution schemas consume effective values, and the TABS/TADD AVS fixtures explicitly execute with all dimensions omitted. [Dimension rule](../asl/block/model/schema/dimensions.asl), [TABS AVS](../tests/asl/tile/elementwise-tile-tile/logical/TABS/tile-exec-tabs-defaults-001.asl), [TADD AVS](../tests/asl/tile/elementwise-tile-tile/arithmetic/TADD/tile-exec-tadd-dim-defaults-001.asl) |
| 2. Omitted physical Col for ordinary TCVT, RowMajor TROWMAX and ordinary Shared TLOAD | **Settled by the mnemonic contracts.** Col defaults to ValidCol. Commit `2486822ee7` restored the omission fallback in the shared physical-column resolver. The three closed execution checks still use stored LB2 directly. Track the per-path divergence. [TCVT owner](../asl/tile/elementwise-tile-tile/format-conversion/TCVT.asl), [TROWMAX owner](../asl/tile/reduce-and-expand/row-reduction/TROWMAX.asl), [TLOAD owner](../asl/block/execution/BSTART.TLOAD.asl), [physical-column resolver](../asl/block/model/dispatch/destination-shape.asl#L39) |
| 3. Explicit LB2=1 in CUBE NORM TCVT | **Settled by the targeted dimension amendment.** Omission and explicit one pass the LB2 check. Other effective values reject. Commit `fbdfc56be` changed the CUBE schema to an effective-value comparison and replaced the AVS rejection input 1 with 2 in the same change. The mnemonic NDF retains its earlier omission-only wording. [CUBE schema](../asl/block/model/dispatch/tcvt-schema.asl#L80), [updated AVS](../tests/asl/tile/elementwise-tile-tile/format-conversion/TCVT/tile-fault-tcvt-cube-lb2-001.asl#L19) |
| 4. Ordinary Local TSTORE when the requested valid rectangle is strictly smaller than the Local source | **Confirmed by the operator, 4A.** Ordinary Local TSTORE writes the selected elements of the top-left `ValidRow × ValidCol` rectangle requested by `B.DIM` when that rectangle fits the bound source Tile. A 1×2 request on a 2×4 source with explicit Col=4 writes the first two elements of row zero. The baseline loop instead traverses the whole source valid rectangle. The existing stride AVS uses matching rectangles, so it does not distinguish the two behaviors. [Command owner](../asl/block/execution/BSTART.TSTORE.asl), [Local store loop](../asl/tile/model/memory/load-store.asl#L263), [Local macro](../asl/arch/overview/instruction-classification.asl#L233), [stride AVS](../tests/asl/block/execution/BSTART.TSTORE/block-exec-bstart-tstore-stride-001.asl) |
| 5. Omitted LB2 for ordinary Local TSTORE | **Settled by the TSTORE contracts.** The effective Col is one. Commit `3d454919f` explicitly corrected both owning records to this value. A larger ValidCol fails the accepted shape rule. The current generic Local decoder can instead derive pitch from ValidCol, and does not enforce all of the stated shape checks. [TSTORE owner](../asl/tile/memory-and-data-movement/regular/TSTORE.asl), [BSTART owner](../asl/block/execution/BSTART.TSTORE.asl), [Local pitch](../asl/block/model/dispatch/tile-instruction-operands.asl#L94) |
| 6. Default TCVT rounding under an equal-width carrier reinterpretation | **Settled by the TCVT type and rounding contract.** Select RTZ for floating operation type to integer operation type, and RNE for other conversions needing rounding. A U32 carrier viewed as FP32 holding 1.75 converts to S32 value 1 under the default. The executable resolver still consults the backing type and would select RNE for that example. [Type and rounding contract](../asl/tile/elementwise-tile-tile/format-conversion/TCVT.asl), [resolver](../asl/block/model/dispatch/numeric-control.asl) |
| 7. Accepted floating formats for TADD | **Settled by the TADD contract and type legality.** TF32, HF32, E4M3 and E5M2 are admitted. The executable active-element arithmetic path has a narrower assertion. Keep the accepted format set and record the mismatch in arithmetic coverage. [TADD owner](../asl/tile/elementwise-tile-tile/arithmetic/TADD.asl), [admitted type predicate](../asl/tile/model/legality/dtype-layout.asl#L146), [profile assertion](../asl/scalar/model/fsu/scalar-fp.asl#L378) |

## Verification

- [Stage 1 checker](check_samples.py) passed the 28-page inventory,
  front matter, section/fence shape, canonical field references, known
  helper calls, source links and selected form mappings. It also ran
  14 small Python ADD, ADDW and SLL reference points, including selector
  ordering, word and XLEN wrap, signed minimum and boundary shifts.
- `python3 reader-asl/inventory.py --check` reproduced the Stage 0
  snapshot. `python3 scripts/project_asl_catalogs.py --check` confirmed
  the model owner's projections at the same baseline.
- The source comparison followed decoded cases and side-effect order for
  the samples, including the specialized Tile completion paths. The
  checks establish neither ASL1 parsing nor executable equivalence.
