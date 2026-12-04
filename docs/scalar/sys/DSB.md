<!-- GENERATED FROM: asl/scalar/sys/DSB.asl -->
# DSB

**Normative ASL source:** `asl/scalar/sys/DSB.asl`

DSB records predecessor/successor ordering masks and invalidates the local reservation.

## Normative identity {#PTO-INST-SCALAR-DSB}

<!-- ndf: kind=executable level=L3 layer=scalar status=accepted -->

The current instruction contract is owned by the ASL source linked above.

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->

<!-- SUPPLEMENTARY-END -->

## Assembly

```asm
dsb pred_imm, succ_imm
```

## Encoding

| Form | Kind | Bits | Match / mask | Constraints |
| --- | --- | ---: | --- | --- |
| fence_d_32_f4783f17d84d | L32 | 32 | 0x0000202b / 0xf00fffff | [] |

### Fields

| Form | Field | Bits | Signedness | Pieces |
| --- | --- | ---: | --- | --- |
| fence_d_32_f4783f17d84d | PRED_IMM | 4 | encoding-defined | [{"instruction_lsb":24,"value_lsb":0,"width":4}] |
| fence_d_32_f4783f17d84d | SUCC_IMM | 4 | encoding-defined | [{"instruction_lsb":20,"value_lsb":0,"width":4}] |

## Encoding class

- **Class:** `standalone-encoded`
- **Standalone opcode:** `yes`

## Encoded field closure

Every encoded field value is assigned here, owned by another mnemonic, or reserved by the normative ASL contract.

| Form | Field | Bits | Assigned | Other owner | Reserved | Architectural role | Encoded zero |
| --- | --- | ---: | --- | --- | --- | --- | --- |
| fence_d_32_f4783f17d84d | PRED_IMM | 4 | 0–15 | none | none | fence predecessor access-class mask | Encoded zero selects value zero of the fence predecessor access-class mask. |
| fence_d_32_f4783f17d84d | SUCC_IMM | 4 | 0–15 | none | none | fence successor access-class mask | Encoded zero selects value zero of the fence successor access-class mask. |

## Operands and results

| Field | Architectural role |
| --- | --- |
| PRED_IMM | fence predecessor access-class mask |
| SUCC_IMM | fence successor access-class mask |

## Decode

<!-- GENERATED-ASL-BEGIN: decode source=asl/scalar/sys/DSB.asl -->
```asl
    let predecessor = PRED_IMM;
    let successor = SUCC_IMM;
```
<!-- GENERATED-ASL-END: decode -->

## Block composition

```asm
DSB executes as one scalar operation in the body of an active SYS block.
```

## Operation

<!-- GENERATED-ASL-BEGIN: operation source=asl/scalar/sys/DSB.asl -->
```asl
    _ReservationValid = FALSE;
    _LastFencePredecessor = predecessor;
    _LastFenceSuccessor = successor;
    if predecessor[3] == '1' || successor[3] == '1' then
        _InstructionCacheEpoch = _InstructionCacheEpoch + 1;
    end;
    RecordDataFenceEvent(predecessor, successor);
```
<!-- GENERATED-ASL-END: operation -->

## Assembler input aliases

- `fence.d pred_imm, succ_imm`

## Defaults and encoded zero

- Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission.

## Legality

- All sixteen values of each four-bit predecessor and successor mask are assigned.

## State effects

- Invalidate the local reservation, record both masks, emit the fence event, and advance TPC.

## Memory effects and ordering

### Memory effects

- none

### Ordering

- Record the exact predecessor and successor masks as one data-fence event.
- If either mask carries the instruction-visibility bit, advance the instruction-cache epoch.

## Exceptions

- Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.
- A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects.

## Examples

- dsb pred_imm, succ_imm
