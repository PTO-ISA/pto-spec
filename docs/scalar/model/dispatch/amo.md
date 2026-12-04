<!-- GENERATED FROM: asl/scalar/model/dispatch/amo.asl -->
# AMO

**Normative ASL source:** `asl/scalar/model/dispatch/amo.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-SCALAR-MODEL-DISPATCH-AMO}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: scalar-model-dispatch-amo-purpose role=purpose-scope -->
## Purpose and scope

This unit executes every decoded scalar atomic form. `ExecuteDecodedAMOForm` selects the access width and operation from the mnemonic, reads the operands, and calls the helpers in [AMO semantics](../amo/semantics.md).

| Mnemonics | Helper | Width |
| --- | --- | --- |
| `LR.B`, `LR.H`, `LR.W`, `LR.D` | `ExecuteDecodedLoadReserved` | 1, 2, 4, 8 |
| `SC.B`, `SC.H`, `SC.W`, `SC.D` | `ExecuteDecodedStoreConditional` | 1, 2, 4, 8 |
| `SWAPB` through `SWAPD`, `LW.*`, `LD.*` | RMW with result | 1 to 8 |
| `SW.*`, `SD.*` | RMW without result | 4, 8 |
| `CASB` through `CASD` and `HL.CAS*` | `ExecuteDecodedCompareAndSwap` | 1 to 8 |
| `DMA` | `ExecuteScalarDMACopy64` | 64 bytes |

<!-- PTO-READER-BLOCK: scalar-model-dispatch-amo-concepts role=concepts-state -->
## Concepts and visible state

The memory order comes from the `aq` and `rl` bits through `ScalarDecodedMemoryOrder`: neither is relaxed, `aq` alone is acquire, `rl` alone is release, and both are acquire-release. Forms that do not encode a bit read it as 0.

For LR, SC, RMW, and CAS, the address comes from `ScalarDecodedAtomicAddress`, which reads a Reg5 register and passes it with the decoded `far` bit to `AtomicAddress`; in this model the address is unchanged. `DMA` reads its two addresses directly.

Operand roles differ by family:

- LR: address in `SrcL`.
- SC: data in `SrcL`, address in `SrcR`.
- RMW: address in `SrcL`, operand in `SrcR`.
- CAS: address in `SrcL`, expected value in `SrcR`, desired value in `SrcD`.
- `DMA`: source address in `SrcL`, destination address in `SrcR`.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-amo-rules role=rules-interactions -->
## Rules and interactions

Each handler reads its registers and passes the values to the semantic helper. It then writes the destination only if `_LastFault` is `Fault_None`.

Design point: all operand reads happen before the memory transaction, and the destination write happens after it and only on success. A faulting atomic writes no register and no memory. An SC that matched the reservation and then faulted has still cleared it (see [AMO semantics](../amo/semantics.md)).

LR, RMW with result, and CAS write `NormalizeAtomicReturn` of the old value. That zero-extends byte and halfword values, sign-extends word values, and keeps doubleword values.

SC writes the status: 0 for success, 1 for a reservation miss.

`SW.*` and `SD.*` pass `write_result` as FALSE. They update memory like `LW.*` and `LD.*` but have no destination field.

`DMA` has no destination and no memory-order bits; its events are relaxed.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-amo-boundaries role=boundaries -->
## Architectural boundaries

`ScalarAtomicOperationForOperation` maps the `LW`, `LD`, `SW`, and `SD` suffixes (ADD, AND, OR, XOR, SMIN, SMAX, UMIN, UMAX) to an `AtomicOperation`. Any other operation is `unreachable`.

LR forms carry a `SrcZero` field. The LR handler never reads it.

This unit does not advance TPC and does not check operand legality; top-level dispatch does both.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-amo-example role=example-usage -->
## Non-normative reading example

Take the 32-bit word 0x2403028B. It matches `LR.W` (mask 0xF000707F, match 0x2000000B).

| Field | Bit(s) | Raw | Meaning |
| --- | --- | --- | --- |
| `RegDst` | 11:7 | 5 | GPR 5 |
| `SrcL` | 19:15 | 6 | address from GPR 6 |
| `rl` | 25 | 0 | no release |
| `aq` | 26 | 1 | acquire |
| `far` | 27 | 0 | near hint |

With GPR 6 holding 0x100 and the word at 0x100 equal to 0x80000000, the handler performs an acquire load of 4 bytes. It records the reservation at 0x100 and writes 0xFFFFFFFF80000000 to GPR 5, because word results are sign-extended.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-amo-related role=related-owners-navigation -->
## Related owners

- [AMO semantics](../amo/semantics.md) owns the LR/SC, RMW, CAS, and DMA transactions.
- [Scalar decode helpers](decode.md) own `ScalarDecodedMemoryOrder` and `ScalarDecodedAtomicAddress`.
- [Scalar memory](../agu/memory.md) owns probing and faults.
- [Memory ordering](../../../arch/memory-model/ordering.md) owns the meaning of each memory order.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/scalar/model/dispatch/amo.asl -->
```asl
// PTO-UNIT: {"id":"PTO-SCALAR-MODEL-DISPATCH-AMO","surface":"scalar","classification":["model","dispatch","amo"],"depends_on":["PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-AMO-SEMANTICS","PTO-SCALAR-CASB","PTO-SCALAR-CASD","PTO-SCALAR-CASH","PTO-SCALAR-CASW","PTO-SCALAR-DMA","PTO-SCALAR-HL-CASB","PTO-SCALAR-HL-CASD","PTO-SCALAR-HL-CASH","PTO-SCALAR-HL-CASW","PTO-SCALAR-LD-ADD","PTO-SCALAR-LD-AND","PTO-SCALAR-LD-OR","PTO-SCALAR-LD-SMAX","PTO-SCALAR-LD-SMIN","PTO-SCALAR-LD-UMAX","PTO-SCALAR-LD-UMIN","PTO-SCALAR-LD-XOR","PTO-SCALAR-LR-B","PTO-SCALAR-LR-D","PTO-SCALAR-LR-H","PTO-SCALAR-LR-W","PTO-SCALAR-LW-ADD","PTO-SCALAR-LW-AND","PTO-SCALAR-LW-OR","PTO-SCALAR-LW-SMAX","PTO-SCALAR-LW-SMIN","PTO-SCALAR-LW-UMAX","PTO-SCALAR-LW-UMIN","PTO-SCALAR-LW-XOR","PTO-SCALAR-SC-B","PTO-SCALAR-SC-D","PTO-SCALAR-SC-H","PTO-SCALAR-SC-W","PTO-SCALAR-SD-ADD","PTO-SCALAR-SD-AND","PTO-SCALAR-SD-OR","PTO-SCALAR-SD-SMAX","PTO-SCALAR-SD-SMIN","PTO-SCALAR-SD-UMAX","PTO-SCALAR-SD-UMIN","PTO-SCALAR-SD-XOR","PTO-SCALAR-SW-ADD","PTO-SCALAR-SW-AND","PTO-SCALAR-SW-OR","PTO-SCALAR-SW-SMAX","PTO-SCALAR-SW-SMIN","PTO-SCALAR-SW-UMAX","PTO-SCALAR-SW-UMIN","PTO-SCALAR-SW-XOR","PTO-SCALAR-SWAPB","PTO-SCALAR-SWAPD","PTO-SCALAR-SWAPH","PTO-SCALAR-SWAPW","PTO-SCALAR-SW-SUB","PTO-SCALAR-SD-SUB","PTO-SCALAR-SB-ADD","PTO-SCALAR-SB-SUB","PTO-SCALAR-SH-ADD","PTO-SCALAR-SH-SUB"]}

func ExecuteDecodedAMOForm(instruction: bits(48),
                           form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let operation = ScalarOperationOfForm(form);
    case operation of
        when ScalarOperation_DMA =>
            ExecuteDMA(instruction, form);
        when ScalarOperation_LR_B =>
            ExecuteLRB(instruction, form);
        when ScalarOperation_LR_H =>
            ExecuteLRH(instruction, form);
        when ScalarOperation_LR_W =>
            ExecuteLRW(instruction, form);
        when ScalarOperation_LR_D =>
            ExecuteLRD(instruction, form);
        when ScalarOperation_SC_B =>
            ExecuteSCB(instruction, form);
        when ScalarOperation_SC_H =>
            ExecuteSCH(instruction, form);
        when ScalarOperation_SC_W =>
            ExecuteSCW(instruction, form);
        when ScalarOperation_SC_D =>
            ExecuteSCD(instruction, form);
        when ScalarOperation_SWAPB =>
            ExecuteSWAPB(instruction, form);
        when ScalarOperation_SWAPH =>
            ExecuteSWAPH(instruction, form);
        when ScalarOperation_SWAPW =>
            ExecuteSWAPW(instruction, form);
        when ScalarOperation_SWAPD =>
            ExecuteSWAPD(instruction, form);
        when ScalarOperation_CASB =>
            ExecuteCASB(instruction, form);
        when ScalarOperation_HL_CASB =>
            ExecuteHLCASB(instruction, form);
        when ScalarOperation_CASH =>
            ExecuteCASH(instruction, form);
        when ScalarOperation_HL_CASH =>
            ExecuteHLCASH(instruction, form);
        when ScalarOperation_CASW =>
            ExecuteCASW(instruction, form);
        when ScalarOperation_HL_CASW =>
            ExecuteHLCASW(instruction, form);
        when ScalarOperation_CASD =>
            ExecuteCASD(instruction, form);
        when ScalarOperation_HL_CASD =>
            ExecuteHLCASD(instruction, form);
        when ScalarOperation_LW_ADD =>
            ExecuteLWADD(instruction, form);
        when ScalarOperation_LW_AND =>
            ExecuteLWAND(instruction, form);
        when ScalarOperation_LW_OR =>
            ExecuteLWOR(instruction, form);
        when ScalarOperation_LW_XOR =>
            ExecuteLWXOR(instruction, form);
        when ScalarOperation_LW_SMIN =>
            ExecuteLWSMIN(instruction, form);
        when ScalarOperation_LW_SMAX =>
            ExecuteLWSMAX(instruction, form);
        when ScalarOperation_LW_UMIN =>
            ExecuteLWUMIN(instruction, form);
        when ScalarOperation_LW_UMAX =>
            ExecuteLWUMAX(instruction, form);
        when ScalarOperation_LD_ADD =>
            ExecuteLDADD(instruction, form);
        when ScalarOperation_LD_AND =>
            ExecuteLDAND(instruction, form);
        when ScalarOperation_LD_OR =>
            ExecuteLDOR(instruction, form);
        when ScalarOperation_LD_XOR =>
            ExecuteLDXOR(instruction, form);
        when ScalarOperation_LD_SMIN =>
            ExecuteLDSMIN(instruction, form);
        when ScalarOperation_LD_SMAX =>
            ExecuteLDSMAX(instruction, form);
        when ScalarOperation_LD_UMIN =>
            ExecuteLDUMIN(instruction, form);
        when ScalarOperation_LD_UMAX =>
            ExecuteLDUMAX(instruction, form);
        when ScalarOperation_SB_ADD =>
            ExecuteSBADD(instruction, form);
        when ScalarOperation_SB_SUB =>
            ExecuteSBSUB(instruction, form);
        when ScalarOperation_SH_ADD =>
            ExecuteSHADD(instruction, form);
        when ScalarOperation_SH_SUB =>
            ExecuteSHSUB(instruction, form);
        when ScalarOperation_SW_ADD =>
            ExecuteSWADD(instruction, form);
        when ScalarOperation_SW_SUB =>
            ExecuteSWSUB(instruction, form);
        when ScalarOperation_SW_AND =>
            ExecuteSWAND(instruction, form);
        when ScalarOperation_SW_OR =>
            ExecuteSWOR(instruction, form);
        when ScalarOperation_SW_XOR =>
            ExecuteSWXOR(instruction, form);
        when ScalarOperation_SW_SMIN =>
            ExecuteSWSMIN(instruction, form);
        when ScalarOperation_SW_SMAX =>
            ExecuteSWSMAX(instruction, form);
        when ScalarOperation_SW_UMIN =>
            ExecuteSWUMIN(instruction, form);
        when ScalarOperation_SW_UMAX =>
            ExecuteSWUMAX(instruction, form);
        when ScalarOperation_SD_ADD =>
            ExecuteSDADD(instruction, form);
        when ScalarOperation_SD_SUB =>
            ExecuteSDSUB(instruction, form);
        when ScalarOperation_SD_AND =>
            ExecuteSDAND(instruction, form);
        when ScalarOperation_SD_OR =>
            ExecuteSDOR(instruction, form);
        when ScalarOperation_SD_XOR =>
            ExecuteSDXOR(instruction, form);
        when ScalarOperation_SD_SMIN =>
            ExecuteSDSMIN(instruction, form);
        when ScalarOperation_SD_SMAX =>
            ExecuteSDSMAX(instruction, form);
        when ScalarOperation_SD_UMIN =>
            ExecuteSDUMIN(instruction, form);
        when ScalarOperation_SD_UMAX =>
            ExecuteSDUMAX(instruction, form);
        otherwise => unreachable;
    end;
end;
```
<!-- GENERATED-ASL-END: unit -->
