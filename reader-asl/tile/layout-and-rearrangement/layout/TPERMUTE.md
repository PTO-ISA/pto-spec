---
id: PTO-TILE-TPERMUTE
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.SFU selects TEPL Mode 3 Function 21. Both Local data sources and the
fresh result have the same backing type and valid geometry in CUBE_M16 or
CUBE_M32. The two data sources may alias. The distinct Local U8 index Tile provides one index per valid
result byte. Each index selects one byte from either source's corresponding
CELL row slice. In M32 that slice is four bytes; in M16 it is eight. An M32
64-bit element spans two such slices. An index for an active byte must fall
within the two slices and select a defined, valid source byte.

```asl
let participate = Bundle.participating;
let d = Bundle.local_target;
let n = Bundle.local_source0;
let m = Bundle.local_source1;
let i = Bundle.local_source2;
let w = TileElementBits(d.data_type);
let slice = if d.layout == CUBE_M32 then 4 else 8;
let byte_cols = (d.valid_cols * w + 7) DIVRM 8;
let mask = Bundle.execution_mask;
```

## Operation

```asl
if !participate then return; end;
let left = Tile[n];
let right = Tile[m];
let indices = Tile[i];
var result = NewLocalTile(d);
for r = 0 to d.valid_rows - 1 do
    for b = 0 to byte_cols - 1 do
        let first_col = (8 * b) DIVRM w;
        let first_active = Active(mask, r, first_col);
        let second_active = w == 4 && first_col + 1 < d.valid_cols &&
            Active(mask, r, first_col + 1);
        if first_active || second_active then
            let selector = UInt(Elem(indices, r, b));
            let base = (b DIVRM slice) * slice;
            let source = if selector < slice then left else right;
            result = PutCellByte(result, r, b,
                CellByte(source, r, base + (selector MOD slice)));
        end;
    end;
    for c = 0 to d.valid_cols - 1 do
        if !Active(mask, r, c) then
            result = PutElem(result, r, c, Inactive(mask, r, c));
        end;
    end;
end;
PublishTile(d, Pad(result, Null));
```

A prepared writer target publishes only its assigned CELL range.

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/layout-and-rearrangement/layout/TPERMUTE.asl)
- [Tile bundle dispatch](../../../../asl/block/model/dispatch/tile-execution.asl)
- [Closed CELL binding and result geometry](../../../../asl/block/model/dispatch/cell-rearrangement-schema.asl)
- [CELL source legality](../../../../asl/tile/model/legality/layout-rearrangement.asl)
- [Prepared value execution](../../../../asl/tile/model/execution/rearrangement-values.asl)
- [Raw CELL behavior and mask contract](../../../../asl/tile/model/execution/rearrangement.asl)
- [Focused AVS · tile-exec-tpermute-byte-table-001](../../../../tests/asl/tile/layout-and-rearrangement/layout/TPERMUTE/tile-exec-tpermute-byte-table-001.asl)
- [Focused AVS · tile-exec-tpermute-local64-002](../../../../tests/asl/tile/layout-and-rearrangement/layout/TPERMUTE/tile-exec-tpermute-local64-002.asl)

In a packed four-bit pair, the containing-byte read is required
when either logical destination nibble is active. Inactive nibbles
still take the saved merge or zero value. Other full-width elements
apply the logical element mask to each of their bytes. Complete index
and referenced-byte preflight precedes use of the prepared result.
