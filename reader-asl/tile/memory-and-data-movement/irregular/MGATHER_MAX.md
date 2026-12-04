---
id: PTO-TILE-MGATHER-MAX
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.MGATHER.MAX selects TLSU Function 10. BSTART DataType
selects the memory element format. Accepted types are S32, S64, U32, and U64.
Only Local RowMajor, CUBE_M16 and CUBE_M32 Tile operands participate.
The IndexTile uses S32, U32, S64 or U64 byte displacements. Tile operands
share valid dimensions and layout, with independent physical descriptors.

The first B.IOT binds indices and values. It terminates the stream and
carries the destination unless a PredicateCELL ExecutionMask is present.
In that form the second, terminating B.IOT carries the PredicateCELL
and the destination.
ExecutionMask uses the admitted Local CUBE_M16 or CUBE_M32 form.
PE_MASK decides participation before the indexed operand, range,
destination, and memory checks. B.DIM LB0 and LB1 supply the valid
column and row counts and LB2 supplies the independent physical Col.
Omitted LB1 and LB2 are initialized to one.

The required first B.IOR binds the per-PE GM base at RegSrc0, with zero
giving base address zero. An unflagged first record with a nonzero
RegSrc1 or RegSrc2 selects the optional S64 MinIndex and MaxIndex;
the all-zero selector pair omits it. A flagged legacy first record
carries the GPR mask alongside the base. With both a descriptor and a
GPR ExecutionMask, the mask uses one final contiguous flagged B.IOR.
RegDst is zero.

The shared binding check reads the bounds from the participating PE
and faults with TileLegality if MinIndex > MaxIndex. The bounds
certify a nonwrapping half-open byte envelope
[Base + MinIndex, Base + MaxIndex + AccessBytes) for dependence analysis.
Each active lane still uses its own index. The binding check does not
compare individual displacements against the certificate. Absent or
incomparable ranges preserve conservative dependence handling.

```asl
let participate = Bundle.participating;
let t = DecodeTileType(Bundle.data_type);
let width = TileElementBits(t);
let bytes = width DIV 8;
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let i = Bundle.local_source0;
let base_reg = TLSU.base_reg;
let mask = Bundle.execution_mask;
let request = MemRequest(Bundle.memory_order, IntraCore, IndexedGeneratedRequest);
let n = Bundle.local_source1;
let d = Bundle.local_target;
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let signed_data = TileDataTypeIsSigned(t);
```

## Operation

The common preflight checks the closed binding schema, B.DATR,
descriptor geometry and active-coordinate definedness.
The destination is prepared before the footprint probes. A failed
probe discards its candidate and preserves already committed peer effects.

Compare the low DataType-width bits of both operands. Interpret S32
and S64 as signed, and U32 and U64 as unsigned.

All active lanes are probed for both read and write at their naturally
aligned effective addresses before the first RMW. Inactive coordinates
perform no index or value read, probe or event. The admitted occurrences
serialize in an implementation-defined order, including repeated
addresses. Every occurrence samples the value at its own turn and
contributes one indexed atomic event.
Active valid outputs receive the old element bits in DataType.
Inactive valid outputs use zero or the captured merge value. The complete physical
destination becomes defined, using the selected typed padding in the
physical tail. Null supplies zero in this path.

```asl
if !participate then return; end;
let index = Tile[i];
let base = PEGPR[CurrentPE, base_reg];
let signed_index = TileDataTypeIsSigned(index.data_type);
let source = Tile[n];
var tile = NewLocalTile(d);
var lanes = [];
for r = 0 to rows-1 do
    for c = 0 to cols-1 do
        if Active(mask, r, c) then
            let offset = Elem(index, r, c);
            let displacement = if signed_index then SInt(offset) else UInt(offset);
            let address = base + ToWord(displacement);
            let (ok, access) = ProbeAtomic(address, bytes, request);
            if !ok then return; end;
            let input = Elem(source, r, c)[0 +: width];
            Append(lanes, (r, c, access, input));
        end;
    end;
end;

for r = 0 to d.rows-1 do
    for c = 0 to d.cols-1 do
        if r < rows && c < cols && !Active(mask, r, c) then
            tile = PutElem(tile, r, c, Inactive(mask, r, c));
        else
            tile = PutElem(tile, r, c, PadBits(t, pad));
        end;
    end;
end;

for (r, c, access, input) in IndexedLaneOrder(lanes) do
    let (txn, old) = BeginAtomic(access);
    let previous = old[0 +: width];
    let choose_old = if signed_data then SInt(previous) > SInt(input)
                     else UInt(previous) > UInt(input);
    let result = if choose_old then previous else input;
    EndAtomic(txn, TRUE, ZeroExtend{PTO_XLEN}(result));
    tile = PutElem(tile, r, c, previous);
end;
PublishTile(d, tile);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/memory-and-data-movement/irregular/MGATHER_MAX.asl) and [Command owner](../../../../asl/block/execution/BSTART.MGATHER.MAX.asl) — selector, operand roles and accepted contract.
- [Bundle completion](../../../../asl/block/model/dispatch/tile-execution.asl) and [GM atom/red dispatch](../../../../asl/block/model/dispatch/tlsu-gm-atom-red.asl) — specialist dispatch, zero participation, type and descriptor checks, and destination candidate handling.
- [Range binding](../../../../asl/block/model/dispatch/scalar-schema.asl), [indexed address](../../../../asl/tile/model/memory/addressing.asl), and [ordering](../../../../asl/arch/memory-model/ordering.asl) — PTO-INDEXED-TLSU-RANGE-BINDING-001, PTO-INDEXED-TLSU-STRIDE-001 and PTO-ARCH-MEMORY-MODEL-RANGE-001.
- [Effect loop](../../../../asl/tile/model/memory/gm-atom-red-execution.asl) — `GMRunAtomicToValue`, snapshot, read/write probes, serialized events and physical definedness.
- [Type matrix and numeric clauses](../../../../asl/tile/model/memory/gm-atom-red.asl) — `GMAtomicResult` and accepted PTO-ATOM-RED clauses.
- [Memory access](../../../../asl/tile/model/memory/load-store.asl) and [atomicity](../../../../asl/arch/memory-model/atomicity.asl) — typed old-value decode (signed integers sign-extend in the model carrier), low-byte write, reservation invalidation and indexed atomic event provenance.
- [Canonical command decode AVS](../../../../tests/asl/block/execution/BSTART.MGATHER.MAX/block-decode-bstart-mgather-max-canonical-001.asl) and [decoded range/effect AVS](../../../../tests/asl/block/execution/BSTART.MGATHER.MAX/block-exec-bstart-mgather-max-range-001.asl) — base selector and per-PE range operands with memory effects.
- [Generation writer](../../../../asl/block/model/operands/local-generation-cube-writer-effects.asl) — complete candidate output and conditional generation commit.

Decision 1A compares the old GM element and Tile input at their declared
DataType width and signedness. The signed S32 example uses a zero-extended
carrier for `-1`, which the typed comparison interprets as negative.
[Indexed ATOM element-width AVS](../../../../tests/asl/tile/model/memory/gm-atom-red/tile-exec-gm-atom-width-001.asl).
