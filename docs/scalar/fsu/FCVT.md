<!-- GENERATED FROM: asl/scalar/fsu/FCVT.asl -->
# FCVT

**Normative ASL source:** `asl/scalar/fsu/FCVT.asl`

FCVT converts an FP64, FP32, FP16, or E4M3 source to any of those four floating destinations through the common scalar/TCVT profile.

## Normative identity {#PTO-INST-SCALAR-FCVT}

<!-- ndf: kind=executable level=L3 layer=scalar status=accepted -->

The current instruction contract is owned by the ASL source linked above.

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: scalar-fcvt-purpose role=purpose -->
## What FCVT does

`FCVT` converts one selected floating-point carrier into another floating-point carrier and writes the result to a Reg5 destination. Both sides stay in the floating-point domain, so no integer rounding rule applies.

The pair of types is chosen by two encoded fields, which makes one mnemonic cover the whole cross product of the four supported floating formats.

<!-- PTO-READER-BLOCK: scalar-fcvt-mechanism role=mechanism -->
## How the conversion is computed

`SrcType` selects the source carrier and `DstType` the destination carrier. Codes `0`, `1`, `2`, and `3` mean FP64, FP32, FP16, and E4M3 on both sides, so every source code is assigned and destination codes `4` through `31` are reserved.

The source value is normalised to the full word before the profile runs, and the result is normalised again to the destination width. Widening a narrow source therefore zero-extends it rather than reinterpreting neighbouring bits.

The conversion runs with the active rounding mode, which the model reads from `core_state[39:37]`, and returns an exact `NV`, `DZ`, `OF`, `UF`, `NX` vector that is ORed into the sticky numeric status.

Design point: rounding is read from the register field rather than fixed by the mnemonic, so a program that needs a particular tie-break rule writes that rule once and every `FCVT` in the region obeys it.

<!-- PTO-READER-BLOCK: scalar-fcvt-inputs-outputs role=inputs-outputs -->
## Inputs and output

- `SrcL` supplies the sole Reg5 source.
- `SrcType` selects the source carrier; every code `0..3` is assigned.
- `DstType` selects the destination carrier; codes `0..3` are assigned and codes `4..31` are reserved.
- `RegDst` selects the destination: codes `1..23` write the named absolute GPR, code `30` pushes the `U` queue, code `31` pushes the `T` queue, and code `0` plus codes `24..29` discard the result.

Reg5 source codes read absolute GPRs, `T#1..T#4`, or `U#1..U#4` without consuming a queue entry. Encoded zero in `SrcL` reads the architectural zero GPR.

<!-- PTO-READER-BLOCK: scalar-fcvt-effects role=effects -->
## Effects and ordering

The converted carrier is written once, normalised to the destination width, and `TPC` then advances by `4` bytes. No memory, reservation, or descriptor state changes.

A NaN source publishes the canonical NaN of the destination format. An infinity source publishes an infinity when the destination format has one; when it does not, as with an E4M3 destination, the result is the canonical NaN of that format with `OF` and `NX` recorded. The instruction writes no predicate or bundle state, and it is the destination write, not the profile call, that publishes the result.

<!-- PTO-READER-BLOCK: scalar-fcvt-constraints role=constraints -->
## Assigned source codes and reserved destination codes

Type legality is resolved before the first architectural source read: every `SrcType` is legal here, while a `DstType` above `3` is reserved. A reserved destination type, a fixed-bit mismatch, or an unavailable selected `T` or `U` source raises `Fault_IllegalInstruction` before any source, profile, destination, flag, queue, or `TPC` effect.

Every Reg5 destination code is assigned, so no destination encoding is illegal. Numeric status flags update sticky status and never raise a synchronous PTO trap.

<!-- PTO-READER-BLOCK: scalar-fcvt-example role=example -->
## Non-normative example

This example illustrates the current owner and does not define arithmetic independently of the normative rule or active profile.

The canonical widening example is `fcvt.fd2fs a0, ->a1`: GPR `a0` holds `0x3ff0000000000000`, standing for FP64 `1.0`, and GPR `a1` receives `0x3f800000`, the FP32 encoding of `1.0` in the low word, zero-extended.

The companion example `fcvt.fs2fd t#1, ->u` widens the FP32 carrier in the low word of the `T#1` entry to FP64 and pushes the result to the `U` queue.
<!-- SUPPLEMENTARY-END -->

## Assembly

```asm
fcvt.{srcT2dstT} SrcL, ->{t, u, Rd}
```

## Encoding

| Form | Kind | Bits | Match / mask | Constraints |
| --- | --- | ---: | --- | --- |
| fcvt_32_1102f5aeeda9 | L32 | 32 | 0x0000006b / 0x01f0707f | [{"field":"DstType","operator":"one-of","values":[0,1,2,3]}] |

### Fields

| Form | Field | Bits | Signedness | Pieces |
| --- | --- | ---: | --- | --- |
| fcvt_32_1102f5aeeda9 | DstType | 5 | encoding-defined | [{"instruction_lsb":27,"value_lsb":0,"width":5}] |
| fcvt_32_1102f5aeeda9 | RegDst | 5 | encoding-defined | [{"instruction_lsb":7,"value_lsb":0,"width":5}] |
| fcvt_32_1102f5aeeda9 | SrcL | 5 | encoding-defined | [{"instruction_lsb":15,"value_lsb":0,"width":5}] |
| fcvt_32_1102f5aeeda9 | SrcType | 2 | encoding-defined | [{"instruction_lsb":25,"value_lsb":0,"width":2}] |

## Encoding class

- **Class:** `standalone-encoded`
- **Standalone opcode:** `yes`

## Encoded field closure

Every encoded field value is assigned here, owned by another mnemonic, or reserved by the normative ASL contract.

| Form | Field | Bits | Assigned | Other owner | Reserved | Architectural role | Encoded zero |
| --- | --- | ---: | --- | --- | --- | --- | --- |
| fcvt_32_1102f5aeeda9 | DstType | 5 | 0–3 | none | 4–31 | destination carrier selector | Encoded zero selects the 64-bit destination carrier; it is not omission. |
| fcvt_32_1102f5aeeda9 | RegDst | 5 | 0–31 | none | none | Reg5 destination or discard | Encoded zero discards the result. |
| fcvt_32_1102f5aeeda9 | SrcL | 5 | 0–31 | none | none | left or sole Reg5 source | Encoded zero reads the architectural zero GPR. |
| fcvt_32_1102f5aeeda9 | SrcType | 2 | 0–3 | none | none | source carrier selector | Encoded zero selects the 64-bit source carrier; it is not omission. |

- `fcvt_32_1102f5aeeda9.DstType` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.

## Operands and results

| Field | Architectural role |
| --- | --- |
| DstType | destination carrier selector |
| RegDst | Reg5 destination or discard |
| SrcL | left or sole Reg5 source |
| SrcType | source carrier selector |

## Decode

<!-- GENERATED-ASL-BEGIN: decode source=asl/scalar/fsu/FCVT.asl -->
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
        when '00000' => dst_type = TileDataType_FP64;
        when '00001' => dst_type = TileDataType_FP32;
        when '00010' => dst_type = TileDataType_FP16;
        when '00011' => dst_type = TileDataType_E4M3;
    end;
    // Shared Decode rejects DstType 4 through 31.
    let width = TileElementBits(src_type);
    let dst_width = TileElementBits(dst_type);
```
<!-- GENERATED-ASL-END: decode -->

## Operation

<!-- GENERATED-ASL-BEGIN: operation source=asl/scalar/fsu/FCVT.asl -->
```asl
    let source = Reg5(n);
    let (result, flags) = ScalarFPConvertProfile(ScalarFPActiveRoundingMode(), DstType, ScalarConvertFloatingTypeCode(SrcType),
        ZeroExtend{PTO_XLEN}(source[width-1:0]));

    ScalarFPRecordFlags(flags);
    Reg5(d) = ZeroExtend{PTO_XLEN}(result[dst_width-1:0]);
```
<!-- GENERATED-ASL-END: operation -->

## Defaults and encoded zero

- Every displayed operand field is encoded explicitly; encoded zero is a value and never denotes omission.
- SrcType codes 0..3 select FP64, FP32, FP16, and E4M3; every code is assigned.
- DstType codes 0..3 select FP64, FP32, FP16, and E4M3; codes 4..31 are reserved.

## Legality

- Every Reg5 source uses codes 0..23 for absolute GPRs, 24..27 for T#1..T#4, and 28..31 for U#1..U#4 without consumption.
- Every Reg5 destination is assigned: codes 1..23 write GPRs, 30 pushes U, 31 pushes T, and 0 plus 24..29 discard only the result.
- Every SrcType code is assigned: 0, 1, 2, and 3 select FP64, FP32, FP16, and E4M3.
- DstType codes 0 through 3 select FP64, FP32, FP16, and E4M3; codes 4 through 31 are reserved.

## State effects

- FCVT converts an FP64, FP32, FP16, or E4M3 source to any of those four floating destinations through the common scalar/TCVT profile.
- The selected numeric profile returns an exact NV, DZ, OF, UF, NX vector which is ORed into existing sticky CORE_STATE flags.
- The pto-v0 reference profile uses the same deterministic conversion rule and flags as TCVT for every shared scalar type pair; scalar conversion supplies saturation disabled.
- Destination codes 1..23 write GPRs, 30 pushes U, 31 pushes T, and 0 plus 24..29 discard only the result.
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

- fcvt.fd2fs a0, ->a1
- fcvt.fs2fd t#1, ->u
