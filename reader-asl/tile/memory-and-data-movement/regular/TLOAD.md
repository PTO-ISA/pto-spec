---
id: PTO-TILE-TLOAD
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.TLOAD selects TLSU Function 0. Zero PE_MASK completes before
schema validation, source access and allocation. The selected form
prepares exactly one terminating Local destination B.IOT or one Shared
destination B.IOS. BSTART DataType codes 0–14, 16–20 and 24–28 select
the type before the chosen form applies its narrower carrier checks.
B.DATR omission selects NORM. With B.IOR present the current PE reads
its base and byte stride registers, including actual zero values.

```asl
let participate = Bundle.participating;
let t = DecodeTileType(Bundle.data_type);
let width = TileElementBits(t);
let bytes = if width == 4 then 1 else width DIV 8;
let rows = if LBPresent(1) then UInt(LB[1]) else 1;
let cols = if LBPresent(0) then UInt(LB[0]) else 1;
let mask = Bundle.execution_mask;
let request = MemRequest(Bundle.memory_order, IntraCore, TileRequest);
```

**Ordinary Local, Local CUBE, and ordinary Shared**

Ordinary Local and Shared use Col=ValidCol when LB2 is omitted.
Physical Rows derive from TSize, Col and the backing type. Both physical
dimensions are powers of two and must contain the nonempty valid
rectangle. Ordinary forms require PadValue zero. Local coordinates
cover the valid rectangle. Shared requires a single issuer or a
multi-PE B.ASSEMBLE. A singleton issuer reads the full rectangle.
A cooperative issuer traverses the valid rectangle in logical row
order and keeps the coordinates in its physical source stripe. The per-PE region is one quarter of
the parent logical capacity and the validated writer capacity limits the
source span within that region. The B.ASSEMBLE offset places the fragment
in the destination and does not change its GM source offset.

Local CUBE layouts 21, 22 and 23 select ND2M32, ND2M16 and ND2N8.
Require DTYPE_NONE, positive effective LB0/LB1 and effective LB2=1. The
persistent CUBE geometry derives from the layout, type and valid
shape, with TSize supplying capacity. CUBE_M32 FP64, S64 and U64
use two CELLs per column at 256 physical bytes per column.
Each M32 B64 column puts its low and high words in consecutive CELLs,
with word index equal to row. CUBE_M16 excludes B64. ND2N8 admits U64.
CUBE transport excludes HiF4X2. The result maps the logical valid
coordinates through the selected layout.
All four PadValue encodings are available.

```asl
let d = TLSU.target;
let shared = TLSU.shared_target_present;
let cube = TLSU.local_cube;
let base_reg = TLSU.base_reg;
let stride_reg = TLSU.stride_reg;
let have_ior = TLSU.ior_present;
let mem_cols = if cube || !LBPresent(2) then cols else UInt(LB[2]);
let pad = DecodePad(Bundle.pad_or_id);
let coordinates = TLSU.load_coordinates;
```

**Weight Shared · Layout 10 or 11**

B.DATR selects OHWI2NK or OIHW2NK with DTYPE_NONE and zero remaining
controls. Require one three-source B.IOR with destination selector zero.
All participating PEs must agree on the three resolved GPR values before
any GM access. LB0, LB1 and LB2 are explicit ValidK, ValidN and TotalK.
The Shared output is RowMajor NK with TotalK as physical column pitch.
Its derived physical rows must contain ValidN. Supported types are
FP32, TF32, HF32, FP16, BF16, HiF8, E4M3, E5M2, E8M0, S32, S16, S8,
U32, U16 and U8. Cooperative writers split ValidN by selected-PE rank,
giving the first ValidN MOD count ranks one extra row. The Shared
generation validates writer coverage, places each fragment at its
rank-derived row start and publishes the parent on completion.

```asl
let d = TLSU.shared_target;
let base_reg = TLSU.base_reg;
let shape_reg = TLSU.stride_reg;  // B.IOR source1 in the weight form.
let start_reg = TLSU.third_reg;
let ohwi = Bundle.layout_code == '01010';
let row_start = TLSU.writer_row_start;
let row_count = TLSU.writer_row_count;
let total_k = UInt(LB[2]);
```

## Operation

**Ordinary Local, Local CUBE, and ordinary Shared**

```asl
if !participate then return; end;

let base = if have_ior then PEGPR[CurrentPE, base_reg] else Zeros{PTO_XLEN};
let stride = if have_ior then PEGPR[CurrentPE, stride_reg]
    else ToWord((mem_cols * width + 7) DIV 8);
var result = if shared then NewSharedTile(d)
    else NewLocalTile(d);

for (row, col, out_row, out_col) in coordinates do
    var value : ElemBits(t);
    if shared || Active(mask, row, col) then
        let col_bytes = if width == 4 then col DIV 2 else col * bytes;
        let address = base + ToWord(row * UInt(stride) + col_bytes);
        let (ok, access) = ProbeMem(address, bytes, bytes, FALSE, request);
        if !ok then
            KeepPartialLoad(d, result);
            return;
        end;
        let raw = MemRead(access);
        let bit = if width == 4 && col MOD 2 == 1 then 4 else 0;
        value = raw[bit +: width];
    else
        value = Inactive(mask, row, col);
    end;
    result = PutElem(result, out_row, out_col, value);
end;
if cube then result = Pad(result, pad); end;
PublishTile(d, result);
```

**Weight Shared**

```asl
if !participate then return; end;

let base = PEGPR[CurrentPE, base_reg];
let shape = PEGPR[CurrentPE, shape_reg];
let starts = PEGPR[CurrentPE, start_reg];
let cin = UInt(shape[15:0]);
let cout = UInt(shape[31:16]);
let kh_count = UInt(shape[39:32]);
let kw_count = UInt(shape[47:40]);
let n_start = UInt(starts[31:0]);
let k_start = UInt(starts[63:32]);
let c0 = 32 DIV bytes;
let channel_span = ((cin + c0 - 1) DIV c0) * c0;

// Reject a nonzero reserved shape field, nonpositive dimensions,
// an out-of-range N or K window, or invalid TotalK/ValidK alignment.
if shape[63:48] != Zeros{16} || cin == 0 || cout == 0 ||
   kh_count == 0 || kw_count == 0 || rows == 0 || cols == 0 ||
   n_start + rows > cout || k_start + cols > kh_count * kw_count * channel_span ||
   cols > total_k || k_start MOD c0 != 0 || cols MOD c0 != 0 then
    return;
end;

var addresses = [];
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        let n = n_start + row;
        let k = k_start + col;
        let kh = (k DIV channel_span) DIV kw_count;
        let kw = (k DIV channel_span) MOD kw_count;
        let ci = k MOD channel_span;
        if ci < cin then
            let index = if ohwi then
                ((n * kh_count + kh) * kw_count + kw) * cin + ci
                else ((n * cin + ci) * kh_count + kh) * kw_count + kw;
            addresses[row, col] = UInt(base) + index * bytes;
        end;
    end;
end;
if !PreflightReadFootprint(addresses, bytes, request) then return; end;

var result = NewSharedTile(d);
for row = row_start to row_start + row_count - 1 do
    for col = 0 to cols - 1 do
        var value = Zeros{width};
        if (k_start + col) MOD channel_span < cin then
            let address = ToWord(addresses[row, col]);
            let (ok, access) = ProbeMem(address, bytes, bytes, FALSE, request);
            if !ok then return; end;
            value = MemRead(access)[width-1:0];
        end;
        result = PutElem(result, row - row_start, col, value);
    end;
end;
PublishTile(d, result);
```

The normal path extracts low and high nibbles by valid-column parity.
The Local mask reads only active coordinates and supplies the admitted
zero or merge value at inactive coordinates. Shared transfers are
unmasked. CUBE padding follows the last successful valid read. A first
fault permits the completed reads or partial definedness of the
selected path to remain visible. Successful Local publication and
Shared whole-parent readiness require completion at their respective
generation boundaries.

The Weight preflight checks the complete footprint, including wide
address bounds, before the writer reads any GM cell. K traverses
kh/kw/c1/c0 with c0 fastest. Cin tail lanes contribute defined raw zero
without GM access. Physical tails outside ValidN × ValidK are undefined.
The writer validation also requires a power-of-two TotalK.

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/memory-and-data-movement/regular/TLOAD.asl) — canonical fields, applicable forms and accepted contract.
- [validation.asl](../../../../asl/block/model/commit/validation.asl) — `CompleteBundleAtWithAcceptedApplicabilityRules`
- [tile-execution.asl](../../../../asl/block/model/dispatch/tile-execution.asl) — specialized weight, CUBE and Shared TLSU paths, then ordinary generated dispatch
- [tile-instruction-operands.asl](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — B.IOR base/stride binding
- [shared-tlsu.asl](../../../../asl/block/model/dispatch/shared-tlsu.asl) — `ExecuteBundleSharedTLSUOperation`
- [tlsu-layout-conversion.asl](../../../../asl/block/model/dispatch/tlsu-layout-conversion.asl) — `ExecuteBundleCubeTransportOperation`
- [shared-movement.asl](../../../../asl/tile/model/memory/shared-movement.asl) — regular Shared loads and stores
- [load-store.asl](../../../../asl/tile/model/memory/load-store.asl) — Local strided data effects and first-fault progress
- [stride.asl](../../../../asl/tile/model/memory/stride.asl) — `TileElementAddress`, `TileDenseRowBytes`
- [execution-mask-state.asl](../../../../asl/tile/model/execution/execution-mask-state.asl) — `BundleExecutionMaskActiveAt` and `BundleExecutionMaskDestinationValue`
- [weight-to-shared-execution.asl](../../../../asl/block/model/dispatch/weight-to-shared-execution.asl) — `BundleWeightTLOADBuildAndPublish`
- [weight-to-shared-schema.asl](../../../../asl/block/model/dispatch/weight-to-shared-schema.asl) — writer row ranges and 32-byte C0
- [weight-to-shared-gm.asl](../../../../asl/block/model/memory/weight-to-shared-gm.asl) — `BundleWeightTLOADCell`, `BundleWeightTLOADPreflightGM`
- [weight-to-shared-parameters.asl](../../../../asl/block/model/operands/weight-to-shared-parameters.asl) — packed B.IOR shape/start words

- [BSTART owner](../../../../asl/block/execution/BSTART.TLOAD.asl) — accepted composition and effective dimensions.
- [Local first-fault AVS](../../../../tests/asl/tile/memory-and-data-movement/regular/TLOAD/tile-fault-tload-partial-001.asl), [Shared parent AVS](../../../../tests/asl/tile/memory-and-data-movement/regular/TLOAD/tile-exec-tload-shared-parent-002.asl), [Weight K and padding AVS](../../../../tests/asl/block/model/memory/weight-to-shared-gm/block-exec-tload-weight-korder-padding-001.asl), [cooperative Weight AVS](../../../../tests/asl/block/model/dispatch/weight-to-shared-execution/block-state-tload-weight-cooperative-001.asl).
- **TLOAD-SHARED-COL.** A singleton Shared load with omitted LB2 uses
  ValidCol for its physical Col and the omitted dense byte row stride.
  [Shared dispatch](../../../../asl/block/model/dispatch/shared-tlsu.asl),
  [decoded omission AVS](../../../../tests/asl/block/execution/BSTART.TLOAD/block-exec-bstart-tload-shared-columns-001.asl).
- **TLOAD-CUBE-DIM-PRESENCE.** The CUBE guard uses effective B.DIM
  values, so omission and an explicit dimension of one are equivalent.
  [Normal transport guard](../../../../asl/block/model/dispatch/tlsu-layout-conversion.asl),
  [dimension AVS](../../../../tests/asl/block/model/dispatch/tlsu-layout-conversion/block-bound-tload-tstore-cube-dimensions-001.asl).
- **TLOAD-CUBE-B64-METADATA.** ND2M32 admits FP64, S64, and U64 through
  the double-CELL rule. ND2N8 also admits U64.
  [M32 b64 owner](../../../../asl/tile/model/shape/cube-double-cell.asl),
  [selector contract](../../../../asl/block/attributes/B.DATR.asl),
  [U64 transport AVS](../../../../tests/asl/block/model/dispatch/tlsu-layout-conversion/block-bound-cube-transport-u64-fence-001.asl).
