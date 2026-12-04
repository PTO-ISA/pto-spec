# PTO Reader ASL · Stage 2 Tile arithmetic and conversion

**Non-normative Reader Pseudocode · Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`**

These VEC and SFU operations read corresponding active coordinates, apply
the selected operation type and publish their Tile or predicate result.
The batch adds 37 pages and reviews the Stage 1 TABS, TADD and TCVT examples.
TLEA belongs to address generation. TEXPANDS belongs to broadcast.

| Group | Active owners | Pages | RECONCILED | DRAFT | BLOCKED |
| --- | ---: | ---: | ---: | ---: | ---: |
| Tile–Tile elementwise and conversion | 26 | 26 | 14 | 12 | 0 |
| Tile–Scalar arithmetic and logical | 14 | 14 | 0 | 14 | 0 |
| **Batch** | **40** | **40** | **14** | **26** | **0** |

The Tile surface has 45 Reader pages for 119 active owners, including five
Stage 1 examples in the other chapters. The six pages previously blocked
in this batch now carry the confirmed Reader rules. Their DRAFT status
tracks divergences from the pinned executable model.

## Reviewed patterns

| Family | Examples and review points |
| --- | --- |
| Unary and logical | [TABS](tile/elementwise-tile-tile/logical/TABS.md), [TRELU](tile/elementwise-tile-tile/logical/TRELU.md), [TAND](tile/elementwise-tile-tile/logical/TAND.md), [TSHRS](tile/tile-scalar-and-immediate/logical/TSHRS.md). Preserve sign-bit operations, invalid NaN handling, PredicateCell byte carriers and the selected shift amount. |
| Binary, scalar and fused | [TADD](tile/elementwise-tile-tile/arithmetic/TADD.md), [TDIVS](tile/tile-scalar-and-immediate/arithmetic/TDIVS.md), [TFMA](tile/elementwise-tile-tile/arithmetic/TFMA.md). Show the width, per-PE scalar interpretation, distinct three-source FMA and active-lane flags. |
| Predicate compare and select | [TCMP](tile/elementwise-tile-tile/logical/TCMP.md), [TCMPS](tile/tile-scalar-and-immediate/logical/TCMPS.md), [TSEL](tile/elementwise-tile-tile/logical/TSEL.md), [TSELS](tile/tile-scalar-and-immediate/logical/TSELS.md). Bind the operation predicate separately from ExecutionMask. Preserve the three result or selector carriers, raw select values and per-coordinate merge. |
| Transcendental and conversion | [TEXP](tile/elementwise-tile-tile/transcendental/TEXP.md), [TEXPDIF](tile/elementwise-tile-tile/transcendental/TEXPDIF.md), [TCVT](tile/elementwise-tile-tile/format-conversion/TCVT.md). Apply the correct Scalar or Tile numeric profile, exact widening, operation-type rounding, packed logical subelements and grouped status publication. |

The [Shared Primitive Registry v0.6.1](SHARED_PRIMITIVES.md) defines the
resolved operand roles, predicate views and numeric primitives. The
explicit TileSFU selector preserves the Tile kernel where the same
floating operation also has a Scalar implementation.

## Repository dispositions

- **Dimension and geometry defaults are settled for the documented routes.**
  Omitted LB0/LB1 yield one where the shared effective-dimension rule
  applies. TEXPDIF retains its targeted explicit LB0 requirement in
  the closed schema and focused AVS. In the affected ordinary RowMajor
  Compare/Select, Tile–Scalar and TCVT paths, omitted LB2 means
  Col=ValidCol under the owning contracts. The pinned source check can
  instead compare physical Col against stored LB2=1. A source with
  Col=ValidCol=2 distinguishes them. CUBE retains its capacity-based or
  type-specific geometry under the selected schema.
  [Dimension rule](../asl/block/model/schema/dimensions.asl),
  [TEXPDIF guard](../asl/block/model/dispatch/tile-schema.asl#L278),
  [TEXPDIF schema AVS](../tests/asl/tile/elementwise-tile-tile/transcendental/TEXPDIF/tile-bound-texpdif-schema-faults-001.asl),
  [RowMajor source check](../asl/block/model/dispatch/comparison-schema.asl#L36),
  [destination shape](../asl/block/model/dispatch/destination-shape.asl)
- **Tile–Scalar validates the selected interpretation.** The shared
  source gate additionally checks the retained backing encoding on
  the pinned path, including raw bitwise operations. A TF32-tagged
  carrier with raw word `0x3f800001` is a valid U32 operation operand.
  The extra backing check rejects its low bits before the U32 read.
  [TANDS](tile/tile-scalar-and-immediate/logical/TANDS.md),
  [closed source gate](../asl/block/model/dispatch/tile-scalar-schema.asl#L91),
  [backing check](../asl/tile/model/legality/execution-mask-source-schema.asl#L63)
- **TCVT's earlier three differences have architectural dispositions.**
  Default RTZ depends on floating operation source type and integer
  destination type. A U32 backing carrying the FP32 encoding of 1.75
  must convert to S32 value 1 under default controls. The pinned
  backing-type resolver instead selects RNE and yields 2. CUBE NORM
  accepts either omitted LB2 or explicit LB2=1 after the targeted
  effective-dimension amendment. Ordinary omitted Col is ValidCol.
  [Stage 1 evidence](STAGE_1.md#repository-dispositions-for-architecture-review),
  [TCVT](tile/elementwise-tile-tile/format-conversion/TCVT.md)
- **The ordinary Tile–Tile wrapper drops the produced numeric flags.**
  The accepted sticky rule requires an OR of the produced flags on
  successful numeric execution. TMIN/TMAX explicitly report signaling
  NaN invalid. The current path calls the value-only wrapper, so an
  active FP32 signaling NaN can select the numeric TMAX operand without
  setting NV. The Reader retains the contracted flag publication. Tile–
  Scalar, unary, TFMA and TEXPDIF have their own flags paths.
  [Sticky status NDF](../asl/arch/state/numeric-status.asl#L2),
  [value-only wrapper](../asl/tile/model/execution/elementwise.asl#L329),
  [TMAX](tile/elementwise-tile-tile/arithmetic/TMAX.md)
- **TREM's floating quotient rounds down.** The accepted floor rule
  gives FP32 `-5 mod 3 = +1`. The pinned profile truncates and gives
  `-2`. TREMS delegates floating modulo to the pinned selected profile,
  which uses truncation. The two calls name these quotient rules
  explicitly. For integer TDIVS/TREMS, zero divisor with an all-inactive
  ExecutionMask is admitted and performs no arithmetic. The closed
  schema checks this correctly. The pinned prepared-value legality
  inverts that all-inactive check and rejects before publication.
  [TREM contract](../asl/tile/elementwise-tile-tile/transcendental/TREM.asl#L3),
  [floating modulo profile](../asl/tile/model/numeric/reference-conversion.asl#L238),
  [scalar schema](../asl/block/model/dispatch/tile-scalar-schema.asl#L155),
  [prepared-value gate](../asl/tile/model/legality/destination-value.asl#L128)
- **The mixed TEXPDIF pipeline has a settled status rule.** Exactly
  widen FP16/BF16 inputs, subtract in FP32, then apply FP32 EXP and OR
  both step flags. For the two pinned discriminator pairs the final
  encodings agree with the ordinary calculation. The ordinary EXP
  encoding is inexact and contributes NX. The pinned early return and
  value AVS select flags zero. The Reader uses the accepted pipeline.
  [TEXPDIF](tile/elementwise-tile-tile/transcendental/TEXPDIF.md),
  [mixed shortcut](../asl/tile/model/execution/expdif.asl#L46),
  [existing value and flag AVS](../tests/asl/tile/model/execution/expdif/tile-exec-texpdif-pipeline-001.asl)
- **The GPR predicate form extends beyond U8.** The targeted predicate
  carrier change admits S8, E4M3 and E5M2 alongside U8. All four use
  the width-based two-word CUBE form. The older U8-only owner wording
  predates the implemented change and its direct low/high AVS.
  [Predicate gate](../asl/tile/model/legality/predicate-carriers.asl#L25),
  [eight-bit AVS](../tests/asl/tile/model/execution/predicate-carriers/tile-exec-gpr-mask-eight-bit-001.asl)
- **TSUB has the exact twelve-type A9 domain.** The targeted b64
  amendment expanded the exact TSUB owner list from nine to twelve and
  aligned the shared ASL dispatch and focused FP64 point. The older
  broad TADD-family reference does not expand that named list.
  [TSUB](tile/elementwise-tile-tile/arithmetic/TSUB.md),
  [exact executable domain](../asl/tile/model/legality/dtype-layout.asl#L332),
  [TSUB boundary AVS](../tests/asl/tile/elementwise-tile-tile/arithmetic/TSUB/tile-bound-tsub-types-001.asl)

## Confirmed architecture decisions

| Pages | Confirmed rule | Pinned model difference |
| --- | --- | --- |
| [TADDS](tile/tile-scalar-and-immediate/arithmetic/TADDS.md), [TDIVS](tile/tile-scalar-and-immediate/arithmetic/TDIVS.md) | **1A.** TADDS uses the twelve-type A9 domain. TDIVS uses the ten-type A7 domain. Shared preflight rejects TF32, HF32, E4M3 and E5M2 for both, and S8/U8 for TDIVS. | Shared legality and both type-domain AVS accept all sixteen types. The narrow floating values reach the separate four-format arithmetic assertion. [TADDS AVS](../tests/asl/tile/tile-scalar-and-immediate/arithmetic/TADDS/tile-bound-tadds-type-domain-002.asl), [TDIVS AVS](../tests/asl/tile/tile-scalar-and-immediate/arithmetic/TDIVS/tile-bound-tdivs-type-domain-002.asl), [A9/A7 domains](../asl/tile/model/legality/dtype-layout.asl#L160) |
| [TADD](tile/elementwise-tile-tile/arithmetic/TADD.md), [TDIV](tile/elementwise-tile-tile/transcendental/TDIV.md), [TEXP](tile/elementwise-tile-tile/transcendental/TEXP.md) | **2A.** For TF32, HF32, E4M3 and E5M2, TADD and TDIV compute in the selected operation format and round the result once under RNE. TEXP uses the existing Tile finite EXP algorithm and encodes in the selected format under RNE. All three accumulate flags. E4M3 finite nonzero division by zero yields canonical quiet NaN with DZ. E4M3 finite overflow yields canonical quiet NaN with OF and NX. | Active ADD/DIV values reach a four-format assertion. TEXP has some broad special-value cases, but its ordinary finite path also asserts a four-format domain. The executable paths for these four formats remain incomplete at the pinned source. [Binary assertion](../asl/scalar/model/fsu/scalar-fp.asl#L376), [TEXP finite assertion](../asl/tile/model/numeric/reference-conversion.asl#L369), [format properties](../asl/arch/data-types/numeric-formats.asl) |
| [TCVT](tile/elementwise-tile-tile/format-conversion/TCVT.md) | **3A.** TCVT admits the already-defined common, integer-lane and named conversion profiles in Decode. Other pairs raise Fault_TileLegality during preflight. This excludes HiF8/E3M2/E2M3 operation types and mixed floating pairs with S4X2/U4X2. | The pair guard falls through to true. E3M2 `0x0c` represents 1.0, but conversion to FP32 can fall through to raw `0x0000000c` with flag zero. The sixteen-format common conversion and the named E2M1X2/E1M2X2, E6M2/RCPE6M2 and E8M0 policies are separately specified. [Pair guard](../asl/tile/model/numeric/e8m0-conversion.asl#L26), [fallback](../asl/tile/model/numeric/formats.asl#L99), [common conversion NDF](../asl/tile/model/numeric/reference-conversion.asl#L3), [E3M2 decomposition](../asl/arch/data-types/formats/e3m2.asl) |

## Verification

- `python3 reader-asl/check_samples.py --tile-arithmetic-conversion --block-header-ranges --scalar-alu --scalar-chapters`
  checks the exact Reader page sets, statuses, Decode selectors, bound
  names, helper calls, zero participation, mask branches, publications,
  source links and the retained Scalar reference points.
- Separate static generation verified all 40 TEPL selectors, engine
  aliases and prepared-destination entries against the pinned source.
  Five independent value cases cover mixed TEXPDIF at both
  discriminator inputs, modulo quotient direction, FP32 addition at an
  RNE tie, and the E3M2 carrier/FP32 value distinction.
- The decision update was checked against the exact A9/A7 predicate
  sets, all three masked RNE call paths, and the 316 directed TCVT
  type pairs before layout and rounding restrictions. The pair
  check includes packed integers, both E8M0 directions, and the
  rejected compact and mixed-floating cases.
- `python3 reader-asl/inventory.py --check` and
  `python3 scripts/project_asl_catalogs.py --check` verify the pinned
  inventory and projected catalog. Verification for this chapter used
  static source checks and standalone numeric calculations.
