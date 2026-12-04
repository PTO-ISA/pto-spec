---
id: PTO-TILE-TGATHER
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.SFU selects TEPL Mode 3 Function 15. One terminating Local B.IOT
binds the value Tile, row IndexTile, and a fresh destination. Both values
and destination have the same non-packed 8-, 16-, 32-, or 64-bit transfer
type. Indices are S16/U16, S32/U32, or S64/U64. Signed indices must be
nonnegative in addition to the unsigned upper bound. LB0 gives the
destination valid width, LB1 defaults to one, and LB2 defaults to the valid
width. The prepared layout determines physical placement. These forms have
no applicable ExecutionMask.

The IndexTile matches the destination valid rectangle; the value Tile has
at least the required columns. Only selected value elements must be
defined.

```asl
let participate = Bundle.participating;
let d = Bundle.local_target;
let n = Bundle.local_source0;
let m = Bundle.local_source1;
```

## Operation

```asl
if !participate then return; end;
// The complete index footprint has passed preflight.
let src = Tile[n];
let idx = Tile[m];
var result = NewLocalTile(d);

for r = 0 to d.valid_rows - 1 do
    for c = 0 to d.valid_cols - 1 do
        let k = UInt(Elem(idx, r, c));
        result = PutElem(result, r, c, Elem(src, k, c));
    end;
end;
PublishTile(d, Pad(result, Null));
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/irregular-and-complex/layout/TGATHER.asl)
- [Tile bundle dispatch](../../../../asl/block/model/dispatch/tile-execution.asl)
- [Indexed row shape, range and definedness](../../../../asl/tile/model/legality/indexed-rearrangement.asl)
- [Raw logical gather and scatter](../../../../asl/tile/model/execution/indexed-rearrangement.asl)
- [Accepted mask applicability](../../../../asl/tile/model/legality/execution-mask-source-schema.asl)
- [Focused AVS · tile-exec-tgather-stage2-decoded-001](../../../../tests/asl/tile/irregular-and-complex/layout/TGATHER/tile-exec-tgather-stage2-decoded-001.asl)
- [Focused AVS · tile-bound-tgather-negative-001](../../../../tests/asl/tile/irregular-and-complex/layout/TGATHER/tile-bound-tgather-negative-001.asl)

The accepted mnemonic clause moves raw value bits, including
noncanonical numeric carriers. Stale metadata referring to
value encoding validation does not apply to the moved value;
pinned preflight inspects index encodings and source definedness.
The shared ExecutionMask applicability clause excludes this
indexed form. Zero participation leaves both sources and
the destination state unchanged.
