# PTO Reader ASL · Stage 2 Tile Cube

**Non-normative Reader Pseudocode · Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`**

This batch adds 11 pages and revisits the Stage 1 TMATMUL sample. It covers
all 12 Tile owners selected by BSTART CUBE Function. The command owners
supply the selector and bundle controls. The operation descriptions follow
the specialized bundle path through `ExecuteBundleTMATMULOperation`,
including the writer-value and direct-publication branches.
[Tile entry](../asl/block/model/dispatch/tile-execution.asl),
[CUBE dispatch](../asl/block/model/dispatch/cube-tmatmul.asl),
[writer values](../asl/block/model/dispatch/cube-tmatmul-writer-values.asl)

| Group | Active owners | Pages | RECONCILED | DRAFT | BLOCKED |
| --- | ---: | ---: | ---: | ---: | ---: |
| Ordinary matrix–matrix | 3 | 3 | 0 | 3 | 0 |
| MX matrix–matrix | 3 | 3 | 0 | 3 | 0 |
| Ordinary matrix–vector | 3 | 3 | 0 | 3 | 0 |
| MX matrix–vector | 3 | 3 | 0 | 3 | 0 |
| **Batch** | **12** | **12** | **0** | **12** | **0** |

The Tile surface now has 108 pages for 119 active owners. All 12 Cube
pages give Decode and Operation with the confirmed floating contraction
and MX scaling rules. Each page remains DRAFT while its pinned model
differs. Every pseudocode helper is registered. [Registry v0.9.1](SHARED_PRIMITIVES.md)

## Reviewed patterns

| Representative | Rule carried through the family |
| --- | --- |
| [TMATMUL](tile/matrix-and-matrix-vector/matrix-matrix/TMATMUL.md) | Bind Local or Shared primaries, compute the PE's valid M slice, apply transpose only to Shared primaries, and traverse K in ascending order. |
| [TMATMUL_ACC](tile/matrix-and-matrix-vector/matrix-matrix/TMATMUL_ACC.md) | Read distinct C at the output coordinate before the first multiply. Apply optional per-row CScale before accumulation. Preserve its numerical status at both raw and final publication. |
| [TGEMV_BIAS](tile/matrix-and-matrix-vector/matrix-vector/TGEMV_BIAS.md) | Use only Local operands and logical row zero. Add Bias[0,n] after the complete K fold. |
| [TMATMUL_MX_ACC](tile/matrix-and-matrix-vector/matrix-matrix/TMATMUL_MX_ACC.md), [TGEMV_MX](tile/matrix-and-matrix-vector/matrix-vector/TGEMV_MX.md) | Locate the scale for each side independently. Keep transpose out of scale addressing. FP16/BF16 omit the scale. |
| All forms | Raw CCTRL output publishes D in accumulator type. Final FPATR output converts each accumulator element first. RowMax and GroupMax read the final encoded D and publish with D, merging the applicable sticky flags. |

## Repository dispositions

- **ACC C/D identity.** The accepted CUBE output rule requires distinct
  encoded C and D selectors on all ACC forms. The dispatch enforces it
  before resolving destinations. The older ordinary TMATMUL.ACC and
  TGEMV.ACC same-name clauses remain visible in the affected pages.
  [Accepted clause](../asl/block/model/dispatch/cube-tmatmul.asl#L2),
  [selector guard](../asl/block/model/dispatch/cube-tmatmul.asl#L179)
- **CScale.** The control admits an explicit Local U8 CUBE_M32 exponent
  Tile only for FP32 `TMATMUL_ACC` and `TMATMUL_MX_ACC`. It scales C by
  `2^(-exponent)` before the K fold, rounding finite values to FP32 with
  RNE. TGEMV has no CScale binding. [B.FPATR clause](../asl/block/attributes/B.FPATR.asl#L50),
  [form gate](../asl/tile/model/legality/matrix-functions.asl#L105),
  [C scaling](../asl/tile/model/execution/matrix-scale.asl#L3)
- **B.DATR RMode and Sat.** The B.FPATR owner gives these fields to final
  destination conversion. The Reader contraction uses the default
  RNE and Sat=0. The pinned ordinary path also passes the explicit field
  values to the contraction. The pinned unscaled MX path takes the defaults
  directly. [B.FPATR control scope](../asl/block/attributes/B.FPATR.asl#L239),
  [ordinary contraction](../asl/tile/model/execution/cube.asl#L69),
  [MX finite step](../asl/tile/model/execution/matrix-scale.asl#L120)
- **Scale geometry and format.** The accepted MX rule and closed bundle
  operand schema specify one Local CUBE_M32 row block and limit the
  major extent to 32. Shared scales have exact stored-valid shapes
  `[group_M, ceil(K/g_A)]` and `[N, ceil(K/g_B)]`. Each side chooses its own
  group width and carrier, including group-64 U32 for HiF4X2. The older
  E8M0-only and RowMajor descriptions are recorded on the pages.
  [Scale contract](../asl/tile/model/legality/matrix-functions.asl#L5),
  [Local operand schema](../asl/tile/model/legality/matrix-operands.asl),
  [Shared schemas](../asl/block/model/dispatch/shared-cube-matrix.asl#L184)
- **Typed integer operands.** Signed integer elements are interpreted at
  their declared width. S32 and U32 accumulators retain the low 32 bits
  of each integer step. The pinned path can multiply a zero-extended S4X2
  carrier directly. With nibble `0xf` times `1`, it produces low bits `15`;
  the signed value is `-1`. [Integer interpretation](../asl/tile/model/numeric/formats.asl#L4),
  [packed read](../asl/tile/model/definedness/packed-boundary.asl#L184),
  [contraction branch](../asl/tile/model/execution/matrix-scale.asl#L75)
- **Cooperative zero-row participation.** Nonzero cooperative masks select
  all four PEs. The PE completes its Shared readiness and consumption
  boundary even when it owns no rows. It has no Local operand or result
  effects in that case. TGEMV is Local-only and M is exactly one.
  [Group M contract](../asl/block/model/dispatch/cube-tmatmul.asl#L12),
  [zero-row route](../asl/block/model/dispatch/cube-tmatmul.asl#L265)

## Confirmed architecture decisions

1. **Decision 1A · Floating contraction and Bias.** Decode each input
   in its declared format. In ascending K order, round the product to
   FP32 with RNE, then add it to the running FP32 sum with a separate RNE
   rounding. Use the shared FP32 NaN, infinity and signed-zero rules.
   An FP32 BIAS form adds Bias after the K fold with a separate RNE
   addition. The contraction and Bias discard their flags. CScale and
   FPATR contribute flags at their existing boundaries.

   The pinned finite branch covers FP32, TF32, HF32, FP16 and BF16.
   Its real arithmetic collapses exact signed zero. The model uses Word
   carrier arithmetic for compact formats, a nonfinite operand or a
   nonfinite sum, and asserts in the finite decoder on a rounded infinite
   product. The pinned FP32 Bias helper also uses a word fallback for
   nonfinite inputs. For E4M3 A=B=1 (`0x38`), the baseline product is
   `0x00000c40`. The confirmed FP32 product is `0x3f800000`.
   [Ordinary type table](../asl/tile/model/legality/matrix-shape.asl#L14),
   [finite separate rounding](../asl/tile/model/numeric/reference-conversion.asl#L222),
   [arithmetic branches](../asl/tile/model/execution/matrix-scale.asl#L75),
   [FP32 special-value rules](../asl/scalar/model/fsu/reference-quantization.asl#L370)
2. **Decision 2A · Scaled MX.** Apply the selected E8M0 or HiF4 scale to
   each exact decoded operand. Form the product from those exact values,
   make the first FP32 rounding at the product, and add to the running
   sum using decision 1A. The scale preserves the sign of a zero or an
   infinity when it is finite and supplies a quiet NaN when it encodes
   NaN. The product and sum use the FP32 special-value rules.

   For E4M3 A=B=1 and both E8M0 scales `0x7f` (1), the confirmed FP32
   product is `0x3f800000`. The pinned model multiplies the primary and
   scale carriers as integers and writes `0x0303cc40`.
   To distinguish rounding schedules, use A=2 with scale `0xfe`
   (`2^127`), B=1 with scale `0x00` (`2^-127`), and a zero seed.
   Decision 2A gives 2. An early FP32 encoding of the scaled A produces
   infinity under RNE.
   [E8M0](../asl/arch/data-types/formats/e8m0.asl),
   [HiF4](../asl/arch/data-types/formats/hif4-scale.asl),
   [MX branch](../asl/tile/model/execution/matrix-scale.asl#L111),
   [scaled-path HiF4 carrier AVS](../tests/asl/block/execution/BSTART.TMATMULMX/block-exec-bstart-tmatmulmx-hif4-002.asl)

## Chapter checks

- Matched all 12 selectors and their Tile operations and CUBE engine
  mapping against the owning metadata and generated decoder.
- `python3 reader-asl/check_samples.py --tile-cube` checks exact chapter
  membership, front matter, shared calls, bound local names, source
  links, selectors, visible contraction, raw/grouped publication, and
  form-specific Bias and CScale effects. It also checks the separate FP32
  product and sum and both MX scale group and lane calculations.
- All Reader chapter checks, the inventory and catalog checks, and the
  four repository CUBE Tile contract tests passed. Independent reference
  values checked the signed nibble, the E4M3 carrier products, and the
  group M boundaries at 1, 64, 65, and 128. The 1A/2A follow-up checked
  separate rounding against fused rounding, exact scaling against early
  scaling overflow, and FP32 subnormal, signed-zero and NaN cases.
- The focused AVS points were inspected in the repository. This batch did
  not execute ASLRef. ASL, NDF, AVS, encodings, and site files were untouched.
