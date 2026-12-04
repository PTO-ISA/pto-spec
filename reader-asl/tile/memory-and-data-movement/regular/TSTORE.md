---
id: PTO-TILE-TSTORE
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.TSTORE selects TLSU Function 1. Explicit DataType codes 0–14,
16–20 and 24–28 select the raw carrier before form-specific checks.
Zero PE_MASK completes before
schema validation, source access, GPR reads and GM effects. Decode
one terminating Local source B.IOT or one Shared source B.IOS.
A Shared source waits for whole-parent publication before payload
access or binding consumption. Each selected Shared consumer uses
the resolved rectangle, or its admitted B.SUBVIEW if supplied.
PE_MASK does not partition a Shared source.

Omitted B.DATR selects NORM, and ordinary forms require PadValue zero.
Normal Local uses the top-left requested rectangle. Its RowMajor
source must have the matching type and valid dimensions sufficient
to contain the request. Resolved Col supplies the default GM pitch. Validate source
definedness and encodings before GM access. The ordinary LB0, LB1 and
LB2 defaults are all one. The valid dimensions must be positive and
ValidCol must not exceed Col.

Local CUBE Layout 24, 25 or 26 selects M322ND, M162ND or N82ND.
Normal CUBE requires DTYPE_NONE, positive effective LB0/LB1, effective LB2=1 and the
exact persistent Matrix layout, type and valid dimensions. GM dense
pitch uses LB0. Logical reads use the source's CELL mapping, including
two CELLs per CUBE_M32 FP64, S64 or U64 column. Each pair stores
low and high words in consecutive CELLs, indexed by row. CUBE_M16 excludes
B64. An N82ND U64 store is illegal. All four PadValue encodings
are admitted for CUBE, and source padding is outside the store region.

```asl
let participate = Bundle.participating;
let atomic = Bundle.datr_present && Bundle.canonicalize;
let t = if atomic && Bundle.datr_type != DTYPE_NONE
    then DecodeTileType(Bundle.datr_type) else DecodeTileType(Bundle.data_type);
let width = TileElementBits(t);
let bytes = if width == 4 then 1 else width DIV 8;
let valid_cols = if LBPresent(0) then UInt(LB[0]) else 1;
let valid_rows = if LBPresent(1) then UInt(LB[1]) else 1;
let shared = TLSU.shared_source_present;
let source_ref = if shared then TLSU.shared_source else Bundle.local_source0;
let physical_cols = if LBPresent(2) then UInt(LB[2]) else 1;
let mem_cols = if TLSU.local_cube then valid_cols else physical_cols;
let have_ior = TLSU.ior_present;
let base_reg = TLSU.base_reg;
let stride_reg = TLSU.stride_reg;
let mask = Bundle.execution_mask;
let mode = UInt(Bundle.cmode);
let request = MemRequest(Bundle.memory_order, IntraCore, TileRequest);
```

Normal TSTORE uses Canonicalize=0 and CMode=0. TSTORE.ATOMIC_*
spellings select the same Function 1 with Canonicalize=1.
CMode 0–7 selects ADD, MIN, MAX, AND, OR, XOR, INC and DEC.
Atomic mode requires RMode=0, Sat=0, Zero=0 and B.CATR.atom=0.
Shared atomic sources have no ExecutionMask. Atomic Local NORM uses Col=1
when LB2 is omitted; multi-column sources require their physical Col in LB2.
Atomic CUBE admits M322ND and M162ND with explicit positive LB0/LB1 and
absent LB2. Ordered MIN/MAX supports S32, S64, U32, U64.
AND/OR/XOR supports U32, U64. INC and DEC require U32. ADD supports
FP16, BF16, FP32, FP64, S32, U32 and U64, subject to the selected
source layout's type legality.

## Operation

**Source snapshot and GM addressing**

```asl
if !participate then return; end;

if atomic && AtomicTStoreAdmitted() then return; end;

let source = if shared then SharedTile[source_ref] else Tile[source_ref];
let rows = if shared then source.valid_rows else valid_rows;
let cols = if shared then source.valid_cols else valid_cols;
let base = if have_ior then PEGPR[CurrentPE, base_reg] else Zeros{PTO_XLEN};
let stride = if have_ior then PEGPR[CurrentPE, stride_reg]
    else ToWord((mem_cols * width + 7) DIV 8);
```

**Normal store · atomic is false**

```asl
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        if shared || Active(mask, row, col) then
            let col_bytes = if width == 4 then col DIV 2 else col * bytes;
            let address = base + ToWord(row * UInt(stride) + col_bytes);
            let (ok, access) = ProbeMem(address, bytes, bytes, TRUE, request);
            if !ok then return; end;
            let value = Elem(source, row, col);
            if width == 4 then
                var byte = ReadStoreByte(access);
                let lo = (col MOD 2) * 4;
                byte[lo +: 4] = value;
                MemWrite(access, ZeroExtend{PTO_XLEN}(byte));
            else
                MemWrite(access, ZeroExtend{PTO_XLEN}(value));
            end;
        end;
    end;
end;
```

**Atomic store reduction · fresh admission**

The first attempt probes all active addresses for read, write,
translation and alignment before any RMW. Admission freezes the selected
type, operator, generation, geometry, source values, active coordinates
and translated access context. Complete preflight permits repeated exact
targets and rejects partial overlap. A fault during preflight has zero
atomic effects for that PE.

```asl
var occurrences = [];
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        if shared || Active(mask, row, col) then
            let address = base + ToWord(row * UInt(stride) + col * bytes);
            let (ok, access) = ProbeAtomic(address, bytes, request);
            if !ok then return; end;
            Append(occurrences, (access, Elem(source, row, col)));
        end;
    end;
end;

let service = AdmittedOccurrences(mode, t, occurrences);
```

**Atomic store reduction · scheduled service**

`service` represents the admitted request's outstanding occurrences.
The per-PE scheduler can service an admitted request in steps. Old GM
values are sampled at the actual RMW, including at repeated targets.

```asl
for (access, reduction, data_type, operand) in service do
    let (txn, raw) = BeginAtomic(access);
    let w = TileElementBits(data_type);
    let old = raw[w-1:0];
    var value : ElemBits(data_type);
    case reduction of
        when 0 =>
            if TileDataTypeIsFloating(data_type) then
                value = GMFloatingAdd(data_type, old, operand);
            else
                value = old + operand;
            end;
        when 1 =>
            let take_old = if TileDataTypeIsSigned(data_type)
                then SInt(old) < SInt(operand) else UInt(old) < UInt(operand);
            value = if take_old then old else operand;
        when 2 =>
            let take_old = if TileDataTypeIsSigned(data_type)
                then SInt(old) > SInt(operand) else UInt(old) > UInt(operand);
            value = if take_old then old else operand;
        when 3 => value = old AND operand;
        when 4 => value = old OR operand;
        when 5 => value = old XOR operand;
        when 6 => value = if UInt(old) >= UInt(operand)
            then Zeros{w} else old + 1;
        when 7 => value = if UInt(old) == 0 || UInt(old) > UInt(operand)
            then operand else old - 1;
    end;
    EndAtomic(txn, TRUE, ZeroExtend{PTO_XLEN}(value));
end;
```

Normal stores may leave successful writes and their events before a
fault. Packed read/merge/write preserves the companion nibble and
records the resulting byte as one store effect. Successful ordinary
beats have no architecture-defined relative order. Normal TSTORE
retains its posted-completion path and ordinary source consumption.
Atomic TSTORE produces no old-value return. Before its first effect
the request may cancel. After that point it drains the remaining
occurrences exactly once across squash or abort. The real block
completion waits with its header and continuation intact. A retry
preserves admission and committed progress. After drain, the ordinary
commit and post-commit trap path run once, and captured last-use honors
source reuse and the required-participant generation boundary.

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/memory-and-data-movement/regular/TSTORE.asl) — canonical fields, applicable forms and accepted contract.
- [validation.asl](../../../../asl/block/model/commit/validation.asl) — `CompleteBundleAtWithAcceptedApplicabilityRules`
- [tile-execution.asl](../../../../asl/block/model/dispatch/tile-execution.asl) — atomic TSTORE, CUBE transport and Shared routes take precedence over ordinary generated selection
- [tile-instruction-operands.asl](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — B.IOR base/stride binding
- [shared-tlsu.asl](../../../../asl/block/model/dispatch/shared-tlsu.asl) — `ExecuteBundleSharedTLSUOperation`
- [tlsu-layout-conversion.asl](../../../../asl/block/model/dispatch/tlsu-layout-conversion.asl) — `ExecuteBundleCubeTransportOperation`
- [shared-movement.asl](../../../../asl/tile/model/memory/shared-movement.asl) — regular Shared loads and stores
- [load-store.asl](../../../../asl/tile/model/memory/load-store.asl) — Local strided data effects and first-fault progress
- [stride.asl](../../../../asl/tile/model/memory/stride.asl) — `TileElementAddress`, `TileDenseRowBytes`
- [execution-mask-state.asl](../../../../asl/tile/model/execution/execution-mask-state.asl) — `BundleExecutionMaskActiveAt` and `BundleExecutionMaskDestinationValue`
- [tlsu-atomic-tstore.asl](../../../../asl/block/model/dispatch/tlsu-atomic-tstore.asl) — `ExecuteBundleAtomicTSTOREOperation`, admission
- [atomic-tstore.asl](../../../../asl/tile/model/memory/atomic-tstore.asl) — captured service, remaining progress and completion
- [gm-atom-red.asl](../../../../asl/tile/model/memory/gm-atom-red.asl) — `GMReductionResult`, INC/DEC and floating ADD
- [atomic-tstore-obligations.asl](../../../../asl/arch/memory-model/atomic-tstore-obligations.asl) — admission, cancellation and irrevocable drain
- [tile-instruction-operands.asl](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — Normal Local effective Col, requested rectangle, and source preflight.

- [BSTART owner](../../../../asl/block/execution/BSTART.TSTORE.asl), [Shared source dimensions](../../../../asl/block/model/dispatch/shared-tlsu-helpers.asl), [completion wait](../../../../asl/block/model/commit/validation.asl#L38).
- [Local stride AVS](../../../../tests/asl/block/execution/BSTART.TSTORE/block-exec-bstart-tstore-stride-001.asl), [normal first-fault AVS](../../../../tests/asl/tile/memory-and-data-movement/regular/TSTORE/tile-fault-tstore-precise-001.asl), [atomic mode AVS](../../../../tests/asl/block/execution/BSTART.TSTORE/block-exec-bstart-tstore-atomic-modes-001.asl), [atomic preflight AVS](../../../../tests/asl/tile/model/memory/atomic-tstore/tile-exec-tstore-atomic-preflight-001.asl), [atomic completion AVS](../../../../tests/asl/arch/state/kernel-lifecycle/arch-state-tstore-atomic-completion-001.asl), [drain after squash AVS](../../../../tests/asl/arch/state/kernel-lifecycle/arch-state-tstore-atomic-domain-squash-partial-003.asl).
- **TSTORE-LOCAL-SHAPE.** Stage 1 decision 4A selects the top-left
  requested rectangle. The source preflight validates those elements before
  GM access. The cropped store preserves effects before the first GM fault.
  [Stage 1 record](../../../STAGE_1.md#repository-dispositions-for-architecture-review),
  [decoded crop AVS](../../../../tests/asl/block/execution/BSTART.TSTORE/block-exec-bstart-tstore-local-rectangle-001.asl),
  [decoded first-fault AVS](../../../../tests/asl/block/execution/BSTART.TSTORE/block-fault-bstart-tstore-local-first-fault-001.asl).
- **TSTORE-LOCAL-COL.** Normal Local NORM uses the effective Col to
  bound ValidCol and derive the omitted byte row stride.
  [Local source schema](../../../../asl/block/model/dispatch/tile-instruction-operands.asl).
- **TSTORE-ATOMIC-LOCAL-COL.** Atomic Local NORM uses Col=1 on omission.
  A multi-column Local source requires explicit LB2.
  [Atomic admission](../../../../asl/block/model/dispatch/tlsu-atomic-tstore.asl),
  [decoded omission AVS](../../../../tests/asl/block/execution/BSTART.TSTORE/block-bound-bstart-tstore-atomic-norm-columns-001.asl).
- **TSTORE-CUBE-DIM-PRESENCE.** Normal CUBE uses positive effective LB0/LB1
  and effective LB2=1. Atomic CUBE requires explicit LB0/LB1 and absent LB2.
  [Normal predicate](../../../../asl/block/model/dispatch/tlsu-layout-conversion.asl),
  [Atomic admission](../../../../asl/block/model/dispatch/tlsu-atomic-tstore.asl).
