---
id: PTO-TILE-TMOV
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.TMOV selects TLSU Function 2. The Local-to-Local form binds one
source and one destination through B.IOT. Their capacity, layout, physical
pitch and valid shape agree. A Shared form binds one Local role through
B.IOT and the opposite Shared role through B.IOS. PE_MASK gates transfers
and does not select or subdivide source coordinates. An omitted LB0, LB1 or
LB2 has effective value one.

Local-to-Shared uses the ordinary layout or B.DATR M322ND/M162ND (24/25)
with DTYPE_NONE to normalize CUBE storage to RowMajor ND. A singleton
writes the complete parent. Multiple PEs require B.ASSEMBLE with explicit
writer ranges and publish at a successful LAST. One generation uses a
single movement mode. Shared-to-Local uses the ordinary layout or B.DATR
ND2M32/ND2M16 (21/22) with DTYPE_NONE to convert published RowMajor ND to
CUBE. A Shared source waits for whole-parent readiness and publication
before Local allocation. An ordinary Shared source may carry an explicit
B.SUBVIEW. Ordinary extraction preserves the source view's definedness
and copies its defined physical padding. ND-to-CUBE takes either the whole
parent or one per-PE contiguous subview of exactly 32 or 16 physical rows.

The transfer preserves the source backing type and copies raw bits. BSTART
DataType supplies the transfer carrier interpretation, with DTYPE_NONE
inferring it from the source. Type compatibility and capacity checks belong
to preflight. For ND-to-CUBE, LB0 and LB1 must match the fragment's valid
dimensions. Effective LB2=1 requests capacity-derived physical columns; any
other legal LB2 equals that count. Derived pitch must match the Shared
parent. ND-to-CUBE excludes B.ASSEMBLE and both Shared conversions exclude
ExecutionMask.

```asl
let participate = Bundle.participating;
let from_shared = Move.shared_source_present;
let to_shared = Move.shared_target_present;
let shared = from_shared || to_shared;
let shared_active = if shared then Move.shared_mask != '0000' else FALSE;
let n = if !from_shared then Bundle.local_source0 else None;
let d = if !to_shared then Bundle.local_target else None;
let sn = if from_shared then Move.shared_source else None;
let sd = if to_shared then Move.shared_target else None;
let layout_code = if Bundle.datr_present then UInt(Bundle.layout_code) else 0;
let to_nd = to_shared && (layout_code == 24 || layout_code == 25);
let to_cube = from_shared && (layout_code == 21 || layout_code == 22);
let view = to_cube && Move.subview_present;
let offset = if view then Move.subview_cell_offset else 0;
let cube_rows = if layout_code == 21 then 32 else 16;
let mask = Bundle.execution_mask;
```

## Operation

```asl
if shared && !shared_active then return; end;
if !participate then
    if shared_active then CompleteSharedBindings(); end;
    return;
end;
// Every role, view, writer range and shape has passed form-specific preflight.
if to_shared then
    let src = Tile[n];
    var result = NewSharedTile(sd);
    if to_nd then
        for r = 0 to src.valid_rows - 1 do
            for c = 0 to src.valid_cols - 1 do
                result = PutElem(result, r, c, Elem(src, r, c));
            end;
        end;
        result = Pad(result, Null);
    else
        result = CopyTilePayload(result, src);
    end;
    PublishTile(sd, result);
elsif from_shared then
    let src = SharedTile[sn];
    var result = NewLocalTile(d);
    if to_cube then
        let row_bytes = (src.cols * TileElementBits(src.data_type) + 7) DIVRM 8;
        let first = (128 * offset) DIVRM row_bytes;
        let rows = Min(cube_rows, Max(0, src.valid_rows - first));
        for r = 0 to rows - 1 do
            for c = 0 to src.valid_cols - 1 do
                result = PutElem(result, r, c, Elem(src, first + r, c));
            end;
        end;
        result = Pad(result, Null);
    else
        // Copy raw payload bits and each source slot's definedness by physical
        // row and column. Preserve per-row packed padding and the slack lane.
        // Undefined source slots remain undefined.
        result = CopyTilePayload(result, src);
        let source_valid_defined =
            src.defined_valid_elements == src.valid_rows * src.valid_columns;
        result.contents_defined = source_valid_defined &&
            result.defined_valid_elements == result.valid_rows * result.valid_cols;
    end;
    PublishTile(d, result);
else
    let src = Tile[n];
    var result = CopyTilePayload(NewLocalTile(d), src);
    for r = 0 to d.valid_rows - 1 do
        for c = 0 to d.valid_cols - 1 do
            if !Active(mask, r, c) then
                result = PutElem(result, r, c, Inactive(mask, r, c));
            end;
        end;
    end;
    PublishTile(d, result);
end;
if shared_active then CompleteSharedBindings(); end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/layout-and-rearrangement/layout/TMOV.asl)
- [Tile bundle dispatch](../../../../asl/block/model/dispatch/tile-execution.asl)
- [Accepted BSTART and Shared forms](../../../../asl/block/execution/BSTART.TMOV.asl)
- [ExecuteBundleSharedTLSUOperation](../../../../asl/block/model/dispatch/shared-tlsu.asl)
- [Local and ordinary Shared value copies](../../../../asl/tile/model/memory/shared-movement.asl)
- [Prepared Shared extraction results](../../../../asl/tile/model/memory/shared-movement-values.asl)
- [Confirmed ordinary Shared TMOV decisions](../../../STAGE_3.md#confirmed-tmov-decisions)
- [Normalized CUBE-to-Shared ND writer schema](../../../../asl/block/model/dispatch/shared-tmov-cube-to-nd.asl)
- [Normalize valid CUBE logical coordinates](../../../../asl/tile/model/memory/shared-cube-to-nd.asl)
- [ND-to-CUBE per-PE fragment, exact geometry and commit](../../../../asl/block/model/dispatch/shared-tmov-nd-to-cube.asl)
- [ND-to-CUBE zero and undefined tail](../../../../asl/tile/model/memory/shared-nd-to-cube.asl)
- [Shared readiness, raw reads and physical tail fallback](../../../../asl/tile/model/state/shared-registers.asl)
- [Writer request and generation commit](../../../../asl/block/model/operands/shared-generation.asl)
- [Focused AVS · tile-exec-tmov-defined-001](../../../../tests/asl/tile/layout-and-rearrangement/layout/TMOV/tile-exec-tmov-defined-001.asl)
- [Focused AVS · block-exec-shared-tmov-cube-to-nd-actual-pe-001](../../../../tests/asl/block/model/dispatch/shared-tmov-cube-to-nd/block-exec-shared-tmov-cube-to-nd-actual-pe-001.asl)
- [Focused AVS · block-exec-shared-tmov-nd-to-cube-four-pe-gpr-ranges-001](../../../../tests/asl/block/model/dispatch/shared-tmov-nd-to-cube/block-exec-shared-tmov-nd-to-cube-four-pe-gpr-ranges-001.asl)
- [Focused AVS · block-exec-shared-tmov-nd-to-cube-valid-tails-packed-001](../../../../tests/asl/block/model/dispatch/shared-tmov-nd-to-cube/block-exec-shared-tmov-nd-to-cube-valid-tails-packed-001.asl)
- [Focused AVS · block-state-shared-tmov-nd-to-cube-wait-last-use-retry-001](../../../../tests/asl/block/model/dispatch/shared-tmov-nd-to-cube/block-state-shared-tmov-nd-to-cube-wait-last-use-retry-001.asl)

ND-to-CUBE Pad(Null) writes raw zero to the physical tail and
leaves those slots undefined, as TMOVSharedNDToCubeToValue does. The
ordinary Shared extraction path copies raw source bits and definedness,
including defined physical padding, while preserving undefined slots. The source
starts at byte offset 128 × offset, which must be divisible by
the ND row stride. The selected source footprint and Local
allocation have equal byte size. Shared reads leave the backing
payload intact. A PE excluded by a nonempty Shared mask completes
its installed binding without a payload transfer. Successful
participating attempts complete their Shared bindings after the
transfer. Faults roll back only the
current PE attempt. CUBE-to-Shared normalizes only valid coordinates
into the agreed RowMajor pitch; placement follows the bound writer
interval and whole-parent publication rule.

Reconciled ordinary Shared extraction. Decision 1B copies defined physical
padding from the selected parent or subview and preserves undefined
slots. Decision 2A derives aggregate definedness from each participating
PE's own valid rectangle. PE_MASK gates which PEs receive a result.

The owning value model performs a raw payload and definedness-preserving
copy for both whole-parent and ordinary subview extraction. Packed shapes
copy each physical row through its mapped columns and preserve the separate
slack lane, so a valid last-row element is not displaced by row padding. It counts
defined elements in the destination valid rectangle and publishes
contents_defined only when that rectangle is fully defined. A selected
mask of 1000 therefore publishes a fully defined Local result when that
PE's selected subview valid rectangle is fully defined. The explicit
ND-to-CUBE path remains separate and continues to write raw-zero,
undefined physical tails.
