<!-- GENERATED FROM: asl/scalar/fsu/FCVTN.asl -->
# FCVTN

**Normative ASL source:** `asl/scalar/fsu/FCVTN.asl`

FCVTN converts an FP64, FP32, FP16, or E4M3 source to U64/U32/U16/U8 or S64/S32/S16/S8 with fixed round-nearest mode.

## Normative identity {#PTO-INST-SCALAR-FCVTN}

<!-- ndf: kind=executable level=L3 layer=scalar status=accepted -->

The current instruction contract is owned by the ASL source linked above.

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: scalar-fcvtn-purpose role=purpose -->
## What FCVTN does

`FCVTN` converts a floating-point carrier to an integer carrier and writes the result to a Reg5 destination, using the round to nearest with ties to even rule.

The rounding rule is fixed by the mnemonic and is not read from a register field, so a program that needs this rounding can name it directly.

<!-- PTO-READER-BLOCK: scalar-fcvtn-mechanism role=mechanism -->
## Rounding a finite source into the integer destination

`SrcType` selects the source carrier and every code `0..3` is assigned, meaning FP64, FP32, FP16, and E4M3. `DstType` is a raw five-bit field: raw codes `0..3` select the unsigned destinations `UD`, `UW`, `UH`, and `UB`, raw codes `4..7` select the corresponding signed destinations `SD`, `SW`, `SH`, and `SB`, and raw codes `8..31` are reserved.

The source is normalised to the full word before the profile runs. The result rounds an already finite value into the integer destination, so the rounding decision happens once, when the fractional part is discarded. Round to the nearest integer and break an exact halfway point toward the even result, so `2.5` becomes `2` and `3.5` becomes `4`.

Design point: because the rule is a fixed part of the contract, the same source value always produces the same integer for this mnemonic, independently of the current rounding-mode field, and two programs that need different tie-break rules simply name different mnemonics.

<!-- PTO-READER-BLOCK: scalar-fcvtn-inputs-outputs role=inputs-outputs -->
## Inputs and output

- `SrcL` supplies the sole Reg5 source.
- `SrcType` selects the source carrier; every code `0..3` is assigned.
- `DstType` selects the destination integer width and signedness; codes `0..7` are assigned and codes `8..31` are reserved.
- `RegDst` selects the destination: codes `1..23` write the named absolute GPR, code `30` pushes the `U` queue, code `31` pushes the `T` queue, and code `0` plus codes `24..29` discard the result.

Reg5 source codes read absolute GPRs, `T#1..T#4`, or `U#1..U#4` without consuming a queue entry. Encoded zero in `SrcL` reads the architectural zero GPR.

<!-- PTO-READER-BLOCK: scalar-fcvtn-effects role=effects -->
## Effects and ordering

The integer result is normalised to the selected destination width and written once, and the flags the profile returns are ORed into the sticky numeric status. `TPC` then advances by `4` bytes. No memory, reservation, or descriptor state changes.

A NaN source publishes zero for the destination and an infinity source publishes the destination endpoint, and both cases record `NV` rather than raising a trap. The mnemonic does not saturate the result; saturation is disabled for scalar conversion.

<!-- PTO-READER-BLOCK: scalar-fcvtn-constraints role=constraints -->
## Type legality and the rounding field

Type legality is resolved before the first architectural source read: every `SrcType` is legal and `DstType` must be at most `7`. A reserved destination type, a fixed-bit mismatch, or an unavailable selected `T` or `U` source raises `Fault_IllegalInstruction` before any source, profile, destination, flag, queue, or `TPC` effect.

Every Reg5 destination code is assigned, so no destination encoding is illegal. The mnemonic does not consult the active rounding field, so changing that field does not change this instruction's result. Numeric status flags update sticky status and never raise a synchronous PTO trap.

<!-- PTO-READER-BLOCK: scalar-fcvtn-example role=example -->
## Non-normative example

This example illustrates the current owner and does not define arithmetic independently of the normative rule or active profile.

The canonical example is `fcvtn.fd2sd a0, ->a1`: GPR `a0` holds `0x4004000000000000`, standing for `2.5`, and the form whose encoded `DstType` selects `SD` writes `2` to the destination, because `2` is the even neighbour.

The companion example `fcvtn.fs2sw t#1, ->u` converts the FP32 carrier in the low word of the `T#1` entry to a signed 32-bit integer and pushes the result to the `U` queue.
<!-- SUPPLEMENTARY-END -->

## Assembly

```asm
fcvtn.{srcT2dstT} SrcL, ->{t, u, Rd}
```

## Encoding

| Form | Kind | Bits | Match / mask | Constraints |
| --- | --- | ---: | --- | --- |
| fcvtn_32_8714ba358d80 | L32 | 32 | 0x0000306b / 0x01f0707f | [{"field":"DstType","operator":"one-of","values":[0,1,2,3,4,5,6,7]}] |

### Fields

| Form | Field | Bits | Signedness | Pieces |
| --- | --- | ---: | --- | --- |
| fcvtn_32_8714ba358d80 | DstType | 5 | encoding-defined | [{"instruction_lsb":27,"value_lsb":0,"width":5}] |
| fcvtn_32_8714ba358d80 | RegDst | 5 | encoding-defined | [{"instruction_lsb":7,"value_lsb":0,"width":5}] |
| fcvtn_32_8714ba358d80 | SrcL | 5 | encoding-defined | [{"instruction_lsb":15,"value_lsb":0,"width":5}] |
| fcvtn_32_8714ba358d80 | SrcType | 2 | encoding-defined | [{"instruction_lsb":25,"value_lsb":0,"width":2}] |

## Encoding class

- **Class:** `standalone-encoded`
- **Standalone opcode:** `yes`

## Encoded field closure

Every encoded field value is assigned here, owned by another mnemonic, or reserved by the normative ASL contract.

| Form | Field | Bits | Assigned | Other owner | Reserved | Architectural role | Encoded zero |
| --- | --- | ---: | --- | --- | --- | --- | --- |
| fcvtn_32_8714ba358d80 | DstType | 5 | 0–7 | none | 8–31 | destination carrier selector | Encoded zero selects the 64-bit destination carrier; it is not omission. |
| fcvtn_32_8714ba358d80 | RegDst | 5 | 0–31 | none | none | Reg5 destination or discard | Encoded zero discards the result. |
| fcvtn_32_8714ba358d80 | SrcL | 5 | 0–31 | none | none | left or sole Reg5 source | Encoded zero reads the architectural zero GPR. |
| fcvtn_32_8714ba358d80 | SrcType | 2 | 0–3 | none | none | source carrier selector | Encoded zero selects the 64-bit source carrier; it is not omission. |

- `fcvtn_32_8714ba358d80.DstType` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.

## Operands and results

| Field | Architectural role |
| --- | --- |
| DstType | destination carrier selector |
| RegDst | Reg5 destination or discard |
| SrcL | left or sole Reg5 source |
| SrcType | source carrier selector |

## Decode

<!-- GENERATED-ASL-BEGIN: decode source=asl/scalar/fsu/FCVTN.asl -->
```asl
    let d = UInt(RegDst);
    let n = UInt(SrcL);
    var src_type: TileDataType;
    case SrcType of
        when '00' => src_type = TileDataType_FP64;
        when '01' => src_type = TileDataType_FP32;
        when '10' => src_type = TileDataType_FP16;
        when '11' => src_type = TileDataType_E4M3;
    end;
    var dst_type: TileDataType;
    case DstType of
        when '00000' => dst_type = TileDataType_U64;
        when '00001' => dst_type = TileDataType_U32;
        when '00010' => dst_type = TileDataType_U16;
        when '00011' => dst_type = TileDataType_U8;
        when '00100' => dst_type = TileDataType_S64;
        when '00101' => dst_type = TileDataType_S32;
        when '00110' => dst_type = TileDataType_S16;
        when '00111' => dst_type = TileDataType_S8;
    end;
    // Shared Decode rejects DstType 8 through 31.
    let width = TileElementBits(src_type);
    let rounding = NumericRound_RNE;
    let signed_result = UInt(DstType) >= 4;
    let dst_width = TileElementBits(dst_type);
```
<!-- GENERATED-ASL-END: decode -->

## Operation

<!-- GENERATED-ASL-BEGIN: operation source=asl/scalar/fsu/FCVTN.asl -->
```asl
    let source = Reg5(n);
    let (converted, flags) = ScalarFPToIntegerProfile(rounding, ScalarFPToIntegerDestinationTypeCode(DstType),
        ScalarConvertFloatingTypeCode(SrcType), ZeroExtend{PTO_XLEN}(source[width-1:0]));

    let result = if signed_result then SignExtend{PTO_XLEN}(converted[dst_width-1:0])
                 else ZeroExtend{PTO_XLEN}(converted[dst_width-1:0]);
    ScalarFPRecordFlags(flags);
    Reg5(d) = result;
```
<!-- GENERATED-ASL-END: operation -->

## Defaults and encoded zero

- Every displayed operand field is encoded explicitly; encoded zero is a value and never denotes omission.
- SrcType codes 0..3 select FP64, FP32, FP16, and E4M3; every code is assigned.
- DstType raw codes 0..3 select UD/UW/UH/UB, raw codes 4..7 select SD/SW/SH/SB, and raw codes 8..31 are reserved.

## Legality

- Every Reg5 source uses codes 0..23 for absolute GPRs, 24..27 for T#1..T#4, and 28..31 for U#1..U#4 without consumption.
- Every Reg5 destination is assigned: codes 1..23 write GPRs, 30 pushes U, 31 pushes T, and 0 plus 24..29 discard only the result.
- Every SrcType code is assigned: 0, 1, 2, and 3 select FP64, FP32, FP16, and E4M3.
- DstType raw codes 0 through 3 map to unsigned 64-, 32-, 16-, and 8-bit results; raw codes 4 through 7 map to the corresponding signed results; raw codes 8 through 31 are reserved.

## State effects

- FCVTN converts an FP64, FP32, FP16, or E4M3 source to U64/U32/U16/U8 or S64/S32/S16/S8 with fixed round-nearest mode.
- The selected numeric profile returns an exact NV, DZ, OF, UF, NX vector which is ORed into existing sticky CORE_STATE flags.
- The pto-v0 reference profile uses the same deterministic conversion rule and flags as TCVT for every shared scalar type pair; scalar conversion supplies saturation disabled.
- Destination codes 1..23 write GPRs, 30 pushes U, 31 pushes T, and 0 plus 24..29 discard the result.
- Successful execution advances TPC by four bytes.

## Memory effects and ordering

### Memory effects

- none

### Ordering

- Validate every encoded type before the first architectural source read or profile call.
- Snapshot every explicit source before flag or destination effects; duplicate sources, destination aliases, and same-queue read-then-push observe pre-instruction values.
- Accumulate produced flags, publish or discard the destination, and then advance TPC.

## Exceptions

- A fixed-bit mismatch, reserved SrcType, reserved DstType where present, or unavailable selected T/U source raises Fault_IllegalInstruction before source, profile, destination, flag, queue, or TPC effects.
- Numeric profile flags update sticky status and do not themselves raise a synchronous PTO trap.

## Examples

- fcvtn.fd2sd a0, ->a1
- fcvtn.fs2sw t#1, ->u
