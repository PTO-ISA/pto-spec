---
id: PTO-TILE-TMATMUL-MX-ACC
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.TMATMULMX.ACC selects CUBE Function 6. BSTART DataType is AType.
Omitted B.DATR inherits AType as BType and selects RNE, Sat=0, and final
output. Exactly one B.FPATR is required. Its all-zero encoding selects
identity output with no auxiliary results.

C is a read-only Local M×N accumulator of the selected accumulator type.
Its encoded source selector must differ from the zero-extended DstTile
selector of D. CScaleEn selects a final mathematical Local source for FP32
C, stored as U8 CUBE_M32 [M,1], with no output alias. CCTRL bit 1 is a
transparent explicit-C cache hint.

CCTRL bit 0 selects raw accumulator-type D and disables FPATR final
processing and auxiliary outputs. The raw replacement hint has no
architectural effect.

For each side, FP16 and BF16 omit the scale. HiF4X2 uses one U32 scale
word per 64 logical K lanes. The other admitted MX formats use E8M0 per
32 lanes. A scale follows its own primary in the Local or Shared binding
stream. Local scales use one CUBE_M32 row block, with valid major dimension
at most 32. The accepted MX destination accumulator format is FP32.

```asl
let participate = Bundle.participating;
let a_type = DecodeTileType(Bundle.data_type);
let b_type = if Bundle.datr_present then DecodeTileType(Bundle.datr_type)
    else a_type;
let acc_type = FP32;
let rounding = if !Bundle.datr_present || Bundle.rmode == '000'
    then RNE else DecodeBundleRounding(Bundle.rmode);
let sat = Bundle.datr_present && Bundle.saturating;
let raw = Bundle.datr_present && Bundle.pad_or_id[0] == '1';
let group_m = UInt(LB[0]);
let n = UInt(LB[1]);
let k = UInt(LB[2]);
let d = Matrix.primary_target;
let a_shared = Matrix.a_shared;
let b_shared = Matrix.b_shared;
let trans_a = Matrix.trans_a;
let trans_b = Matrix.trans_b;
let a_source = if a_shared then Matrix.a_shared_source else Matrix.a_local_source;
let b_source = if b_shared then Matrix.b_shared_source else Matrix.b_local_source;
let c_source = Matrix.c_source;
let c_scale_present = Matrix.c_scale_present;
let c_scale_source = if c_scale_present then Matrix.c_scale_source else None;
let a_scaled = a_type != FP16 && a_type != BF16;
let b_scaled = b_type != FP16 && b_type != BF16;
let a_scale_source = if a_scaled then Matrix.a_scale_source else None;
let b_scale_source = if b_scaled then Matrix.b_scale_source else None;
let a_group = if a_type == HiF4X2 then 64 else 32;
let b_group = if b_type == HiF4X2 then 64 else 32;
```

Omitted LB0/LB1/LB2 each have effective value one. Both primaries may be
Local, only B may be Shared, or both may be Shared. Local A uses M16 or M32
and supplies D's layout. Local B uses N8. When both sides are Shared,
C supplies D's layout.
Shared primaries retain their original pitch and use the corresponding
transpose control. When a Shared primary is packed four-bit, K and each
packed Shared parent's physical column pitch are even.

In a cooperative form, LB0 is the group M in 1..128 and a nonzero PE mask
selects all four PEs. The prepared targets refer to this PE's part of the
result and its bound destination region.

```asl
let m_per_pe = if group_m <= 64 then 16 else 32;
let first = if b_shared then CurrentPE * m_per_pe else 0;
let m = if b_shared then Min(Max(group_m - first, 0), m_per_pe)
    else group_m;

let quant_mode = Matrix.pre_quant_mode;
let activation = Matrix.relu_mode;
let row_max = Matrix.row_max_enabled;
let group_max = Matrix.group_max_enabled;
let max_abs = Matrix.max_abs;
let init_row = Matrix.row_max_input_present;
let group_width = Matrix.group_width;
let row_target = if row_max then Matrix.row_target else None;
let group_target = if group_max then Matrix.group_target else None;
let row_input = if init_row then Matrix.row_max_input else None;
let quant_vector = !raw && Matrix.quant_vector_present;
let relu_vector = !raw && Matrix.relu_vector_present;
let quant_source = if quant_vector then Matrix.quant_source else None;
let relu_source = if relu_vector then Matrix.relu_source else None;
let quant_scalar = if !raw && !quant_vector then Matrix.quant_scalar else 0;
let relu_scalar = if !raw && !relu_vector then Matrix.relu_scalar else 0;
```

## Operation

**Participation and primary sources**

```asl
if !participate then return; end;
// Shared sources reach whole-parent readiness before the zero-row exit.
if m == 0 then
    CompleteSharedBindings();
    return;
end;

let a = if a_shared then SharedTile[a_source] else Tile[a_source];
let b = if b_shared then SharedTile[b_source] else Tile[b_source];
let a_scale = if !a_scaled then None
    else if a_shared then SharedTile[a_scale_source] else Tile[a_scale_source];
let b_scale = if !b_scaled then None
    else if b_shared then SharedTile[b_scale_source] else Tile[b_scale_source];
```

**Contraction and primary result**

Each K step applies a selected scale exactly, rounds the product to FP32
under RNE, and separately adds it to the FP32 running sum under RNE.
The contraction contributes no sticky flags. Shared scale shapes are
[group_M, ceil(K / a_group)] and [N, ceil(K / b_group)]. Transpose
controls change only the primary data coordinates.

```asl
let c = Tile[c_source];
let c_scale = if c_scale_present then Tile[c_scale_source] else None;
var result = NewLocalTile(d);
var flags = Zeros{5};

for row = 0 to m - 1 do
    let a_major = if a_shared then first + row else row;
    for col = 0 to n - 1 do
        let c_value = Elem(c, row, col);
        var sum = ZeroExtend{PTO_XLEN}(c_value);
        if c_scale_present then
            let (initial, scale_flags) = MatrixScaleC(c_value,
                Elem(c_scale, row, 0));
            sum = initial;
            flags = flags OR scale_flags;
        end;
        for inner = 0 to k - 1 do
            var x : ElemBits(a_type);
            var y : ElemBits(b_type);
            if a_shared then
                x = if trans_a then Elem(a, inner, first + row)
                    else Elem(a, first + row, inner);
            else
                x = Elem(a, row, inner);
            end;
            if b_shared && !trans_b then
                y = Elem(b, col, inner);
            else
                y = Elem(b, inner, col);
            end;
            let a_value = FPDecode(a_type, x);
            let b_value = FPDecode(b_type, y);
            let scaled_a = if a_scaled then ScaleMXOperand(a_type, a_value,
                Elem(a_scale, a_major, inner DIVRM a_group), inner MOD a_group) else a_value;
            let scaled_b = if b_scaled then ScaleMXOperand(b_type, b_value,
                Elem(b_scale, col, inner DIVRM b_group), inner MOD b_group) else b_value;
            let (product, -) = FPMul(FP32, RNE, scaled_a, scaled_b);
            let (next_sum, -) = FPAdd(FP32, RNE, sum[31:0], product);
            sum = ZeroExtend{PTO_XLEN}(next_sum);
        end;

        if raw then
            result = PutElem(result, row, col,
                sum[TileElementBits(acc_type)-1:0]);
        else
            let quant_param = if quant_vector then
                Elem(Tile[quant_source], 0, col) else quant_scalar;
            let relu_param = if relu_vector then
                Elem(Tile[relu_source], 0, col) else relu_scalar;
            let (value, step_flags) = MatrixQuantize(sum, quant_mode,
                activation, d.data_type, rounding, sat, quant_param, relu_param);
            result = PutElem(result, row, col, value);
            flags = flags OR step_flags;
        end;
    end;
end;

if raw then
    if c_scale_present then
        PublishTileGroup([(d, result)], flags);
    else
        PublishTile(d, result);
    end;
    if b_shared then CompleteSharedBindings(); end;
    return;
end;
```

**Final output reductions and publication**

The reductions read post-processed D. GroupMax includes a short final
group when N is not a multiple of the selected group width. Valid result
coordinates are defined. Physical padding is outside that region.

```asl
var outputs = [(d, result)];
if row_max then
    let out = row_target;
    var reduced = NewLocalTile(out);
    for row = 0 to m - 1 do
        var best = Elem(result, row, 0);
        if max_abs then
            let (initial, first_flags) = MatrixMaximumStep(d.data_type, TRUE, best, best);
            best = initial;
            flags = flags OR first_flags;
        end;
        for col = 1 to n - 1 do
            let (next, step_flags) = MatrixMaximumStep(d.data_type,
                max_abs, best, Elem(result, row, col));
            best = next;
            flags = flags OR step_flags;
        end;
        if init_row then
            let (next, init_flags) = MatrixMaximumStep(d.data_type,
                max_abs, Elem(Tile[row_input], row, 0), best);
            best = next;
            flags = flags OR init_flags;
        end;
        reduced = PutElem(reduced, row, 0, best);
    end;
    Append(outputs, (out, reduced));
end;
if group_max then
    let out = group_target;
    var reduced = NewLocalTile(out);
    for row = 0 to m - 1 do
        for group = 0 to out.valid_cols - 1 do
            let start = group * group_width;
            var best = Elem(result, row, start);
            if max_abs then
                let (initial, first_flags) = MatrixMaximumStep(d.data_type, TRUE, best, best);
                best = initial;
                flags = flags OR first_flags;
            end;
            for col = start + 1 to Min(start + group_width, n) - 1 do
                let (next, step_flags) = MatrixMaximumStep(d.data_type,
                    max_abs, best, Elem(result, row, col));
                best = next;
                flags = flags OR step_flags;
            end;
            reduced = PutElem(reduced, row, group, best);
        end;
    end;
    Append(outputs, (out, reduced));
end;
PublishTileGroup(outputs, flags);
if b_shared then CompleteSharedBindings(); end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->

- [Mnemonic owner](../../../../asl/tile/matrix-and-matrix-vector/matrix-matrix/TMATMUL_MX_ACC.asl) · selector, defaults, operand roles and accepted form

- [Completion](../../../../asl/block/model/commit/validation.asl) · `CompleteBundleAtWithAcceptedApplicabilityRules`

- [Dispatch](../../../../asl/block/model/dispatch/tile-execution.asl) · specialized matrix dispatch before generic Tile handlers

- [Bundle matrix route](../../../../asl/block/model/dispatch/cube-tmatmul.asl) · `ExecuteBundleTMATMULOperation`, preflight, participation, and mathematical source order

- [Shared views](../../../../asl/block/model/dispatch/shared-cube-matrix.asl) · whole-parent readiness, per-PE M, physical pitch and transpose

- [Destination region](../../../../asl/block/model/dispatch/cube-destination.asl) · `ResolveBundleTMATMULDestinationWithWriterEffects`

- [Writer route](../../../../asl/block/model/dispatch/cube-tmatmul-writer-values.asl) · `ExecuteBundleTMATMULWriterValues` and writer-owned regions

- [Matrix product and raw D](../../../../asl/tile/model/execution/cube.asl) · `MatrixMXProductResultFromTiles`, `CommitMatrixRawPartial`

- [Writer value construction](../../../../asl/tile/model/execution/cube-value.asl) · `TMATMULMXSharedWithOptionalScalesToValues`

- [Matrix numeric steps](../../../../asl/tile/model/execution/matrix-scale.asl) · `TileProfileMatrixScaledAccumulate`

- [Finite contraction](../../../../asl/tile/model/numeric/reference-conversion.asl) · `ReferenceMatrixOrdinaryFloatingAccumulate`

- [Final output roles and reductions](../../../../asl/tile/model/execution/postprocess.asl) · `MatrixRowMaxResultToValue`, `MatrixGroupMaxResultToValue`, `CommitMatrixResultToValues`

- [FPATR numerical rules](../../../../asl/tile/model/execution/matrix-postprocess.asl) · `MatrixPostQuantBaseWithFlags` and `MatrixReductionAbsoluteWithFlags`

- [Focused AVS for transpose](../../../../tests/asl/block/model/dispatch/cube-tmatmul/block-exec-tmatmul-shared-transpose-030.asl) · Shared views and per-PE values

- [Focused AVS for reduction](../../../../tests/asl/block/model/dispatch/cube-tmatmul/block-exec-tmatmul-final-d-reduction-001.asl) · final D feeds both outputs

- [Focused AVS for generation writers](../../../../tests/asl/block/model/dispatch/cube-destination/block-exec-assemble-tmatmul-aux-writer-shapes-001.asl) · independent writer shapes and exact ranges for primary and auxiliary results
- [Focused AVS for reused primary output](../../../../tests/asl/block/model/dispatch/cube-destination/block-exec-assemble-tmatmul-reused-parents-001.asl) · retained primary parent and mixed-stream rejection

- [MX scale clause](../../../../asl/tile/model/legality/matrix-functions.asl) · `PTO-CUBE-MATRIX-SCALE-001`, side-specific formats and group shapes

- [E8M0 scale format](../../../../asl/arch/data-types/formats/e8m0.asl) · `E8M0FiniteDecomposition` and `ClassifyE8M0`

- [HiF4 scale word](../../../../asl/arch/data-types/formats/hif4-scale.asl) · `PTO-CUBE-HIF4-SCALE-001` and `HiF4ScaleExponentIncrement`

- [Focused MX AVS](../../../../tests/asl/block/execution/BSTART.TMATMULMX.ACC/block-exec-bstart-tmatmulmx-acc-add-001.asl) · decoded operation and baseline numeric evidence

- [CScale clause](../../../../asl/block/attributes/B.FPATR.asl) · `PTO-CUBE-CSCALE-001`

- [CScale AVS](../../../../tests/asl/block/attributes/B.FPATR/block-exec-b-fpatr-cscale-001.asl) · explicit FP32 C row scaling, including raw D

The zero mask exits before preflight. A cooperative zero-row PE still
completes the Shared dependency and last-use boundary. Decode names the bound roles symbolically.
A PE with rows resolves its Local bindings and snapshots its inputs after
preflight, then publishes only its owned Local destination regions. The same values feed fresh destinations and
reused-generation writers. Destinations and enabled final outputs commit
together, and final-output flags merge into sticky status. Preflight
failure publishes nothing and does not complete source last-use.

Each sum starts from explicit C, scaled first when CScaleEn is set. For
finite C, the model applies the per-row factor 2^(-UInt(scale)) and
encodes FP32 under RNE. It preserves NaN, infinities and signed zeros
bit-for-bit. CScale flags remain effective for both raw and final D.
C and the scales retain their source binding and lifetime.

The contraction interprets each operand at its declared width and format.
Each floating step rounds the exact product to FP32 under RNE, then rounds
the FP32 sum separately. Floating Bias adds after the K fold. Contraction
and Bias discard their flags. The final conversion owns RMode and Sat.
Integer contraction and Bias retain the low 32 bits.
[Contraction owner](../../../../asl/tile/model/execution/matrix-scale.asl),
[focused numeric AVS](../../../../tests/asl/tile/model/execution/matrix-scale/tile-exec-matrix-contraction-001.asl).
The selected MX scale applies exactly to each side before the product
rounds. Scale groups and Local or Shared placement follow the owning schema.
[Focused scale AVS](../../../../tests/asl/tile/model/execution/matrix-scale/tile-exec-matrix-exact-scale-001.asl).
Encoded C and D selectors must be distinct.
[ACC owner](../../../../asl/block/model/dispatch/cube-tmatmul.asl#L2).
