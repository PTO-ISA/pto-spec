# PTO Reader ASL · Stage 2 Tile reduction and broadcast

**Non-normative Reader Pseudocode · Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`**

This batch covers the 28 SFU reduction and expansion owners and the VEC
scalar broadcast TEXPANDS. The batch adds 27 pages and reviews the Stage 1
TROWMAX and TROWEXPAND examples.

| Group | Active owners | Pages | RECONCILED | DRAFT | BLOCKED |
| --- | ---: | ---: | ---: | ---: | ---: |
| Row reductions | 6 | 6 | 0 | 6 | 0 |
| Column reductions | 6 | 6 | 0 | 6 | 0 |
| Row expansions | 8 | 8 | 1 | 7 | 0 |
| Column expansions | 8 | 8 | 1 | 7 | 0 |
| Scalar broadcast | 1 | 1 | 1 | 0 | 0 |
| **Batch** | **29** | **29** | **3** | **26** | **0** |

The Tile surface now has 72 Reader pages for 119 active owners.
The [shared registry v0.7.1](SHARED_PRIMITIVES.md) defines the typed
one encoding, merged destination value and numeric step interfaces.

## Reviewed patterns

| Commands | Review points |
| --- | --- |
| [TROWSUM](tile/reduce-and-expand/row-reduction/TROWSUM.md), [TCOLPROD](tile/reduce-and-expand/column-reduction/TCOLPROD.md) | Fold strictly in axis order, from zero or typed one. Wrap integer operations at element width and accumulate the status of each floating step. |
| [TROWMAX](tile/reduce-and-expand/row-reduction/TROWMAX.md), [TCOLARGMIN](tile/reduce-and-expand/column-reduction/TCOLARGMIN.md) | Initialize from the first valid coordinate. Preserve the first equal winner and typed floating selection rules. Index forms publish zero-based U32 coordinates. |
| [TROWEXPAND](tile/reduce-and-expand/row-expansion/TROWEXPAND.md), [TCOLEXPAND](tile/reduce-and-expand/column-expansion/TCOLEXPAND.md) | Copy carrier bits. Bind row expansion's operation-typed slot after subview preparation and select row zero for column expansion. |
| [TROWEXPANDDIV](tile/reduce-and-expand/row-expansion/TROWEXPANDDIV.md), [TCOLEXPANDEXPDIF](tile/reduce-and-expand/column-expansion/TCOLEXPANDEXPDIF.md) | Show full-shape input and broadcast input in their architectural order. Consume the mapped sources only for active outputs, and merge flags and physical padding at publication. |
| [TEXPANDS](tile/tile-scalar-and-immediate/initialization/TEXPANDS.md) | Take the low operation-width bits of the participating PE's private scalar GPR and splat into the valid destination region. |

## Repository dispositions

- **The six ADD/DIV forms inherit decision 2A.** The accepted TROWSUM
  and TCOLSUM clauses specify an ordered TADD fold. The owners of the
  row and column ADD/DIV expansions explicitly reuse corresponding
  TADD/TDIV width, rounding, special cases and status. Their admitted
  TF32, HF32, E4M3 and E5M2 types use the confirmed profile. The pinned
  binary helper still asserts a four-format domain.
  [TROWSUM owner](../asl/tile/reduce-and-expand/row-reduction/TROWSUM.asl#L3),
  [TROWEXPANDADD owner](../asl/tile/reduce-and-expand/row-expansion/TROWEXPANDADD.asl),
  [TCOLEXPANDDIV owner](../asl/tile/reduce-and-expand/column-expansion/TCOLEXPANDDIV.asl),
  [decision 2A](STAGE_2_TILE_ARITHMETIC_CONVERSION.md#confirmed-architecture-decisions),
  [pinned profile](../asl/scalar/model/fsu/scalar-fp.asl#L376)
- **The dimension defaults are settled.** Omitted LB0 and LB1 give an
  effective one. Ordinary RowMajor omitted LB2 means Col=ValidCol.
  The pinned reduction and arithmetic-expansion source shape checks
  use stored LB2, which resets to one. A full-shape source with
  Col=ValidCol=2 and omitted LB2 distinguishes the paths. RowMajor
  EXPDIF destination preparation also uses stored LB2. COPY
  expansions lack the full-shape source check.
  [Effective dimensions](../asl/block/model/schema/dimensions.asl),
  [ordinary column resolver](../asl/block/model/dispatch/destination-shape.asl),
  [source shape check](../asl/block/model/dispatch/comparison-schema.asl#L36),
  [closed reduction](../asl/block/model/dispatch/reduction-schema.asl#L44),
  [closed expansion](../asl/block/model/dispatch/expansion-schema.asl#L68)
- **Row broadcast uses a byte offset in Local CUBE.** Choose a slot
  in the source operation format. The offset must be aligned and fit
  in the selected per-row CELL slice and the valid broadcast source
  columns. Local M32 b64 maps one element across two CELLs. Its eight-byte
  slice admits offset zero. M16 b64 is illegal. Column broadcast selects
  logical row zero. Predication preserves inactive MERGE/ZERO and
  validates consumed source coordinates.
  [Broadcast selector](../asl/tile/model/legality/reduction-and-expansion.asl#L219),
  [M32 b64 contract](../asl/tile/model/shape/cube-double-cell.asl#L2),
  [ExecutionMask clause](../asl/tile/model/execution/expansion.asl#L1)
- **The mixed EXPDIF expansions inherit the typed pipeline and status.**
  Exactly widen the FP16 or BF16 inputs, subtract in FP32, then apply
  the Tile FP32 EXP profile and OR both flags. The pinned shortcut for
  two inputs returns the same result encoding with flags clear. The
  ordinary FP32 EXP computation raises NX on those inputs.
  [EXPDIF step](../asl/tile/model/execution/expdif.asl#L46),
  [expansion step](../asl/tile/model/execution/expansion.asl#L28),
  [previous chapter evidence](STAGE_2_TILE_ARITHMETIC_CONVERSION.md#repository-dispositions)

## Confirmed architecture decisions

| Confirmed rule | Affected pages | Pinned evidence |
| --- | --- | --- |
| **1A.** Use the existing multiplication or subtraction special cases for TF32, HF32, E4M3 and E5M2. Round each finite step once under RNE and accumulate status. E4M3 finite overflow produces canonical quiet NaN with OF and NX. | TROWPROD, TCOLPROD, TROWEXPANDMUL, TCOLEXPANDMUL, TROWEXPANDSUB, TCOLEXPANDSUB | These six owners include TF32, HF32, E4M3 and E5M2 in their exact domains. The corresponding standalone TMUL/TSUB domains omit them. Active steps in these six reach the narrow shared FP assertion. [Reduction step](../asl/tile/model/execution/reduction.asl#L57), [expansion step](../asl/tile/model/execution/expansion.asl#L28), [standalone type gate](../asl/tile/model/legality/dtype-layout.asl#L332) |
| **2A.** Return U32 index zero when every input on the axis is NaN. Run every existing typed min/max step and accumulate its flags. | TROWARGMAX, TROWARGMIN, TCOLARGMAX, TCOLARGMIN | Each owner specifies a TMAX/TMIN scan and first equal winner. For two NaNs, the step creates a canonical NaN that may match a later raw operand. The pinned index test advances for FP32 `[0x7fc00001, 0x7fc00000]`, but keeps zero for the reversed order. A signed-zero pair follows the sign selected by TMIN/TMAX. [Index test](../asl/tile/model/execution/reduction.asl#L75), [numeric selection](../asl/arch/features/minmax.asl), [owner](../asl/tile/reduce-and-expand/row-reduction/TROWARGMAX.asl#L3) |
| **3A.** TEXPANDS copies the low element-width raw bits to active coordinates, including noncanonical encodings. Numeric status is unchanged. | TEXPANDS | Metadata includes scalar encoding in preflight. The value rule copies raw low-width bits. The pinned prepared legality checks the destination descriptor and selected type, then publishes the low bits. With one active TF32 lane, `0x3f800001` is copied despite its nonzero low 13 bits. [TEXPANDS owner](../asl/tile/tile-scalar-and-immediate/initialization/TEXPANDS.asl), [prepared gate](../asl/tile/model/legality/destination-value.asl#L344), [TF32 encoding](../asl/arch/data-types/formats/tf32.asl#L45) |

Decisions 1A and 2A differ from pinned execution. Their ten pages
are DRAFT. TEXPANDS is RECONCILED because its execution agrees with 3A.

## Verification

- `python3 reader-asl/check_samples.py --tile-reduction-broadcast --tile-arithmetic-conversion --block-header-ranges --scalar-alu --scalar-chapters`
  checks coverage, Decode selectors, local bindings, registered primitives,
  zero participation, mask branches, publication and source links.
- Separate generation verified all 29 TEPL selectors, canonical engines and
  prepared-destination entries. Standalone value checks exercised axis
  traversal, integer wrapping, first ties, broadcast coordinates and aligned
  offsets, NaN index selection and the scalar carrier discriminator.
- `python3 reader-asl/inventory.py --check` and
  `python3 scripts/project_asl_catalogs.py --check` verify the pinned
  inventory and projections. This chapter used source tracing, static checks
  and standalone value calculations.
