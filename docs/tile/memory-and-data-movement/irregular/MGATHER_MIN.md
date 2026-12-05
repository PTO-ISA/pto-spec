<!-- GENERATED FROM: asl/tile/memory-and-data-movement/irregular/MGATHER_MIN.asl -->
# MGATHER_MIN

**Normative ASL source:** `asl/tile/memory-and-data-movement/irregular/MGATHER_MIN.asl`

GM indexed mgather.min operation.

## Normative identity {#PTO-INST-TILE-MGATHER-MIN}

<!-- ndf: kind=executable level=L3 layer=tile status=accepted -->

The current instruction contract is owned by the ASL source linked above.

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-mgather-min-purpose role=purpose -->
## What MGATHER_MIN does

`MGATHER_MIN` performs one atomic read-modify-write per lane on global memory (GM) and returns every observed old value in a Local Tile. A lane is one active valid coordinate of the index Tile; its address is a base address plus that lane's index value.

It is TLSU Function 11, written `BSTART.MGATHER.MIN DataType`. The block dispatcher `ExecuteBundleGMAtomRedOperation` maps Function 11 to the atom operation MIN and calls `GM_ATOM_VALUE`, which runs the shared atom body `GMRunAtomic`. The page has no standalone opcode.

Design point: the reduction form `MSCATTER_MIN` performs the same update but has no destination. Use `MGATHER_MIN` when the program needs the value each lane observed; that old value is the only result the atom form adds.

<!-- PTO-READER-BLOCK: tile-mgather-min-mechanism role=mechanism -->
## Addressing and update mechanism

Each lane address is `base + displacement`. The displacement is the full index value in bytes: `S32` sign-extends, `U32` zero-extends, and `S64` and `U64` are used as is. It is not multiplied by the element size, so software scales indices itself.

Preflight comes first. For every active lane the body probes the address for read and then for write, with natural alignment for the element width, and raises `Fault_DataPage` if the two translations differ. It snapshots every lane's operand value in the same pass.

The commit phase then visits lanes in an order chosen by `ARBITRARY` choices. Each lane loads the old value, computes the new value, stores it at element width, writes the old value into its destination element, and records one atomic event.

The new value is the smaller of the old value and the lane value. `S32` and `S64` compare as signed integers; `U32` and `U64` compare as unsigned integers.

Design point: every probe finishes before the first atomic event (NDF `PTO-ATOM-RED-ORDERING-001`). A faulting request therefore changes no GM location and records no event, so a retry after the fault is fixed cannot apply any update twice.

Design point: lanes with the same address serialize in an implementation-defined order, and all of them take effect. Each lane is atomic by itself; the request as a whole is not one atomic transaction, and its events carry `CurrentBundleMemoryOrder()` from the bundle acquire and release attributes.

<!-- PTO-READER-BLOCK: tile-mgather-min-inputs role=inputs-outputs -->
## Operand roles and bindings

- `destination0` is the Local Tile result allocated by this bundle, with the bundle `DataType` and the `B.DIM` shape. It receives the old values.
- `address` is the base address, read from the GPR named by `B.IOR.RegSrc0` in the current memory agent's register file. `B.IOR` is required, and `RegSrc1`, `RegSrc2`, and `RegDst` must encode zero as the block composition requires. The dispatcher reaches `BundleOperationScalarBindingSchemaLegal` through `BundleOperationBindingsComplete`, so a nonzero `RegSrc1`, `RegSrc2`, or `RegDst` makes that check return false and the block raises `Fault_TileLegality` before any probe.
- `source0` is the index Tile: `S32`, `U32`, `S64`, or `U64`, with the bundle layout and the `B.DIM` valid rows and valid columns.
- `source1` is the value Tile. It must have the bundle `DataType`, the bundle layout, and the same valid shape as the index Tile.

Without a predicate-Tile ExecutionMask, one terminating `B.IOT` carries the index Tile, the second source, and the destination. With one, the first `B.IOT` carries the two sources with no destination and no `last`, and a second `B.IOT` carries one source, the destination, and `last`.

Design point: the base register is read from each PE's own GPR file, so PEs selected by one `PE_MASK` can address different GM regions with the same index Tile.

<!-- PTO-READER-BLOCK: tile-mgather-min-effects role=effects -->
## GM, destination, and fault effects

Before the commit phase, every physical destination element is initialized. Inactive valid coordinates under an ExecutionMask receive the mask's zero or merge value; every other element receives the bundle `PadValue`, where an omitted `B.DATR` gives `Null` and `Null` writes zero bits. Active lanes then overwrite their element with the old value, and the whole physical region is marked defined.

On success each active lane has written GM once, and each of those writes counts as one atomic event under NDF `PTO-ATOM-RED-ORDERING-001`. Those GM writes stay visible; the body performs no rollback of memory.

If any probe faults, the body returns before its first event, and the dispatcher calls `RollBackBundleTileDestinations`, which releases the destination this bundle allocated. No old value is published.

<!-- PTO-READER-BLOCK: tile-mgather-min-constraints role=constraints -->
## Types, shape, and fault boundary

The bundle `DataType` must be one of `S32`, `S64`, `U32`, `U64`. No packed four-bit type is in the operation/type matrix, and NDF `PTO-ATOM-RED-TYPE-LEGALITY-001` also excludes Shared operands, vectors, packed FP16x2 and BF16x2, and U128.

Every `B.DIM` value must be in `1..65535`, and valid rows times valid columns may not exceed `PTO_MODEL_TILE_ELEMENTS`. For RowMajor, valid columns may not exceed physical columns, which must be a nonzero power of two. The layout is RowMajor, CUBE_M16, or CUBE_M32.

An unknown TLSU code raises `Fault_IllegalInstruction`. A wrong number of `B.IOT` commands raises `Fault_BundleControl`. A missing `B.IOR`, a Shared binding, a bad dimension, type, shape, layout, or undefined active index or value element raises `Fault_TileLegality`. All of these happen before any probe, and a destination allocation failure raises `Fault_TileAllocation`.

`PE_MASK=0000` exits at the start of the GM atom/red dispatcher, before its schema, GPR, descriptor, type, and memory checks.

<!-- PTO-READER-BLOCK: tile-mgather-min-example role=example -->
## Non-normative worked example

Treat the generated `MGATHER_MIN` example as a spelling and navigation aid. Substitute operands only within the legality and state contracts owned below.

Take `S32`, base `0x3000` in `a0`, a 1 by 2 `U32` index Tile holding `0, 4`, and a value Tile holding `1, 1`. GM holds `0xFFFFFFFF` (-1) at `0x3000` and 5 at `0x3004`.

- Lane 0 compares -1 with 1 as signed values and stores `0xFFFFFFFF` back at `0x3000`. With `U32` the same bits would give 1.
- Lane 1 compares 5 with 1 and stores 1 at `0x3004`.
- The destination receives the old values `0xFFFFFFFF, 5`.

In macro form this is `MGATHER_MIN <Col=2, S32>, [base=a0], T#1, T#2, ->T<128B>`, with `T#1` as the index Tile and `T#2` as the value Tile. The 128-byte destination holds 32 physical elements: 2 receive old values and the other 30 receive the pad value, which is zero bits for the default `Null`.
<!-- SUPPLEMENTARY-END -->

## Classification and execution engine

- **Instruction class:** `memory-and-data-movement`
- **Execution engine:** `TLSU`

## Assembly

```asm
MGATHER_MIN <bundle operands>
```

## Encoding

| Operation | Encoding carrier | Selector | Function | Mode | Handler |
| --- | --- | --- | ---: | ---: | --- |
| MGATHER_MIN | TLSU |  | 11 |  | GM_ATOM_VALUE |

## Encoding class

- **Class:** `selector-encoded-block-operation`
- **Standalone opcode:** `no`

This operation has no standalone opcode.

## Operands and results

| Field | Architectural role |
| --- | --- |
| destination0 | destination |
| address | base-address |
| source0 | indices |
| source1 | value |

## Decode

<!-- GENERATED-ASL-BEGIN: decode source=asl/tile/memory-and-data-movement/irregular/MGATHER_MIN.asl -->
```asl
    let width_bytes = TileMemoryElementBytes(data_type);
    let signed = TileDataTypeIsSigned(data_type);
    let observed = GMReductionOperand(old, width_bytes, signed);
    let operand = GMReductionOperand(value, width_bytes, signed);
```
<!-- GENERATED-ASL-END: decode -->

## Block composition

```asm
BSTART.MGATHER.MIN DataType
B.DIM LB0=ValidCol
B.DIM LB1=ValidRow (optional, default 1)
B.DIM LB2=Col
B.IOT IndexTile, ValueTile, mask=PE_MASK, <last>, ->DstTile<TSize>
B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)
BSTOP
When a GPR ExecutionMask is combined with a descriptor: B.IOR MaskLoGPR, MaskHiGPR, zero, ->zero, ExecMaskPresent (final record only; one/two mask words as required)
```

## Operation

<!-- GENERATED-ASL-BEGIN: operation source=asl/tile/memory-and-data-movement/irregular/MGATHER_MIN.asl -->
```asl
    if signed then
        if SInt(observed) < SInt(operand) then return (observed, TRUE); else return (operand, TRUE); end;
    end;
    if UInt(observed) < UInt(operand) then return (observed, TRUE); else return (operand, TRUE); end;
```
<!-- GENERATED-ASL-END: operation -->

## Defaults and encoded zero

- LB0 supplies DataTile ValidCol, LB1 supplies ValidRow, and LB2 supplies the independent physical Col; canonical macros require Col and default ValidCol to Col. Physical B.DIM omission defaults remain owned by the B.DIM contract.
- GM indexed operation uses byte-displacement addresses and complete preflight.
- For indexed TLSU, RegSrc0 is the unsigned per-PE GM base. When the first B.IOR is not a legacy GPR ExecutionMask record, the selector pair (RegSrc1, RegSrc2)=(0,0) means no range descriptor; any other pair selects full-width S64 MinIndexGPR and MaxIndexGPR relative byte displacements. The one-record ExecMaskPresent form keeps its legacy Base-plus-mask meaning. A descriptor with a GPR ExecutionMask uses an unflagged Base/Min/Max first record and one final contiguous mask record with ExecMaskPresent=1.

## Legality

- GM-only; Shared, vector, packed, and U128 forms are rejected.
- ValidRow and ValidCol are nonzero and match every Tile source and any published destination; selected-layout legality requires ValidCol <= Col, with CUBE descriptor rules applied separately.
- A present range descriptor supplies signed 64-bit relative byte-displacement bounds, read from the current participating PE. The current request faults with Fault_TileLegality when MinIndex > MaxIndex, before its indexed memory or Tile destination effects; committed peer effects remain. Software certifies that every participating active indexed access start byte is within the inclusive bounds and that [Base+Min, Base+Max+AccessBytes) is nonwrapping in the 64-bit GM address domain; hardware does not validate each IndexTile value against the certificate.

## State effects

- All valid requests take effect; atom forms publish observed old values.

## Memory effects and ordering

### Memory effects

- One intrinsic atomic RMW per valid request.

### Ordering

- Duplicate-address events serialize in implementation-defined order.
- The optional descriptor is a conservative indexed access-set summary only. Absence or incomparable/possibly aliased translated ranges retain conservative dependence handling; interval disjointness may remove only conflict edges permitted by the existing PTO memory model and never weakens independent ordering constraints.

## Exceptions

- Legality and access faults occur before effects.

## Examples

- BSTART.MGATHER.MIN DataType
- B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)
