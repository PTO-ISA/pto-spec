---
id: PTO-TILE-TPREFETCH
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.TPREFETCH selects TLSU Function 3. The operation has implicit
participation PE0–PE3. It accepts optional B.DIM and one optional B.IOR
base/stride binding. Any B.IOT or B.IOS faults before preflight. DataType
codes 0–14, 16–20 and 24–28 select the admitted raw carrier or packed type.
B.DATR defaults to NORM and permits only the applicable Layout field.
The stride is measured in logical elements.

```asl
let t = DecodeTileType(Bundle.data_type);
let width = TileElementBits(t);
let bytes = if width == 4 then 1 else width DIV 8;
let rows = if LBPresent(1) then UInt(LB[1]) else 1;
let cols = if LBPresent(0) then UInt(LB[0]) else 1;
let physical_cols = if LBPresent(2) then UInt(LB[2]) else cols;
let have_ior = TLSU.ior_present;
let base_reg = TLSU.base_reg;
let stride_reg = TLSU.stride_reg;
let request = MemRequest(Bundle.memory_order, Private, PrefetchRequest);
```

Validate positive dimensions, a power-of-two physical Col at least
ValidCol, and the footprint bound before accessing any PE's memory.

## Operation

```asl
var accesses = [];
for pe = 0 to 3 do
    let base = if have_ior then PEGPR[pe, base_reg] else Zeros{PTO_XLEN};
    let stride = if have_ior then PEGPR[pe, stride_reg] else ToWord(physical_cols);
    for row = 0 to rows - 1 do
        for col = 0 to cols - 1 do
            let index = ToWord(row * UInt(stride) + col);
            let offset = if width == 4 then UInt(index) DIV 2 else UInt(index) * bytes;
            let address = base + ToWord(offset);
            let (ok, access) = ProbeMem(address, bytes, bytes, FALSE, request);
            if !ok then return; end;
            Append(accesses, (access, pe));
        end;
    end;
end;

for (access, pe) in accesses do
    RecordPrefetch(access, pe);
end;
```

An encoded zero stride repeats rows. Packed types produce one
containing-byte event per logical element, including two events where
two coordinates share a byte. A failed probe leaves the complete
four-PE attempt without memory events. Recovery starts preflight again.
A successful event carries the issuing PE, translated address, byte
width, loaded bytes, and block aq/rl order. The operation has no Tile
destination.

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner, PTO-TPREFETCH-FOOTPRINT-001](../../../../asl/tile/memory-and-data-movement/regular/TPREFETCH.asl) and [command owner, PTO-BSTART-TPREFETCH-MEMORY-001](../../../../asl/block/execution/BSTART.TPREFETCH.asl) — complete footprint, dimension and stride defaults, event-only result.
- [Block entry](../../../../asl/block/model/dispatch/tlsu-prefetch.asl) — `BundleTPREFETCHDimensionsLegal`, `ExecuteBundleTPREFETCHOperation`. The common physical-column resolver falls back to ValidCol.
- [Core footprint](../../../../asl/tile/model/memory/gather-scatter.asl#L142) — `TPREFETCHCore` captures all translated addresses before effect. [Indexed addressing](../../../../asl/tile/model/memory/addressing.asl#L32), [prefetch load-event classification](../../../../asl/arch/memory-model/atomicity.asl#L237).
- The U16 witness gives four private stride pairs, sixteen acquire loads and zero allocated Tile capacity. The fault witness checks zero events on a failing footprint. [Typed footprint AVS](../../../../tests/asl/block/execution/BSTART.TPREFETCH/block-exec-bstart-tprefetch-footprint-001.asl), [fault AVS](../../../../tests/asl/block/execution/BSTART.TPREFETCH/block-fault-bstart-tprefetch-range-preflight-001.asl), [defaults AVS](../../../../tests/asl/block/execution/BSTART.TPREFETCH/block-bound-bstart-tprefetch-defaults-001.asl).
