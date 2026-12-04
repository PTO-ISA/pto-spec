---
id: PTO-TILE-TSHUF
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.SFU selects TEPL Mode 3 Function 22. Source and destination share
CUBE_M16 or CUBE_M32 layout, backing type and valid shape. The U32 control
Tile supplies one control per source raw 32-bit word and valid row. The
required B.IOR gives mode in bits [7:0] (0 UP, 1 DOWN, 2 BFLY, 3 IDX),
segment code [15:8] (0..4 means widths 2, 4, 8, 16, 32), and boundary
policy [23:16] (0 keep the current row, 1 zero). M16 excludes width 32.
Bits [63:32] must be zero. Each per-row, per-word control uses its low five
bits. The two halves of an M32 64-bit element use independent controls.

```asl
let participate = Bundle.participating;
let d = Bundle.local_target;
let n = Bundle.local_source0;
let m = Bundle.local_source1;
let g = Bundle.scalar_reg;
let w = TileElementBits(d.data_type);
let cell_rows = if d.layout == CUBE_M32 then 32 else 16;
let words_per_element = if w == 64 then 2 else 1;
let mask = Bundle.execution_mask;
```

## Operation

```asl
if !participate then return; end;
let src = Tile[n];
let controls = Tile[m];
let control = GPR[g];
let mode = UInt(control[7:0]);
let segment = UInt(LSL(Zeros{6} + 1, 1 + UInt(control[15:8])));
let zero_boundary = UInt(control[23:16]) == 1;
var result = NewLocalTile(d);

for r = 0 to d.valid_rows - 1 do
    let lane = r MOD cell_rows;
    let within = lane MOD segment;
    let segment_start = r - within;
    for c = 0 to d.valid_cols - 1 do
        var value: bits(w) = Zeros{w};
        if Active(mask, r, c) then
            let first_word = (c * w) DIVRM 32;
            for half = 0 to words_per_element - 1 do
                let raw = Elem(controls, r, first_word + half);
                let b = UInt(raw[4:0]);
                let slot = if mode == 0 then within - b
                    else if mode == 1 then within + b
                    else if mode == 2 then UInt(ToWord(within) XOR ToWord(b))
                    else b MOD segment;
                let candidate = segment_start + slot;
                let in_bounds = slot >= 0 && slot < segment &&
                    candidate < d.valid_rows;
                if in_bounds || !zero_boundary then
                    let source_row = if in_bounds then candidate else r;
                    let x = Elem(src, source_row, c);
                    if w == 64 then value[(32 * half) +: 32] = x[(32 * half) +: 32];
                    else value = x;
                    end;
                end;
            end;
        else
            value = Inactive(mask, r, c);
        end;
        result = PutElem(result, r, c, value);
    end;
end;
PublishTile(d, Pad(result, Null));
```

A prepared writer target publishes only its assigned CELL range.

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/layout-and-rearrangement/layout/TSHUF.asl)
- [Tile bundle dispatch](../../../../asl/block/model/dispatch/tile-execution.asl)
- [Closed CELL binding and result geometry](../../../../asl/block/model/dispatch/cell-rearrangement-schema.asl)
- [CELL source legality](../../../../asl/tile/model/legality/layout-rearrangement.asl)
- [Prepared value execution](../../../../asl/tile/model/execution/rearrangement-values.asl)
- [Raw CELL behavior and mask contract](../../../../asl/tile/model/execution/rearrangement.asl)
- [Focused AVS · tile-exec-tshuf-bfly-001](../../../../tests/asl/tile/layout-and-rearrangement/layout/TSHUF/tile-exec-tshuf-bfly-001.asl)
- [Focused AVS · tile-exec-tshuf-local64-002](../../../../tests/asl/tile/layout-and-rearrangement/layout/TSHUF/tile-exec-tshuf-local64-002.asl)

The shuffle changes row within the current segment and preserves
logical column and bit-plane position. A partial last segment
checks the candidate against the valid row extent. ZERO boundary
lanes perform no source payload read, and an inactive logical
destination does not read either index control or selected source.
