---
id: PTO-TILE-MGATHER-MASK
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.MGATHER.MASK selects TLSU Function 6.

The first B.IOT binds IndexTile and the U8 operation MaskTile. The
terminating B.IOT binds the destination. Without a PredicateCell
ExecutionMask these roles occupy the same B.IOT. With that carrier,
the second B.IOT carries the PredicateCell ExecutionMask and the destination.

BSTART DataType selects raw B8-NP, B16, B32, B64 or packed four-bit
carriers. The Local operands share RowMajor, CUBE_M16 or CUBE_M32 layout
and keep independent physical geometry. LB0, LB1 and LB2 describe
the destination as ValidCol, ValidRow and physical Col. Omitted LB1
and LB2 each default to one. Omitted B.DATR selects RowMajor and Null
padding.
The transaction rectangle comes from the IndexTile valid shape and
matches the transfer rectangle, with twice as many data columns for
packed four-bit. Each index has the backing type S32, U32, S64 or U64.

Shared preflight checks the operation MaskTile in index coordinates.
It is ordinary numeric U8 in RowMajor and can also be U8 PredicateCell
in CUBE. Each ExecutionMask-active predicate must be defined and
exactly 0x00 or 0x01. One predicate controls the whole packed byte pair.

```asl
let participate = Bundle.participating;
let t = DecodeTileType(Bundle.data_type);
let width = TileElementBits(t);
let packed = width == 4;
let bytes = if packed then 1 else width DIV 8;
let indices = Bundle.local_source0;
let execution_mask = Bundle.execution_mask;
let base_reg = TLSU.base_reg;
let min_reg = IndexedTLSU.min_reg;
let max_reg = IndexedTLSU.max_reg;
let has_range = !IndexedTLSU.first_mask_present &&
    (min_reg != 0 || max_reg != 0);
let request = MemRequest(Bundle.memory_order, IntraCore, IndexedGeneratedRequest);
let d = Bundle.local_target;
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let predicate_source = Bundle.local_source1;
```

The first B.IOR supplies the private base selector and has zero RegDst.
A first-record ExecMaskPresent selects the legacy Base-plus-GPR-mask
form. Otherwise selectors (0, 0) omit the range. To combine a range
with a GPR ExecutionMask, a final, immediately following B.IOR carries
that mask with ExecMaskPresent set and zero RegSrc2 and RegDst.

When `participate && has_range`, shared scalar-binding preflight reads
full-width signed `SInt(PEGPR[CurrentPE, min_reg])` and
`SInt(PEGPR[CurrentPE, max_reg])`. Min greater than Max raises
TileLegality before this PE's memory or destination effects. Software
certifies each enabled access start and a nonwrapping byte interval
`[UInt(base) + min, UInt(base) + max + bytes)`. The interval informs
conflict analysis. Effective addresses come from IndexTile and receive
no per-element certificate check.

## Operation

```asl
if !participate then return; end;

let base = PEGPR[CurrentPE, base_reg];
let index = Tile[indices];
let signed_index = TileDataTypeIsSigned(index.data_type);
let predicate = Tile[predicate_source];

var entries = [];
for row = 0 to index.valid_rows - 1 do
    for col = 0 to index.valid_cols - 1 do
        if Active(execution_mask, row, col) &&
           Elem(predicate, row, col) == '00000001' then
            let x = Elem(index, row, col);
            let offset = if signed_index then SInt(x) else UInt(x);
            let address = base + ToWord(offset);
            let (ok, access) =
                ProbeMem(address, bytes, bytes, FALSE, request);
            if !ok then return; end;
            Append(entries, (row, col, access));
        end;
    end;
end;

var result = NewLocalTile(d);
let fill = PadBits(t, pad);
for row = 0 to d.rows - 1 do
    for col = 0 to d.cols - 1 do
        var value = fill;
        if row < d.valid_rows && col < d.valid_cols then
            let index_col = if packed then col DIV 2 else col;
            if !Active(execution_mask, row, index_col) then
                value = Inactive(execution_mask, row, col);
            end;
        end;
        result = PutElem(result, row, col, value);
    end;
end;
for (row, col, access) in entries do
    let raw = MemRead(access);
    if packed then
        result = PutElem(result, row, 2 * col, raw[3:0]);
        result = PutElem(result, row, 2 * col + 1, raw[7:4]);
    else
        result = PutElem(result, row, col, raw[0 +: width]);
    end;
end;
PublishTile(d, result);
```

The IndexTile value is a byte displacement. Base addition wraps at 64
bits. Each access uses little-endian bytes
and alignment equal to its byte width. A probe fault suppresses all
transfer events and writes for the current PE. Prior peer effects remain.
Success publishes a fully defined physical destination once. Null fills
with defined zero bits in this path. An operation-predicate zero in an
ExecutionMask-active lane leaves the fill value. An ExecutionMask-inactive
valid element instead follows ZERO or MERGE.

## Internal reconciliation

<!-- NOT FOR MANUAL -->

- Mnemonic owner [`MGATHER_MASK.asl`](../../../../asl/tile/memory-and-data-movement/irregular/MGATHER_MASK.asl).
  [`BSTART.MGATHER.MASK.asl`](../../../../asl/block/execution/BSTART.MGATHER.MASK.asl) owns the BSTART
  encoding and the command-local schema. TLSU Function 6 matches the
  pinned catalog and the specialized dispatch.
- Semantic entry follows [`tile-execution.asl`](../../../../asl/block/model/dispatch/tile-execution.asl)
  to `ExecuteBundleMGATHERMASKOperation` in
  [`tlsu-mgather-mask.asl`](../../../../asl/block/model/dispatch/tlsu-mgather-mask.asl).
  The working-result and writer-generation branches reach `MGATHER_MASKToValue`
  in [`gather-scatter-values.asl`](../../../../asl/tile/model/memory/gather-scatter-values.asl).
  The physical writes set definedness, including the explicit Null fill.
  Allocation and writer readiness occur at the shared preflight boundary.
- [`addressing.asl`](../../../../asl/tile/model/memory/addressing.asl)
  supplies `TileMemoryByteDisplacementAddress`; the separate
  `TileIndexedTLSUByteIntervalFromDescriptor` uses mathematical integers.
  [`load-store.asl`](../../../../asl/tile/model/memory/load-store.asl)
  preflights the existing byte widths. Indexed events carry IntraCore scope
  and the B.CATR memory order. PE selection, first fault, context restoration
  and bundle retirement remain shared.
- **Omitted LB2.** The raw indexed command uses effective Col=1
  on omission. Canonical macros emit their explicit physical Col.
  [Effective dimension owner](../../../../asl/block/model/schema/dimensions.asl),
  [macro owner](../../../../asl/arch/overview/instruction-classification.asl).
- **Range binding.** The first B.IOR binds Base and the optional signed range.
  Its legacy flagged form carries the GPR mask with Base. When both range and
  a GPR mask are present, a contiguous final flagged record binds the mask.
  [Binding owner](../../../../asl/block/model/dispatch/scalar-schema.asl),
  [combined decoded witness](../../../../tests/asl/block/execution/BSTART.MGATHER/block-exec-bstart-mgather-range-gpr-mask-001.asl).
- **Operation predicate.** The independent ExecutionMask gates
  operation MaskTile validation and use in index coordinates.
  [Predicate preflight](../../../../asl/tile/model/legality/predicate-carriers.asl).
  Gather applies ZERO or MERGE to ExecutionMask-inactive output and
  PadValue to active zero-predicate output. The decoded dual-mask
  witness distinguishes these cases with nonzero padding.
- Focused AVS source review: [`block-exec-bstart-mgather-mask-dual-mask-bundle-001`](../../../../tests/asl/block/execution/BSTART.MGATHER.MASK/block-exec-bstart-mgather-mask-dual-mask-bundle-001.asl),
  [`block-fault-bstart-mgather-mask-enabled-lane-preflight-001`](../../../../tests/asl/block/execution/BSTART.MGATHER.MASK/block-fault-bstart-mgather-mask-enabled-lane-preflight-001.asl),
  [`block-fault-bstart-mgather-mask-all-off-range-001`](../../../../tests/asl/block/execution/BSTART.MGATHER.MASK/block-fault-bstart-mgather-mask-all-off-range-001.asl),
  [`block-exec-bstart-mgather-mask-range-001`](../../../../tests/asl/block/execution/BSTART.MGATHER.MASK/block-exec-bstart-mgather-mask-range-001.asl),
  [`block-exec-bstart-mgather-mask-packed-001`](../../../../tests/asl/block/execution/BSTART.MGATHER.MASK/block-exec-bstart-mgather-mask-packed-001.asl).
