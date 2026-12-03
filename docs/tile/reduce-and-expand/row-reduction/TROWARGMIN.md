<!-- GENERATED FROM: asl/tile/reduce-and-expand/row-reduction/TROWARGMIN.asl -->
# TROWARGMIN

**Normative ASL source:** `asl/tile/reduce-and-expand/row-reduction/TROWARGMIN.asl`

Reduce each valid row to its lowest minimum column index with exact typed column-order semantics.

## Normative identity {#PTO-INST-TILE-TROWARGMIN}

<!-- ndf: kind=executable level=L3 layer=tile status=accepted -->

The current instruction contract is owned by the ASL source linked above.

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-c-trowargmin-purpose role=purpose -->
## What TROWARGMIN does

`TROWARGMIN` is a Tile reduce-and-expand operation executed by the `SFU` engine. It scans every valid row of one Local source Tile and writes the column index of the winning element as `U32`. It is selected by `TEPL` Mode 2 Function 13 (selector `0x04D`) and has no standalone opcode.

Design point: an index reduction returns a coordinate rather than a value: the destination DataType is `U32` whatever the source DataType is, so the result is an unsigned count.

Design point: the axis belongs to the operation identity, not to a bundle field: `TEPL` fixes `TileAxis_Row` as a constant argument, and the destination shape repeats it as a logical dimension of one, so the direction follows from the mnemonic alone.

<!-- PTO-READER-BLOCK: tile-c-trowargmin-mechanism role=mechanism -->
## Operation mechanism

Preflight checks the bundle schema, the source descriptor, source definedness, source encodings, the destination capacity, and the operand schema. Only then does `ExecuteTileReduction` walk every valid row: the accumulator is initialized from the first column of that row and the remaining columns are combined into it.

Each step is the typed `TMIN` comparison, in strictly increasing column order. A candidate wins only when the comparison result equals the candidate and differs from the previous accumulator, so only a strictly better value takes the index. The index of the last strict winner is written, so equal values keep the lowest index.

Design point: initializing the accumulator from the first element makes index 0 the fallback winner, and the strict-beat test keeps the earliest index when values repeat.

<!-- PTO-READER-BLOCK: tile-c-trowargmin-inputs-outputs role=inputs-outputs -->
## Operands, shape, and type

- `source0` is the persistent Local source Tile. Every coordinate of its valid region participates, and its stored backing type may differ from the operation type only through an equal-width, non-packed carrier view.

- `destination0` is a newly allocated Local `U32` Tile whose logical shape is 7 valid rows by one valid column, one index per valid row; its other physical coordinates are padding coordinates.

- The destination uses the source layout, and only `RowMajor`, `CUBE_M16`, and `CUBE_M32` are admitted. A 64-bit CUBE operand requires the `CUBE_M32` double-CELL mapping; `CUBE_M16` rejects it.

- The operands share one `PE_MASK`. `PE_MASK=0000` is a strict no-op before descriptor reads, allocation, faults, status, or payload effects.

Design point: a reduction does not accept the shared Local CUBE ExecutionMask. Any valid mask state, encoded in the bundle or injected into the model, makes the operand check fail, so the bundle faults instead of reducing a subset; every valid source coordinate is defined, encoding-checked, and included.

<!-- PTO-READER-BLOCK: tile-c-trowargmin-effects role=effects -->
## Definedness, padding, and publication

The destination becomes visible as one unit: descriptor, results, definedness, padding outside the valid result rectangle, and accumulated numeric status publish together, and a rejected execution publishes none of them. The source persists unchanged and the operation has no GM memory effect.

Physical destination coordinates outside the `7 x 1` valid region receive the selected `PadValue`. `Zero`, `Max`, and `Min` define those coordinates; `Null` leaves them undefined.

Design point: omitting `B.DATR` selects `Null`, while an explicit `PadValue` code `00` selects `Zero`. Omission and encoded zero differ, so a program that reads the whole physical destination must ask for `Zero`, `Max`, or `Min`.

<!-- PTO-READER-BLOCK: tile-c-trowargmin-constraints role=constraints -->
## Legality, fault, and order boundaries

The accepted operation types are `FP64`, `S64`, `U64`, `S32`, `U32`, `FP32`, `S16`, `U16`, `FP16`, `BF16`, `S8`, and `U8`. The destination DataType is `U32` regardless of the source type. The source may be stored with a different same-width, non-packed backing type, but `RCPE6M2` must never be a reduction backing, and an active bundle must resolve the operation DataType from `BSTART` or reject.

- Exactly one terminating Local `B.IOT` supplies the source and the new destination, so `B.IOR`, `B.IOS`, a second `B.IOT`, a nonterminating binding, and a destination that names the source are illegal.

- A malformed binding stream, a missing or zero dimension, an unsupported DataType, a bad, mixed, or mismatched source layout, an undefined source element, or an invalid source encoding raises `Fault_TileLegality` before effects; a result shape, `TSize`, rename, or capacity failure raises `Fault_TileAllocation` before publication.

Design point: the comparison step compares floating values through the floating order key, which the architecture defines for `FP64`, `FP32`, `TF32`, `HF32`, `FP16`, `BF16`, `E4M3`, and `E5M2`. Every floating type admitted here therefore reaches a defined element result, so legality and the executable definition agree.

<!-- PTO-READER-BLOCK: tile-c-trowargmin-example role=example -->
## Non-normative example

This example illustrates the current ASL owner and does not replace the normative operation.

For a small `TROWARGMIN` example, the rows `[1, 4]` and `[3, 2]` produce the lowest winning column indices `[0, 1]`: the first row wins at column 0 and the second row wins at column 1.

For an 8 x 64 `FP32` source whose valid region is 7 x 60 with `Zero` padding, the walk visits 7 valid rows and performs 59 comparison steps in each, so the destination receives 7 results occupying 28 bytes as `U32` indices in a `7 x 1` valid region inside the 512 x 1 shape derived from a `2KB` `TSize`, where 505 of the 512 coordinates are padding that `Zero` defines.

In macro form the same operation is written `TROWARGMIN <Row=8, Col=64, ValidRow=7, ValidCol=60, FP32, Zero>, T#1, ->T<2KB>`.
<!-- SUPPLEMENTARY-END -->

## Classification and execution engine

- **Instruction class:** `reduce-and-expand`
- **Execution engine:** `SFU`

## Assembly

```asm
TROWARGMIN <bundle operands>
```

## Encoding

| Operation | Encoding carrier | Selector | Function | Mode | Handler |
| --- | --- | --- | ---: | ---: | --- |
| TROWARGMIN | TEPL | 0x04D | 13 | 2 | ExecuteTileReduction |

## Encoding class

- **Class:** `selector-encoded-block-operation`
- **Standalone opcode:** `no`

This operation has no standalone opcode.

## Field value dispositions

### B.DATR.PadValueOrByteId (`PTO-FIELD-BLOCK-PADVALUE-OR-BYTEID`)

Carries the operation-selected PadValue or ByteId union field.

**Encoded zero:** For PadValue operations code zero selects Zero; for ByteId operations it selects ByteId zero.

| Code | Disposition | Meaning |
| ---: | --- | --- |
| 0 | assigned | Zero-or-ByteId0 |
| 1 | assigned | Max-or-ByteId1 |
| 2 | assigned | Min-or-ByteId2 |
| 3 | assigned | Null-or-ByteId3 |

**Reserved-value behavior:** All four encodings are assigned; the selected operation separately validates whether the field is PadValue, ByteId, or inapplicable.

## Operands and results

| Field | Architectural role |
| --- | --- |
| destination0 | new Local U32 index destination |
| source0 | persistent Local numeric source |

## Decode

<!-- GENERATED-ASL-BEGIN: decode source=asl/tile/reduce-and-expand/row-reduction/TROWARGMIN.asl -->
```asl
    // Shared dispatch has resolved the source binding and prepared the result.
    let input = _Tiles[[source]];
    let (type_valid, data_type) = ResolveTileSelectedOperationType(input.data_type);
    assert type_valid;
    let rows = input.valid_rows;
    let columns = input.valid_columns;
```
<!-- GENERATED-ASL-END: decode -->

## Block composition

```asm
BSTART.SFU TROWARGMIN, DataType
B.DATR Layout, PadValue (optional)
B.DIM LB0=ValidCol
B.DIM LB1=ValidRow (optional)
B.DIM LB2=Col (optional)
B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>
BSTOP
```

## Operation

<!-- GENERATED-ASL-BEGIN: operation source=asl/tile/reduce-and-expand/row-reduction/TROWARGMIN.asl -->
```asl
    var result = target.value;
    var flags = Zeros{5};
    for row = 0 to rows - 1 looplimit 65536 do
        let outer_coordinate = row as integer {0..65535};
        let first = TileLogicalLinearIndex(input, outer_coordinate, 0);
        var accumulator = TileProfileReductionInitial(
            TileReduction_ARGMIN, data_type, TileReadLogicalElement(input, first));
        var selected_index: integer {0..65535} = 0;
        if 1 < columns then
            for column = 1 to columns - 1 looplimit 65536 do
                let inner_coordinate = column as integer {0..65535};
                let element = TileLogicalLinearIndex(input, outer_coordinate, inner_coordinate);
                let (next, selected, step_flags) = TileReductionStepWithFlags(
                    TileReduction_ARGMIN, data_type, accumulator, TileReadLogicalElement(input, element));
                accumulator = next;
                flags = flags OR step_flags;
                if selected then selected_index = inner_coordinate; end;
            end;
        end;
        let result_element = TileLogicalLinearIndex(result, outer_coordinate, 0);
        result = TileInfoWithLogicalElement(result, result_element, NaturalToWord(selected_index as integer {0..262144}));
    end;
    result = TileWithValidRegionDefined(result);
    result = TileWithPadding(result, CurrentBundlePadValue());
    RecordNumericStatusFlags(flags);
    return result;
```
<!-- GENERATED-ASL-END: operation -->

## Defaults and encoded zero

- LB0 is required and supplies nonzero ValidCol. Omitted LB1 selects ValidRow=1. Omitted LB2 selects Col=ValidCol; every explicitly present dimension must be nonzero.
- Omitted B.DATR selects PadValue=Null. Explicit PadValue 00, 01, 10, and 11 select Zero, Max, Min, and Null.
- TROWARGMIN computes an increasing-column TMIN scan that retains the lowest winning index; the scan order is architectural and tree reassociation is not permitted.

## Legality

- TROWARGMIN is selected by the TEPL raw encoding carrier Mode 2 Function 13; canonical execution-engine assembly is BSTART.SFU and there is no standalone opcode.
- Exactly one terminating Local B.IOT supplies one persistent Local source and one newly allocated Local destination. B.IOR, B.IOS, a second B.IOT, or a nonterminating binding is illegal.
- The operation DataType selected by BSTART is exactly FP64, S64, U64, S32, U32, FP32, S16, U16, FP16, BF16, S8, or U8.
- The destination DataType is U32 regardless of source DataType. The destination contains one logical index per valid source row. Its capacity is derived from the U32 destination physical footprint and need not equal source capacity; for U8 or U16 sources it may be strictly greater.
- The source is a fully defined persistent numeric Tile with a legal descriptor in the selected RowMajor, CUBE_M16, or CUBE_M32 layout whose ValidRow, ValidCol, and physical Col exactly match the B.DIM-derived source geometry; its stored backing DataType MAY differ from the operation DataType only when the unchanged TileCarrierWidthCompatible relation admits equal-width, non-packed interpretation. RCPE6M2 MUST NOT be a reduction backing. Every valid source coordinate MUST be defined and encoding-valid under the operation DataType. All valid source coordinates are checked and included in the reduction; Local CUBE ExecutionMask is unsupported and MUST reject before effects, including when mask state is injected directly into the model. For a cross-type view, backing encodings are not independently validated. The source descriptor, backing DataType, and payload persist unchanged without retagging or numeric conversion. The source capacity is checked by generic allocation and the reduction operation imposes no additional 2048-byte ceiling.
- The destination has ValidRow equal to source.ValidRow and logical ValidCol equal to one. For RowMajor, Rows equals DerivedTileRows(DstCapacity, 1, DstDataType) and Columns equals one. For CUBE_M16/M32, Columns equals source Columns and Rows equals the minimum legal physical Rows covering Dst.ValidRows (16 for M16, 32 for M32).
- Layout and PadValueOrByteId are the only applicable nonzero B.DATR fields. Source and destination share one PE_MASK; PE_MASK=0000 is a strict no-op before descriptor reads, allocation, faults, status, or payload effects.
- An active bundle MUST resolve the operation DataType from BSTART or reject; a direct semantic call with no active bundle uses source backing DataType as the operation-type fallback.
- A Local CUBE_M32 operand backed by FP64, S64 or U64 uses the issue #371 two-CELL-per-column mapping and logical effect coordinates when its operation type is otherwise legal; CUBE_M16 does not admit b64 backing storage.

## State effects

- For each valid row, compute an increasing-column TMIN scan that retains the lowest winning index.
- Write the selected column index as U32; equal winning values retain the lowest index.
- Apply the selected PadValue to physical destination coordinates outside the valid result rectangle, then publish the complete result atomically.

## Memory effects and ordering

### Memory effects

- none

### Ordering

- Complete schema, attribute, dimension, type, descriptor, source-definedness, source-encoding, mask, capacity, name-allocation, and storage preflight precedes the source snapshot.
- The source is scanned in strictly increasing column order; the source persists and is never modified.
- Numeric status, all valid results, selected padding definedness, and the renamed destination descriptor publish atomically; rejection publishes none.

## Exceptions

- A malformed binding stream, B.IOR or B.IOS presence, missing or zero dimension, unsupported DataType, unsupported, mixed, or mismatched source layout, undefined source element, invalid source encoding, or mismatched source geometry raises Fault_TileLegality before effects.
- An unrepresentable result shape, insufficient TSize, unavailable renamed destination, or exhausted Tile capacity raises Fault_TileAllocation before destination publication.
- Floating numeric status is accumulated across the architectural fold and publishes atomically with the result.

## Examples

- BSTART.SFU TROWARGMIN, DataType; B.DATR Layout, PadValue (optional); B.DIM LB0=ValidCol; B.DIM LB1=ValidRow (optional); B.DIM LB2=Col (optional); B.IOT SrcTile, mask=PE_MASK, <last>, ->DstTile<TSize>; BSTOP
