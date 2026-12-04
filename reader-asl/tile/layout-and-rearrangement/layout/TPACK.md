---
id: PTO-TILE-TPACK
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.SFU selects TEPL Mode 3 Function 23. Use a fresh U8, U16, U32 or U64
destination and Local numeric CUBE_M16 or CUBE_M32 source storage. Sources
use non-packed 8-, 16-, 32-bit carriers or 64-bit carriers in M32. Output
and sources share layout and valid row extent. The source word count is
ceil(valid source bits per row / 32). U8/U16/U32 produce 4/2/1 logical
columns per word. U64 pairs complete words in M32 and rejects an odd word
count.

Both sources have the same word count. The required B.IOR control is the
left byte count at [7:0] and the right count at [15:8]. Each count is 1..3
and the sum is at most four. Bits [63:32] are zero. Each selected byte must
be valid and defined in its containing element.

```asl
let participate = Bundle.participating;
let d = Bundle.local_target;
let n = Bundle.local_source0;
let g = Bundle.scalar_reg;
let w = TileElementBits(d.data_type);
let mask = Bundle.execution_mask;
let m = Bundle.local_source1;
```

## Operation

```asl
if !participate then return; end;
let src = Tile[n];
let right = Tile[m];
let control = GPR[g];
let left_count = UInt(control[7:0]);
let right_count = UInt(control[15:8]);
let src_bits = TileElementBits(src.data_type);
let words = (src.valid_cols * src_bits + 31) DIVRM 32;
var result = NewLocalTile(d);

for r = 0 to d.valid_rows - 1 do
    var pair: bits(64) = Zeros{64};
    for word = 0 to words - 1 do
        let active = Active(mask, r, word);
        var raw: bits(32) = Zeros{32};
        if active then
            let word_start = 4 * word;
            for b = 0 to left_count - 1 do
                raw[(8 * b) +: 8] = CellByte(src, r, word_start + b);
            end;
            for b = 0 to right_count - 1 do
                raw[(8 * (left_count + b)) +: 8] = CellByte(right, r, word_start + b);
            end;
        end;
        if w == 64 then
            let c = word DIVRM 2;
            let half = word MOD 2;
            if !active then
                let inactive = Inactive(mask, r, c);
                raw = inactive[(32 * half) +: 32];
            end;
            pair[(32 * half) +: 32] = raw;
            if half == 1 then result = PutElem(result, r, c, pair); end;
        else
            let group = 32 DIVRM w;
            for lane = 0 to group - 1 do
                let c = word * group + lane;
                let x = if active then raw[(w * lane) +: w]
                    else Inactive(mask, r, c);
                result = PutElem(result, r, c, x);
            end;
        end;
    end;
end;
PublishTile(d, Pad(result, Null));
```

A prepared writer target publishes only its assigned CELL range.

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/layout-and-rearrangement/layout/TPACK.asl)
- [Tile bundle dispatch](../../../../asl/block/model/dispatch/tile-execution.asl)
- [Closed CELL binding and result geometry](../../../../asl/block/model/dispatch/cell-rearrangement-schema.asl)
- [CELL source legality](../../../../asl/tile/model/legality/layout-rearrangement.asl)
- [Prepared value execution](../../../../asl/tile/model/execution/rearrangement-values.asl)
- [Raw CELL behavior and mask contract](../../../../asl/tile/model/execution/rearrangement.asl)
- [Focused AVS · tile-exec-tpack-fields-001](../../../../tests/asl/tile/layout-and-rearrangement/layout/TPACK/tile-exec-tpack-fields-001.asl)
- [Focused AVS · tile-exec-tpack-unpack-local64-002](../../../../tests/asl/tile/layout-and-rearrangement/layout/TPACK/tile-exec-tpack-unpack-local64-002.asl)

Each active mask coordinate is a raw source word index. On an
inactive word, ZERO/MERGE supplies exactly its result plane or
its group of logical destination elements. In M32 U64 distinct
low and high planes combine before one logical write. Padding
outside the result's valid shape remains undefined.
