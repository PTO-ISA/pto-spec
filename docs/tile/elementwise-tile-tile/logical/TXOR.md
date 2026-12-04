<!-- GENERATED FROM: asl/tile/elementwise-tile-tile/logical/TXOR.asl -->
# TXOR

**Normative ASL source:** `asl/tile/elementwise-tile-tile/logical/TXOR.asl`

Compute the bitwise XOR of corresponding integer elements.

## Normative identity {#PTO-INST-TILE-TXOR}

<!-- ndf: kind=executable level=L3 layer=tile status=accepted -->

The current instruction contract is owned by the ASL source linked above.

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-c-txor-purpose role=purpose -->
## What TXOR does

`TXOR` computes the bitwise XOR of corresponding elements of two Local Tiles and writes the results to a Local destination. Bitwise XOR sets a bit where exactly one source has it set.

Design point: `TXOR` has no standalone opcode. It is selected by `BSTART.VEC` Mode 0 Function 8 (TEPL selector `0x008`). For numeric inputs it follows the closed Local binary Tile contract. It differs from `TAND` and `TOR` only in the bit operation.

<!-- PTO-READER-BLOCK: tile-c-txor-mechanism role=mechanism -->
## Element and Tile mechanism

Preflight checks the complete bundle first: operand schema, dimensions, `DataType`, layout, source definedness, and destination capacity. Only then does `ExecuteTileBinary` read both sources and compute `left XOR right` for each active coordinate of the valid rectangle `ValidRow x ValidCol`.

For an element width `W` of 8, 16, 32, or 64 bits, the result is the low `W` bits of the XOR, and carrier bits above `W` are zero. Signedness does not change the operation: `S8` and `U8` produce the same bits.

Design point: `TXOR` is a raw-carrier operation. Arithmetic operations such as `TADD` require every source element to be a valid encoding of the selected `DataType`; `TXOR` reads numeric carrier bits directly. A bit operation has no numeric meaning to validate, and it produces no rounding, saturation, or numeric status.

<!-- PTO-READER-BLOCK: tile-c-txor-inputs-outputs role=inputs-outputs -->
## Operand roles and descriptors

- `source0` is the left operand. It is an existing, allocated Local Tile.
- `source1` is the right operand. Its physical shape, valid shape, and layout must match `source0`.
- `destination0` is a new Local Tile for the ordinary form. An assembly continuation writes its selected range in an existing parent. Local CUBE_M16 and CUBE_M32 admit PredicateCell inputs for a U8 operation. Two PredicateCell inputs produce a U8-basis PredicateCell. One PredicateCell and one numeric input produce a numeric U8 Tile.

In the ordinary unmasked form, one terminating `B.IOT` binds the three Tiles under a single `PE_MASK`. Masked forms also bind the ExecutionMask carrier. After fixed command checks, `PE_MASK=0000` skips operand reads and allocation.

Design point: each source may be stored with a different same-width, non-packed backing type, and its bits are used unchanged. For example, `FP32` data read as `U32` and XORed with `0x80000000` flips each sign bit and yields the `U32` encodings of the negated values.

<!-- PTO-READER-BLOCK: tile-c-txor-effects role=effects -->
## Publication, definedness, and padding

Both source payloads are snapshotted before the first destination write. Either source may alias the destination, and both sources may name the same Tile; the result is always computed from the old values.

The destination descriptor, the valid-region results, the padding, and every element's definedness publish as one commit. A rejected `TXOR` leaves descriptors, payloads, and allocation state unchanged.

Elements outside `ValidRow x ValidCol` receive the selected `PadValue`. `Zero` writes zero, and `Max` and `Min` write the numeric maximum and minimum for a numeric destination. For a PredicateCell destination, `Max` writes 1 and `Min` writes 0. `Null`, selected when `B.DATR` is omitted, leaves them undefined. When an ExecutionMask is in force, inactive coordinates receive the mask's zero or merge value. `TXOR` has no global-memory effect.

<!-- PTO-READER-BLOCK: tile-c-txor-constraints role=constraints -->
## Type, layout, and fault boundary

The accepted data-type set is `S64`, `S32`, `S16`, `S8`, `U64`, `U32`, `U16`, `U8`. Floating and packed operation types are rejected before effects; floating data can still be processed through a same-width integer operation type, as shown above.

The layout is `RowMajor` by default, or `CUBE_M16` or `CUBE_M32` when an explicit `Layout` selects it. `CUBE_N8`, Shared Tiles, and mixed layouts are illegal. Among CUBE layouts, a 64-bit operation type is legal only in `CUBE_M32`; `CUBE_M16` rejects it.

Every source element in the valid rectangle (every active one, when an ExecutionMask is in force) must be defined. Each active PredicateCell byte must equal `0x00` or `0x01`. Malformed bindings, missing or zero dimensions, undefined or mismatched sources, an unsupported layout, an unsupported `DataType`, or invalid destination capacity rejects before publication. A nondefault `CMode`, `Sat`, `Canonicalize`, secondary `DataType`, or `RMode` is illegal.

<!-- PTO-READER-BLOCK: tile-c-txor-example role=example -->
## Non-normative example

This example illustrates the current ASL-bound contract and is not a second instruction definition.

With `DataType=U8`, a left source row `[0x0F, 0xF0, 0xFF]` and a right source row `[0x3C, 0x3C, 0x81]` produce the destination row `[0x33, 0xCC, 0x7E]`.

In macro form, `TXOR <Row=8, Col=64, U32>, T#1, T#2, ->T<2KB>` computes all 8 x 64 results of two `U32` Tiles into a new 2 KB destination.
<!-- SUPPLEMENTARY-END -->

## Classification and execution engine

- **Instruction class:** `elementwise-tile-tile`
- **Execution engine:** `VEC`

## Assembly

```asm
TXOR <bundle operands>
```

## Encoding

| Operation | Encoding carrier | Selector | Function | Mode | Handler |
| --- | --- | --- | ---: | ---: | --- |
| TXOR | TEPL | 0x008 | 8 | 0 | ExecuteTileBinary |

## Encoding class

- **Class:** `selector-encoded-block-operation`
- **Standalone opcode:** `no`

This operation has no standalone opcode.

## Operands and results

| Field | Architectural role |
| --- | --- |
| destination0 | Local result destination |
| source0 | ordered left Local source |
| source1 | ordered right Local source |

## Decode

<!-- GENERATED-ASL-BEGIN: decode source=asl/tile/elementwise-tile-tile/logical/TXOR.asl -->
```asl
    // Shared dispatch has checked the closed bundle and prepared the target.
    let left = _Tiles[[source_left]];
    let right = _Tiles[[source_right]];
    let destination = target.value;
    AssertTileBinaryValueOperands(TileBinary_XOR, destination, left, right);
    let data_type = destination.data_type;
    let rows = left.valid_rows;
    let columns = left.valid_columns;
```
<!-- GENERATED-ASL-END: decode -->

## Block composition

```asm
BSTART.VEC TXOR, DataType
B.DATR PadValue, Layout (optional)
B.DIM LB0=ValidCol
B.DIM LB1=ValidRow (optional)
B.DIM LB2=Col (optional)
B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->DstTile<TSize>
BSTOP
```

## Operation

<!-- GENERATED-ASL-BEGIN: operation source=asl/tile/elementwise-tile-tile/logical/TXOR.asl -->
```asl
    var result = destination;
    for row = 0 to rows - 1 looplimit 65536 do
        for column = 0 to columns - 1 looplimit 65536 do
            let r = row as integer {0..65535};
            let c = column as integer {0..65535};
            let left_element = TileLogicalLinearIndex(left, r, c);
            let right_element = TileLogicalLinearIndex(right, r, c);
            let element = TileLogicalLinearIndex(result, r, c);
            var value: Word;
            if BundleExecutionMaskActiveAt(left.layout, r, c) then
                let left_value = TileReadLogicalElement(left, left_element);
                let right_value = TileReadLogicalElement(right, right_element);
                value = TileRawElementValue(left_value XOR right_value, data_type);
            else
                value = BundleExecutionMaskDestinationValue(left.layout, r, c, Zeros{PTO_XLEN});
            end;
            result = TileInfoWithLogicalElement(result, element, value);
        end;
    end;
    result = TileWithValidRegionDefined(result);
    let pad = CurrentBundlePadValue();
    return if result.storage_kind == TileStorage_PredicateCell then
        PredicateCellWithPadding(result, pad) else TileWithPadding(result, pad);
```
<!-- GENERATED-ASL-END: operation -->

## Defaults and encoded zero

- LB0 is required and supplies nonzero ValidCol; omitted LB1 defaults ValidRow to one and omitted LB2 defaults Col to ValidCol.
- Omitted B.DATR selects PadValue=Null; explicit 00, 01, 10, and 11 select Zero, Max, Min, and Null.
- Physical Rows derive from TSize, Col, and DataType; Rows and Col are powers of two and contain ValidRow x ValidCol.

## Legality

- TXOR is selected by TEPL carrier Mode 0 Function 8 and has no standalone opcode.
- In the ordinary unmasked form one terminating Local B.IOT binds two ordered sources and the destination, with no B.IOR or B.IOS. Masked forms also bind the selected ExecutionMask carrier under the execution-mask schema.
- DataType is exactly S64, S32, S16, S8, U64, U32, U16, or U8; packed and floating formats reject before effects.
- B.DATR permits PadValueOrByteId and Layout; omitted Layout selects RowMajor, while an explicit Layout selects the operation Local layout; After fixed command checks, PE_MASK=0000 skips operand reads and allocation.
- The selected DataType is the operation interpretation and the newly allocated destination backing DataType. Each ordinary source backing DataType may differ only when it is a non-packed type with the same element width; numeric source encodings are validated under the selected DataType, while raw logical and shift operations consume carrier bits.
- A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage.
- For U8 Local CUBE_M16/M32, PredicateCell operands are admitted; two PredicateCells select a U8-basis PredicateCell result and a mixed pair selects Numeric U8. Every active predicate byte must be defined and canonical.

## State effects

- Apply element-width bitwise XOR to corresponding valid source elements; signedness does not change the bit operation and carrier bits above the selected width are zero.
- Either source may alias the destination with read-old/write-new behavior, and both sources may name the same Tile.
- Publish the complete valid result and selected physical padding definedness as one destination commit; rejection leaves descriptors, payloads, and allocation state unchanged.
- PredicateCell results use predicate padding and the existing ExecutionMask ZERO/MERGE behavior.

## Memory effects and ordering

### Memory effects

- none

### Ordering

- Both source payloads are snapshotted after complete preflight and before the first destination write.

## Exceptions

- Malformed bindings, missing or zero dimensions, undefined or mismatched sources, an unsupported layout, an unsupported DataType, or invalid destination capacity rejects before publication.
- Explicit nondefault CMode, Sat, Canonicalize, secondary DataType, RMode, is illegal before source snapshots or destination allocation.

## Examples

- BSTART.VEC TXOR, U8; B.DIM LB0=ValidCol; B.IOT SrcLeft, SrcRight, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP
