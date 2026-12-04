<!-- GENERATED FROM: asl/tile/memory-and-data-movement/irregular/MSCATTER_POPC.asl -->
# MSCATTER_POPC

**Normative ASL source:** `asl/tile/memory-and-data-movement/irregular/MSCATTER_POPC.asl`

GM indexed mscatter.popc operation.

## Normative identity {#PTO-INST-TILE-MSCATTER-POPC}

<!-- ndf: kind=executable level=L3 layer=tile status=accepted -->

The current instruction contract is owned by the ASL source linked above.

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-mscatter-popc-purpose role=purpose -->
## What MSCATTER_POPC does

`MSCATTER_POPC` is TLSU Function 27, written `BSTART.MSCATTER.POPC DataType`. It is an indexed GM reduction: each active valid index contributes one `U32` increment at the address formed by the per-PE base address from `B.IOR.RegSrc0` plus that index's byte displacement. It reads no value Tile and publishes no destination.

The body `GM_RED_POPC` fixes the transfer type to `TileDataType_U32`, and `ExecuteBundleGMAtomRedOperation` reaches it through the `popc` branch with `TileOperandsLegal_GM_RED_POPC`. NDF `PTO-ATOM-RED-POPC-SEMANTICS-001` states the same contract: one `U32` increment per valid effective GM address, with no ValueTile and no destination, and NDF `PTO-ATOM-RED-BODY-SCHEMA-001` adds that `mscatter.popc` has indices only.

Design point: with no ValueTile the increment amount cannot be programmed, and with no destination no observed value is returned. The observable effect is a count, per address, of the active indices that named it.

<!-- PTO-READER-BLOCK: tile-mscatter-popc-mechanism role=mechanism -->
## Preflight and increment commit

The body probes before it writes. For every active coordinate it probes the `U32` access for read and then for write, raises the probe fault at once, and rejects with `Fault_DataPage` when the read and the write translation differ. Only after that pass does the commit loop run.

The commit loop visits lanes in an order drawn from `ARBITRARY` choices. Each lane loads the old `U32` word, computes `old + Zeros{PTO_XLEN} + 1`, stores it at the four-byte element width, and records one atomic event carrying `CurrentBundleMemoryOrder()`.

Design point: the increment is a plain `old + 1` at `U32` width with no limit operand, so a word holding `0xFFFFFFFF` becomes `0x00000000`. The INC form differs: `GMIncValue` compares against a limit taken from its value Tile and returns zero at or above that limit (NDF `PTO-ATOM-RED-INC-DEC-SEMANTICS-001`).

Design point: NDF `PTO-ATOM-RED-ORDERING-001` makes every valid request one intrinsic atomic event and requires duplicate effective addresses to serialize in an implementation-defined order with all of them effective. Two lanes naming one address therefore add 2 whatever order is chosen, unlike `MSCATTER`, whose duplicate stores leave only one winner.

<!-- PTO-READER-BLOCK: tile-mscatter-popc-inputs role=inputs-outputs -->
## Operand roles and bindings

- `address` is the base address, read from the GPR named by `B.IOR.RegSrc0` in the executing PE's own register file; `B.IOR` is required and `RegSrc1`, `RegSrc2`, and `RegDst` must encode zero.
- `source0` is the index Tile: `S32`, `U32`, `S64`, or `U64` elements, with `LB1` valid rows, `LB0` valid columns, and the bundle layout.

The body binds one terminating Local `B.IOT` carrying only the index Tile; a destination field and a ValueTile are forbidden (NDF `PTO-ATOM-RED-BODY-SCHEMA-001`). `ExecuteBundleGMAtomRedOperation` expects exactly one binding for Function 27 and raises `Fault_BundleControl` for any other count.

There is no per-lane predicate operand here, so the only lane filter is a bundle ExecutionMask, and there is no destination for a merge-mode ExecutionMask to fill.

<!-- PTO-READER-BLOCK: tile-mscatter-popc-effects role=effects -->
## Effects, ordering, and fault visibility

On success each active lane has performed one read-modify-write of one `U32` word and recorded one atomic event. The index Tile keeps its descriptor and payload, and no Tile destination is allocated or published.

The GM writes stay visible; nothing rolls memory back after a lane's increment is stored. `Fault_DataPage` is also raised when a lane's read probe and write probe translate to different addresses, and that happens before the lane's increment.

Every read and write probe of every active lane completes before the first event (NDF `PTO-ATOM-RED-ORDERING-001`), so a bundle rejected by an alignment or page fault has changed no GM location.

Because the increment is stored at the four-byte element width, only the low 32 bits of the computed word reach memory.

<!-- PTO-READER-BLOCK: tile-mscatter-popc-constraints role=constraints -->
## Type, layout, and fault boundary

The bundle `DataType` must be `U32`: `GMReductionOperationDataTypeLegal(GMReduction_POPC, data_type)` accepts no other member of the `BSTART.MSCATTER.POPC` `DataType` field domain, and the body reads no transfer type from a Tile.

The index Tile is `S32`, `U32`, `S64`, or `U64` and must carry the bundle layout with the `LB1` and `LB0` valid shape. Every `B.DIM` value must be in `1..65535`, and with `RowMajor` the shape needs `ValidCol <= Col` and a `Col` that is a nonzero power of two.

The generated legality of this page excludes Shared, vector, packed, and U128 forms, because the operation is GM-only. `Fault_IllegalInstruction` covers an unknown TLSU code, `Fault_BundleControl` a wrong `B.IOT` count, and `Fault_TileLegality` a missing `B.IOR`, a Shared binding, a dimension, type, or layout mismatch, or an undefined active index element. Access faults are raised in the preflight pass.

A `B.DATR` may also set `PadValueOrByteId` for this form, whose pad union is `pad-value`; no destination consumes it.

`PE_MASK=0000` on the binding exits at the top of the dispatcher, before the decode, schema, GPR, dimension, descriptor, type, and memory checks.

<!-- PTO-READER-BLOCK: tile-mscatter-popc-example role=example -->
## Non-normative worked example

Take `U32`, `ValidRow=1`, `ValidCol=2`, `Col=4`, base `0x1000` in `a0`, and a 1 by 2 `U32` index Tile holding `0, 0`. GM holds the `U32` word `5` at `0x1000`.

- Both coordinates name displacement `0`, so both target `0x1000`.
- Both increments take effect, so `0x1000` ends at 5 + 1 + 1 = 7 whichever order the commit loop picks.
- Had the word at `0x1000` been `0xFFFFFFFF`, it would end at `0x00000001`, because each increment is stored at 32 bits.

The macro spelling is `MSCATTER_POPC <Col=4, ValidCol=2, U32>, [base=a0], T#1`, with `T#1` as the index Tile; this form has no destination operand, so no `->T<Size>` term appears.
<!-- SUPPLEMENTARY-END -->

## Classification and execution engine

- **Instruction class:** `memory-and-data-movement`
- **Execution engine:** `TLSU`

## Assembly

```asm
MSCATTER_POPC <bundle operands>
```

## Encoding

| Operation | Encoding carrier | Selector | Function | Mode | Handler |
| --- | --- | --- | ---: | ---: | --- |
| MSCATTER_POPC | TLSU |  | 27 |  | GM_RED_POPC |

## Encoding class

- **Class:** `selector-encoded-block-operation`
- **Standalone opcode:** `no`

This operation has no standalone opcode.

## Operands and results

| Field | Architectural role |
| --- | --- |
| address | base-address |
| source0 | indices |

## Decode

<!-- GENERATED-ASL-BEGIN: decode source=asl/tile/memory-and-data-movement/irregular/MSCATTER_POPC.asl -->
```asl
    let data_type = TileDataType_U32;
    let index_tile = _Tiles[[indices]];
```
<!-- GENERATED-ASL-END: decode -->

## Block composition

```asm
BSTART.MSCATTER.POPC DataType
B.DIM LB0=ValidCol
B.DIM LB1=ValidRow (optional, default 1)
B.DIM LB2=Col
B.IOT IndexTile, mask=PE_MASK, <last>
B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)
BSTOP
When a GPR ExecutionMask is combined with a descriptor: B.IOR MaskLoGPR, MaskHiGPR, zero, ->zero, ExecMaskPresent (final record only; one/two mask words as required)
```

## Operation

<!-- GENERATED-ASL-BEGIN: operation source=asl/tile/memory-and-data-movement/irregular/MSCATTER_POPC.asl -->
```asl
    var translated_addresses: TilePayload;
    var write_translated_addresses: TilePayload;
    var original_addresses: TilePayload;
    var lane_order: ScatterLaneOrder;
    var lane_count: integer {0..PTO_MODEL_TILE_ELEMENTS} = 0;
    assert IndexedTLSUExecutionMaskContentsDefined(indices);
    for row = 0 to index_tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to index_tile.valid_columns - 1 looplimit 65536 do
            if BundleExecutionMaskActiveAt(
                   index_tile.layout, row as integer {0..65535},
                   column as integer {0..65535}) then
            let element = TileStorageIndex(index_tile,
                row as integer {0..65535}, column as integer {0..65535});
            let address = TileMemoryByteDisplacementAddress(base_address,
                index_tile.payload[[element]], index_tile.data_type);
            let read_probe = ProbeTileMemoryAccess(address, data_type, FALSE);
            if RaiseDataAccessFault(read_probe, address) then return; end;
            let write_probe = ProbeTileMemoryAccess(address, data_type, TRUE);
            if RaiseDataAccessFault(write_probe, address) then return; end;
            if read_probe.translated_address != write_probe.translated_address then
                SetFault(Fault_DataPage, address);
                return;
            end;
            original_addresses[[element]] = address;
            translated_addresses[[element]] = read_probe.translated_address;
            write_translated_addresses[[element]] = write_probe.translated_address;
            lane_order[[lane_count]] = NaturalToWord(element);
            lane_count = (lane_count + 1) as integer {0..PTO_MODEL_TILE_ELEMENTS};
            end;
        end;
    end;
    for position = 0 to lane_count - 1 looplimit PTO_MODEL_TILE_ELEMENTS do
        var selected_position: integer {0..PTO_MODEL_TILE_ELEMENTS-1} =
            position as integer {0..PTO_MODEL_TILE_ELEMENTS-1};
        var selected = FALSE;
        for candidate_position = position to lane_count - 1
            looplimit PTO_MODEL_TILE_ELEMENTS do
            if !selected && ARBITRARY: boolean then
                selected_position = candidate_position as
                    integer {0..PTO_MODEL_TILE_ELEMENTS-1};
                selected = TRUE;
            end;
        end;
        let selected_element = lane_order[[selected_position]];
        lane_order[[selected_position]] = lane_order[[position]];
        lane_order[[position]] = selected_element;
        let element = UInt(lane_order[[position]]) as ModelTileElementIndex;
        let old_raw = LoadTranslatedUnsigned(translated_addresses[[element]],
            TileMemoryElementBytes(data_type));
        let old = DecodeTileMemoryElementRaw(old_raw, data_type, FALSE);
        let new_value = old + Zeros{PTO_XLEN} + 1;
        - = StoreIndexedMemoryElement(original_addresses[[element]],
            write_translated_addresses[[element]], data_type, FALSE, new_value);
        RecordIndexedAtomicEvent(write_translated_addresses[[element]],
            TileMemoryElementBytes(data_type), old_raw,
            NormalizeMemoryAccessValue(new_value, TileMemoryElementBytes(data_type)),
            CurrentBundleMemoryOrder(), TRUE);
    end;
```
<!-- GENERATED-ASL-END: operation -->

## Defaults and encoded zero

- LB0 supplies DataTile ValidCol, LB1 supplies ValidRow, and LB2 supplies the independent physical Col; canonical macros require Col and default ValidCol to Col. Physical B.DIM omission defaults remain owned by the B.DIM contract.
- GM indexed operation uses byte-displacement addresses and complete preflight.
- For indexed TLSU, RegSrc0 is the unsigned per-PE GM base. When the first B.IOR is not a legacy GPR ExecutionMask record, the selector pair (RegSrc1, RegSrc2)=(0,0) means no range descriptor; any other pair selects full-width S64 MinIndexGPR and MaxIndexGPR relative byte displacements. The one-record ExecMaskPresent form keeps its legacy Base-plus-mask meaning. A descriptor with a GPR ExecutionMask uses an unflagged Base/Min/Max first record and one final contiguous mask record with ExecMaskPresent=1.

## Legality

- GM-only; Shared, vector, packed, and U128 forms are rejected.
- The body binds one terminating Local B.IOT carrying only IndexTile; ValueTile and destination fields are forbidden.
- ValidRow and ValidCol are nonzero and match every Tile source and any published destination; selected-layout legality requires ValidCol <= Col, with CUBE descriptor rules applied separately.
- A present range descriptor supplies signed 64-bit relative byte-displacement bounds, read from the current participating PE. The current request faults with Fault_TileLegality when MinIndex > MaxIndex, before its indexed memory or Tile destination effects; committed peer effects remain. Software certifies that every participating active indexed access start byte is within the inclusive bounds and that [Base+Min, Base+Max+AccessBytes) is nonwrapping in the 64-bit GM address domain; hardware does not validate each IndexTile value against the certificate.

## State effects

- Every valid index contributes one U32 increment; no ValueTile or destination is read or published.

## Memory effects and ordering

### Memory effects

- One intrinsic atomic RMW per valid request.

### Ordering

- Duplicate-address events serialize in implementation-defined order.
- The optional descriptor is a conservative indexed access-set summary only. Absence or incomparable/possibly aliased translated ranges retain conservative dependence handling; interval disjointness may remove only conflict edges permitted by the existing PTO memory model and never weakens independent ordering constraints.

## Exceptions

- Legality and access faults occur before effects.

## Examples

- BSTART.MSCATTER.POPC DataType
- B.IOR BaseGPR, MinIndexGPR, MaxIndexGPR, ->zero (optional indexed range descriptor; RegSrc1=RegSrc2=zero preserves the legacy absent form)
