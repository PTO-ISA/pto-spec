---
id: PTO-TILE-TSCATTER
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.SFU selects TEPL Mode 3 Function 16. One terminating Local B.IOT
binds the value Tile, row IndexTile, and a fresh destination. Both values
and destination have the same non-packed 8-, 16-, 32-, or 64-bit transfer
type. Indices are S16/U16, S32/U32, or S64/U64. Signed indices must be
nonnegative in addition to the unsigned upper bound. LB0 gives the
destination valid width, LB1 defaults to one, and LB2 defaults to the valid
width. The prepared layout determines physical placement. These forms have
no applicable ExecutionMask.

The sources have equal valid shape. The destination has the same valid
width. Every source element must be defined and two indices in the same
column must never select the same destination row.

```asl
let participate = Bundle.participating;
let d = Bundle.local_target;
let n = Bundle.local_source0;
let m = Bundle.local_source1;
let w = TileElementBits(d.data_type);
```

## Operation

```asl
if !participate then return; end;
// The complete index footprint has passed preflight.
let src = Tile[n];
let idx = Tile[m];
var result = NewLocalTile(d);

result = Pad(result, Zero);
for r = 0 to d.valid_rows - 1 do
    for c = 0 to d.valid_cols - 1 do
        result = PutElem(result, r, c, Zeros{w});
    end;
end;
for r = 0 to src.valid_rows - 1 do
    for c = 0 to src.valid_cols - 1 do
        let k = UInt(Elem(idx, r, c));
        result = PutElem(result, k, c, Elem(src, r, c));
    end;
end;
PublishTile(d, result);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/irregular-and-complex/layout/TSCATTER.asl)
- [Tile bundle dispatch](../../../../asl/block/model/dispatch/tile-execution.asl)
- [Indexed row shape, range and definedness](../../../../asl/tile/model/legality/indexed-rearrangement.asl)
- [Raw logical gather and scatter](../../../../asl/tile/model/execution/indexed-rearrangement.asl)
- [Accepted mask applicability](../../../../asl/tile/model/legality/execution-mask-source-schema.asl)
- [Focused AVS · tile-exec-tscatter-stage2-decoded-001](../../../../tests/asl/tile/irregular-and-complex/layout/TSCATTER/tile-exec-tscatter-stage2-decoded-001.asl)
- [Focused AVS · tile-bound-tscatter-duplicate-001](../../../../tests/asl/tile/irregular-and-complex/layout/TSCATTER/tile-bound-tscatter-duplicate-001.asl)

The accepted mnemonic clause moves raw value bits, including
noncanonical numeric carriers. Stale metadata referring to
value encoding validation does not apply to the moved value;
pinned preflight inspects index encodings and source definedness.
The shared ExecutionMask applicability clause excludes this
indexed form. Zero participation leaves both sources and
the destination state unchanged.
