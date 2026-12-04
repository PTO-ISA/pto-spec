---
id: PTO-TILE-TGEMV-ACC
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.TGEMV.ACC selects CUBE Function 18. BSTART DataType supplies AType.
Omitted B.DATR inherits AType for B, selects RNE and Sat=0, and sets
CCTRL=00 for final output. B.FPATR is required. Its all-zero encoding
selects identity output with no auxiliary results.

LB0, LB1, and LB2 give M, N, and K and independently default to one.
Bundle preflight requires M=1 and positive N and K. A is a Local 1×K
vector in CUBE_M16 or CUBE_M32, and B is a Local K×N matrix in CUBE_N8.
D is 1×N in A's layout. Both transpose controls must be zero.
The mathematical source order is C, A, B. C has shape 1×N and
uses the accumulator type and A's layout. C's encoded relative selector
must differ from D's zero-extended destination selector before rename.
CCTRL[1] can hint transparent prefetch of C. CScaleEn must be zero.

```asl
let participate = Bundle.participating;
let a_type = DecodeTileType(Bundle.data_type);
let b_type = if Bundle.datr_present then DecodeTileType(Bundle.datr_type)
    else a_type;
let acc_type = MatrixAccumulatorType(a_type);
let rounding = if !Bundle.datr_present || Bundle.rmode == '000'
    then RNE else DecodeBundleRounding(Bundle.rmode);
let sat = Bundle.datr_present && Bundle.saturating;
let raw = Bundle.datr_present && Bundle.pad_or_id[0] == '1';
let n = UInt(LB[1]);
let k = UInt(LB[2]);
let d = Matrix.primary_target;
let c_source = Matrix.c_source;
let a_source = Matrix.a_local_source;
let b_source = Matrix.b_local_source;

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

**Product and primary result**

Ordinary A and B share one numeric class. Signed and unsigned
inputs use their declared widths and accumulate modulo 32 bits.
The floating path decodes each input in its own type, rounds the
product to FP32 under RNE, then separately adds it to the FP32
running sum under RNE. The contraction contributes no sticky flags.

Each column starts from its explicit C element. C remains unchanged.

```asl
if !participate then return; end;
// Local operand and destination preflight precedes snapshots.
let a = Tile[a_source];
let b = Tile[b_source];
let c = Tile[c_source];
let quant = if quant_vector then Tile[quant_source] else None;
let relu = if relu_vector then Tile[relu_source] else None;
let row_seed = if init_row then Tile[row_input] else None;
var result = NewLocalTile(d);
var flags = Zeros{5};

for col = 0 to n - 1 do
    var sum = ZeroExtend{PTO_XLEN}(Elem(c, 0, col));
    for inner = 0 to k - 1 do
        let x = Elem(a, 0, inner);
        let y = Elem(b, inner, col);
        if acc_type == FP32 then
            let a_value = FPDecode(a_type, x);
            let b_value = FPDecode(b_type, y);
            let (product, -) = FPMul(FP32, RNE, a_value, b_value);
            let (next_sum, -) = FPAdd(FP32, RNE, sum[31:0], product);
            sum = ZeroExtend{PTO_XLEN}(next_sum);
        else
            let ix = if acc_type == S32 then SignExtend{32}(x) else ZeroExtend{32}(x);
            let iy = if acc_type == S32 then SignExtend{32}(y) else ZeroExtend{32}(y);
            let next_sum = sum[31:0] + ix * iy;
            sum = ZeroExtend{PTO_XLEN}(next_sum);
        end;
    end;

    if raw then
        result = PutElem(result, 0, col, sum[TileElementBits(acc_type)-1:0]);
    else
        let q = if quant_vector then Elem(quant, 0, col) else quant_scalar;
        let a_param = if relu_vector then Elem(relu, 0, col) else relu_scalar;
        let (value, step_flags) = MatrixQuantize(sum, quant_mode, activation,
            d.data_type, rounding, sat, q, a_param);
        result = PutElem(result, 0, col, value);
        flags = flags OR step_flags;
    end;
end;

if raw then
    PublishTile(d, result);
    return;
end;
```

**Final output reductions and publication**

The reductions consume the final encoded D. GroupMax includes the short
final group when N is not a multiple of the selected width. Each
output uses its prepared Local target. A bound writer contributes
only its assigned CELL range to the parent generation.

```asl
var outputs = [(d, result)];
if row_max then
    var reduced = NewLocalTile(row_target);
    var best = Elem(result, 0, 0);
    if max_abs then
        let (initial, first_flags) = MatrixMaximumStep(d.data_type, TRUE, best, best);
        best = initial;
        flags = flags OR first_flags;
    end;
    for col = 1 to n - 1 do
        let (next, step_flags) = MatrixMaximumStep(d.data_type, max_abs,
            best, Elem(result, 0, col));
        best = next;
        flags = flags OR step_flags;
    end;
    if init_row then
        let (next, init_flags) = MatrixMaximumStep(d.data_type, max_abs,
            Elem(row_seed, 0, 0), best);
        best = next;
        flags = flags OR init_flags;
    end;
    reduced = PutElem(reduced, 0, 0, best);
    Append(outputs, (row_target, reduced));
end;
if group_max then
    var reduced = NewLocalTile(group_target);
    for group = 0 to group_target.valid_cols - 1 do
        let start = group * group_width;
        var best = Elem(result, 0, start);
        if max_abs then
            let (initial, first_flags) = MatrixMaximumStep(d.data_type, TRUE, best, best);
            best = initial;
            flags = flags OR first_flags;
        end;
        for col = start + 1 to Min(start + group_width, n) - 1 do
            let (next, step_flags) = MatrixMaximumStep(d.data_type, max_abs,
                best, Elem(result, 0, col));
            best = next;
            flags = flags OR step_flags;
        end;
        reduced = PutElem(reduced, 0, group, best);
    end;
    Append(outputs, (group_target, reduced));
end;
PublishTileGroup(outputs, flags);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/matrix-and-matrix-vector/matrix-vector/TGEMV_ACC.asl) and [BSTART owner](../../../../asl/block/execution/BSTART.TGEMV.ACC.asl) — selector, binding order, M=1, Local-only operands and CCTRL.
- [Canonical Tile catalog](../../../../spec/catalog/tile-operations.json) and [command catalog](../../../../spec/catalog/command-forms.json) — Function 18 and BSTART.TGEMV.ACC cross-check.
- [Bundle completion](../../../../asl/block/model/commit/validation.asl), `CompleteBundleAtWithAcceptedApplicabilityRules`, and [Tile execution](../../../../asl/block/model/dispatch/tile-execution.asl) — specialized entry before generic Tile dispatch.
- [CUBE dispatch](../../../../asl/block/model/dispatch/cube-tmatmul.asl), `ExecuteBundleTMATMULOperation`, and [writer routing](../../../../asl/block/model/dispatch/cube-tmatmul-writer-values.asl), `ExecuteBundleTMATMULWriterValues` — preflight, ordered source resolution, raw/final selection, writer views and fallback direct publication.
- [Matrix function schema](../../../../asl/tile/model/legality/matrix-functions.asl), `TileMatrixFunctionIsGEMV`, `TileMatrixFunctionAllowsCScale` and [Local operand schema](../../../../asl/tile/model/legality/matrix-operands.asl), `BundleMatrixLocalMathematicalSourcesLegal`.
- [Product and bias](../../../../asl/tile/model/execution/cube.asl), `MatrixProductResultFromTiles`, and [value route](../../../../asl/tile/model/execution/cube-value.asl), `TMATMULSharedToValues`.
- [Numeric steps](../../../../asl/tile/model/execution/matrix-scale.asl) and [finite product and sum](../../../../asl/tile/model/numeric/reference-conversion.asl), `ReferenceMatrixOrdinaryFloatingAccumulate`.
- [B.FPATR contract](../../../../asl/block/attributes/B.FPATR.asl), [post-processing and reductions](../../../../asl/tile/model/execution/postprocess.asl), `CommitMatrixResultToValues`, and [numeric output](../../../../asl/tile/model/execution/matrix-postprocess.asl), `MatrixPostQuantBaseWithFlags`.
- [CUBE writer commit](../../../../asl/block/model/operands/local-generation-cube-writer-effects.asl), `FinishBundleLocalGenerationCubeWriterEffects`.
- Focused AVS inspected: [canonical bundle decode](../../../../tests/asl/block/execution/BSTART.TGEMV.ACC/block-decode-bstart-tgemv-acc-canonical-001.asl), [decoded execution](../../../../tests/asl/block/execution/BSTART.TGEMV.ACC/block-exec-bstart-tgemv-acc-add-001.asl), [direct execution](../../../../tests/asl/tile/matrix-and-matrix-vector/matrix-vector/TGEMV_ACC/tile-exec-tgemv-acc-direct-001.asl).

All common nonzero Local PE masks are accepted. Each selected PE has the
full one-row logical result. The all-zero mask skips descriptor, readiness,
allocation, payload, status and lifetime effects. No cooperative Shared
readiness or transpose applies. The published valid region is defined;
the operation does not give padding coordinates a result value. Publication
honors each prepared target's owning Local generation and writer CELL
range, preserving other ranges and the parent completion boundary.
Raw output publishes only D. Final D and enabled reductions publish as
a group and merge applicable sticky flags. Replacement and prefetch hints
are transparent. Normal bundle completion and B.IOT lifetime handling
remain at their shared boundary.


The contraction interprets each operand at its declared width and format.
Each floating step rounds the exact product to FP32 under RNE, then rounds
the FP32 sum separately. Floating Bias adds after the K fold. Contraction
and Bias discard their flags. The final conversion owns RMode and Sat.
Integer contraction and Bias retain the low 32 bits.
[Contraction owner](../../../../asl/tile/model/execution/matrix-scale.asl),
[focused numeric AVS](../../../../tests/asl/tile/model/execution/matrix-scale/tile-exec-matrix-contraction-001.asl).
Encoded C and D selectors must be distinct.
[ACC owner](../../../../asl/block/model/dispatch/cube-tmatmul.asl#L2).
