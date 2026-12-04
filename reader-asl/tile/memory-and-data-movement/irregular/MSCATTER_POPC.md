---
id: PTO-TILE-MSCATTER-POPC
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.MSCATTER.POPC selects TLSU Function 27. BSTART DataType
selects the memory element format. Accepted types are U32 only.
Only Local RowMajor, CUBE_M16 and CUBE_M32 Tile operands participate.
The IndexTile uses S32, U32, S64 or U64 byte displacements. Tile operands
share valid dimensions and layout, with independent physical descriptors.

The single terminating B.IOT binds the indices. In the PredicateCELL
ExecutionMask form its second source supplies the mask. There is no
ValueTile or Tile destination.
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
```

## Operation

The common preflight checks the closed binding schema, B.DATR,
descriptor geometry and active-coordinate definedness.
A failed probe exits the current PE's request before any atomic event
or store from it. Earlier committed peer effects remain.

All active lanes are probed for both read and write at their naturally
aligned effective addresses before the first RMW. Inactive coordinates
perform no index or value read, probe or event. The admitted occurrences
serialize in an implementation-defined order, including repeated
addresses. Every occurrence samples the value at its own turn and
contributes one indexed atomic event.
Each active index adds one modulo 2^32. The GM access is an unpacked
U32 word.

```asl
if !participate then return; end;
let index = Tile[i];
let base = PEGPR[CurrentPE, base_reg];
let signed_index = TileDataTypeIsSigned(index.data_type);
var lanes = [];
for r = 0 to rows-1 do
    for c = 0 to cols-1 do
        if Active(mask, r, c) then
            let offset = Elem(index, r, c);
            let displacement = if signed_index then SInt(offset) else UInt(offset);
            let address = base + ToWord(displacement);
            let (ok, access) = ProbeAtomic(address, bytes, request);
            if !ok then return; end;
            Append(lanes, access);
        end;
    end;
end;

for access in IndexedLaneOrder(lanes) do
    let (txn, old) = BeginAtomic(access);
    let previous = old[width-1:0];
    let result = previous + 1;
    EndAtomic(txn, TRUE, ZeroExtend{PTO_XLEN}(result));
end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/memory-and-data-movement/irregular/MSCATTER_POPC.asl) and [Command owner](../../../../asl/block/execution/BSTART.MSCATTER.POPC.asl) — selector, operand roles and accepted contract.
- [Bundle completion](../../../../asl/block/model/dispatch/tile-execution.asl) and [GM atom/red dispatch](../../../../asl/block/model/dispatch/tlsu-gm-atom-red.asl) — specialist dispatch, zero participation, type and descriptor checks, and source-only binding.
- [Range binding](../../../../asl/block/model/dispatch/scalar-schema.asl), [indexed address](../../../../asl/tile/model/memory/addressing.asl), and [ordering](../../../../asl/arch/memory-model/ordering.asl) — PTO-INDEXED-TLSU-RANGE-BINDING-001, PTO-INDEXED-TLSU-STRIDE-001 and PTO-ARCH-MEMORY-MODEL-RANGE-001.
- [Effect loop](../../../../asl/tile/model/memory/gm-atom-red-execution.asl) — `GM_RED_POPC`, snapshot, read/write probes, serialized events.
- [Type matrix and numeric clauses](../../../../asl/tile/model/memory/gm-atom-red.asl) — `GM_RED_POPC in the effect loop` and accepted PTO-ATOM-RED clauses.
- [Memory access](../../../../asl/tile/model/memory/load-store.asl) and [atomicity](../../../../asl/arch/memory-model/atomicity.asl) — typed old-value decode, low-byte write, reservation invalidation and indexed atomic event provenance.
- [Canonical command decode AVS](../../../../tests/asl/block/execution/BSTART.MSCATTER.POPC/block-decode-bstart-mscatter-popc-canonical-001.asl) and [decoded range/effect AVS](../../../../tests/asl/block/execution/BSTART.MSCATTER.POPC/block-exec-bstart-mscatter-popc-range-001.asl) — base selector and per-PE range operands with memory effects.

The [family AVS](../../../../tests/asl/tile/model/memory/gm-atom-red-execution/tile-exec-gm-atom-red-family-001.asl)
witnesses U32 per-request increments. The decoded range AVS checks
ordinary index-only binding and indexed events. The
[optional ExecutionMask schema](../../../../asl/block/model/dispatch/execution-mask-schema.asl)
counts the optional PredicateCELL source separately from ordinary
operands and the POPC dispatch accepts it in the single B.IOT. There
is no POPC-specific decoded PredicateCELL witness in this slice.
