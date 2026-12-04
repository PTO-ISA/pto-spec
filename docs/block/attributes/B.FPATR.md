<!-- GENERATED FROM: asl/block/attributes/B.FPATR.asl -->
# B.FPATR

**Normative ASL source:** `asl/block/attributes/B.FPATR.asl`

Latches complete-bundle matrix post-processing mode, reduction enables, and fixed-point descriptor controls.

## Normative identity {#PTO-INST-BLOCK-B-FPATR}

<!-- ndf: kind=executable level=L3 layer=block status=accepted -->

The current instruction contract is owned by the ASL source linked above.

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: block-b-fpatr-purpose role=purpose -->
## What B.FPATR does

`B.FPATR` (fixed-point post-processing attributes) is a 32-bit header command for CUBE matrix blocks such as `TMATMUL` and `TGEMV`. It latches one descriptor that controls what happens to the accumulator result before it is published: pre-quantization, activation, row and group maxima, logical transpose of Shared inputs, and scaling of an explicit FP32 accumulator `C`.

Every CUBE matrix block must contain exactly one `B.FPATR`. Other blocks must not contain one. The descriptor is written by `SetBundleFixedPointAttributeState`; see the [attribute schema model](../model/schema/attributes.md).

<!-- PTO-READER-BLOCK: block-b-fpatr-mechanism role=mechanism -->
## Placement and mechanism

`BundleFixedPointAttributesCanBePlaced` accepts the command only when a block is active and in its header, no `B.FPATR` is latched yet, the selected operation (if any) is a matrix operation, and no scalar, Tile, or Shared binding exists yet. Otherwise the command raises `Fault_BundleControl`.

The writer then checks the cross-field rules below. If they fail, it raises `Fault_TileLegality` and writes nothing.

Design point: `B.FPATR` must come before the bindings because it changes the operand schema. Enabled RowMax input, vector quantization parameters, vector PReLU parameters, and `CScale` add Local sources, and RowMax and GroupMax add destinations. The bindings that follow are checked against a schema that is already fixed.

<!-- PTO-READER-BLOCK: block-b-fpatr-inputs role=inputs-outputs -->
## Encoded fields

The fixed bits are `W=1` (bit 0), `Opcode=1` (bits 1 to 3), `Opc1=2` (bits 4 to 6), `Reserved=0` (bit 10), `ElementWiseEn=0` (bit 11), and `Func=2` (bits 12 to 14). The variable fields are:

- `TransA`, bit 7, and `TransB`, bit 8: logical transpose of a Shared A or B primary.
- `CScaleEn`, bit 9: per-row scaling of the explicit FP32 accumulator `C`.
- `MaxAbsEn`, bit 15: reduce by maximum absolute value instead of signed maximum.
- `RowMaxInit`, bit 16; `GroupMaxEn`, bit 17; `RowMaxEn`, bit 18.
- `GroupNCode`, bits 19 to 22: codes 0 to 9 select a group width of 0, 8, 16, 32, 48, 64, 80, 96, 112, or 128 columns.
- `ReluMode`, bits 23 to 25: codes 0 to 3 select none, ReLU, scalar LReLU/PReLU, and vector PReLU.
- `PreQuantMode`, bits 26 to 31: codes 0 to 5, 12, 13, 16 to 20, 23 to 28, and 32 to 39.

Values outside these code sets, or fixed-bit mismatches, do not decode and raise `Fault_IllegalInstruction`.

Design point: `PreQuantMode` is a closed code table. The ASL comment notes that `U8` is not a synonym for `S8`. Each nonzero code fixes both the required accumulator class (`S32` or `FP32`) and the output type; code 0 accepts `FP32`, `S32`, or `U32` and keeps that type.

<!-- PTO-READER-BLOCK: block-b-fpatr-effects role=effects -->
## Defaults, state, and outputs

All-zero fields mean: no pre-quantization, no activation, no group maximum, no row maximum, no transpose, and no `CScale`. The effective output type, `EffectiveDType`, is then the accumulator type.

Design point: omitting `B.FPATR` is not the same as an all-zero `B.FPATR`. A matrix block without one fails complete preflight with `Fault_BundleControl`, because the matrix operand schema requires the descriptor. The all-zero command is the way to request plain output.

When the block commits, `D`, `RowMaxOut`, and `GroupMaxOut` are published together as one output group. A rejected block publishes none of them. RowMax and GroupMax reduce the final encoded `D` values in `EffectiveDType`.

The descriptor is cleared when the block commits and is preserved with the pending block across trap save and recovery.

<!-- PTO-READER-BLOCK: block-b-fpatr-constraints role=constraints -->
## Legality and faults

Checked by the command, with `Fault_TileLegality`:

- `RowMaxInit` requires `RowMaxEn`.
- `GroupMaxEn` and a nonzero `GroupNCode` require each other.
- `MaxAbsEn` requires `RowMaxEn` or `GroupMaxEn`.

Checked by complete preflight, with `Fault_TileLegality`, before any effect:

- The accumulator type must match the `PreQuantMode` class. With `RowMaxEn` or `GroupMaxEn`, `EffectiveDType` must be `FP32`, `FP16`, or `BF16`.
- `TransA` or `TransB` requires that primary to be Shared. `CScaleEn` is accepted only by FP32 `TMATMUL.ACC` and `TMATMULMX.ACC`.
- Matrix `B.DATR` supplies only conversion controls: with `PreQuantMode` 0 or a shift mode (12, 13), `RMode` and `Sat` must be zero; with a fixed-rounding mode, `RMode` must be zero.
- If `B.DATR` sets `CCTRL[0]=1` (raw-partial output), every post-processing and reduction field must be zero; only legal `CScale` remains.

<!-- PTO-READER-BLOCK: block-b-fpatr-example role=example -->
## Non-normative worked example

This worked example is non-normative; it illustrates the current owner without replacing it.

```asm
B.FPATR None, None, 0, 0, 0, 0, 0, 0, 0, 0
```

This command requests plain output: with an `FP32` accumulator, `D` is published as `FP32`. A second `B.FPATR` in the same header raises `Fault_BundleControl`.

Now take `PreQuantMode` code 16, `ReluMode` 1, `GroupNCode` 2, `RowMaxEn=1`, and `GroupMaxEn=1`. Code 16 needs an `FP32` accumulator and outputs `BF16`, so `EffectiveDType` is `BF16` and both reductions are allowed; each group maximum covers 16 columns. Code 16 has fixed rounding, so the matrix `B.DATR` must leave `RMode` zero. With `PreQuantMode` code 2 instead, the output type is `S8`, and the same reduction enables fail preflight with `Fault_TileLegality`.
<!-- SUPPLEMENTARY-END -->

## Assembly

```asm
B.FPATR PreQuantMode, ReluMode, GroupNCode, RowMaxEn, GroupMaxEn, RowMaxInit, MaxAbsEn, TransA, TransB, CScaleEn
```

## Encoding

| Form | Kind | Bits | Match / mask | Constraints |
| --- | --- | ---: | --- | --- |
| b_fpatr_32_30c307e06d4a | L32 | 32 | 0x00002023 / 0x00007c7f | [{"field":"PreQuantMode","operator":"one-of","values":[0,1,2,3,4,5,12,13,16,17,18,19,20,23,24,25,26,27,28,32,33,34,35,36,37,38,39]},{"field":"ReluMode","operator":"one-of","values":[0,1,2,3]},{"field":"GroupNCode","operator":"one-of","values":[0,1,2,3,4,5,6,7,8,9]},{"field":"RowMaxEn","operator":"one-of","values":[0,1]},{"field":"GroupMaxEn","operator":"one-of","values":[0,1]},{"field":"RowMaxInit","operator":"one-of","values":[0,1]},{"field":"MaxAbsEn","operator":"one-of","values":[0,1]},{"field":"Func","operator":"one-of","values":[2]},{"field":"ElementWiseEn","operator":"one-of","values":[0]},{"field":"TransA","operator":"one-of","values":[0,1]},{"field":"TransB","operator":"one-of","values":[0,1]},{"field":"CScaleEn","operator":"one-of","values":[0,1]},{"field":"Reserved","operator":"one-of","values":[0]},{"field":"Opc1","operator":"one-of","values":[2]},{"field":"Opcode","operator":"one-of","values":[1]},{"field":"W","operator":"one-of","values":[1]}] |

### Fields

| Form | Field | Bits | Signedness | Pieces |
| --- | --- | ---: | --- | --- |
| b_fpatr_32_30c307e06d4a | PreQuantMode | 6 | encoding-defined | [{"instruction_lsb":26,"value_lsb":0,"width":6}] |
| b_fpatr_32_30c307e06d4a | ReluMode | 3 | encoding-defined | [{"instruction_lsb":23,"value_lsb":0,"width":3}] |
| b_fpatr_32_30c307e06d4a | GroupNCode | 4 | encoding-defined | [{"instruction_lsb":19,"value_lsb":0,"width":4}] |
| b_fpatr_32_30c307e06d4a | RowMaxEn | 1 | encoding-defined | [{"instruction_lsb":18,"value_lsb":0,"width":1}] |
| b_fpatr_32_30c307e06d4a | GroupMaxEn | 1 | encoding-defined | [{"instruction_lsb":17,"value_lsb":0,"width":1}] |
| b_fpatr_32_30c307e06d4a | RowMaxInit | 1 | encoding-defined | [{"instruction_lsb":16,"value_lsb":0,"width":1}] |
| b_fpatr_32_30c307e06d4a | MaxAbsEn | 1 | encoding-defined | [{"instruction_lsb":15,"value_lsb":0,"width":1}] |
| b_fpatr_32_30c307e06d4a | Func | 3 | encoding-defined | [{"instruction_lsb":12,"value_lsb":0,"width":3}] |
| b_fpatr_32_30c307e06d4a | ElementWiseEn | 1 | encoding-defined | [{"instruction_lsb":11,"value_lsb":0,"width":1}] |
| b_fpatr_32_30c307e06d4a | TransA | 1 | encoding-defined | [{"instruction_lsb":7,"value_lsb":0,"width":1}] |
| b_fpatr_32_30c307e06d4a | TransB | 1 | encoding-defined | [{"instruction_lsb":8,"value_lsb":0,"width":1}] |
| b_fpatr_32_30c307e06d4a | CScaleEn | 1 | encoding-defined | [{"instruction_lsb":9,"value_lsb":0,"width":1}] |
| b_fpatr_32_30c307e06d4a | Reserved | 1 | encoding-defined | [{"instruction_lsb":10,"value_lsb":0,"width":1}] |
| b_fpatr_32_30c307e06d4a | Opc1 | 3 | encoding-defined | [{"instruction_lsb":4,"value_lsb":0,"width":3}] |
| b_fpatr_32_30c307e06d4a | Opcode | 3 | encoding-defined | [{"instruction_lsb":1,"value_lsb":0,"width":3}] |
| b_fpatr_32_30c307e06d4a | W | 1 | encoding-defined | [{"instruction_lsb":0,"value_lsb":0,"width":1}] |

## Encoding class

- **Class:** `standalone-encoded`
- **Standalone opcode:** `yes`

## Encoded field closure

Every encoded field value is assigned here, owned by another mnemonic, or reserved by the normative ASL contract.

| Form | Field | Bits | Assigned | Other owner | Reserved | Architectural role | Encoded zero |
| --- | --- | ---: | --- | --- | --- | --- | --- |
| b_fpatr_32_30c307e06d4a | PreQuantMode | 6 | 0–5, 12–13, 16–20, 23–28, 32–39 | none | 6–11, 14–15, 21–22, 29–31, 40–63 | closed Matrix destination pre-quantization and output-type selector | No pre-quantization; D retains the FP32, S32, or U32 accumulator type. |
| b_fpatr_32_30c307e06d4a | ReluMode | 3 | 0–3 | none | 4–7 | pre-conversion activation multiplier selector | No activation. |
| b_fpatr_32_30c307e06d4a | GroupNCode | 4 | 0–9 | none | 10–15 | group maximum column-count selector | No group maximum; GroupMaxEn must also be zero. |
| b_fpatr_32_30c307e06d4a | RowMaxEn | 1 | 0–1 | none | none | row maximum input/output enable | No RowMax input or output. |
| b_fpatr_32_30c307e06d4a | GroupMaxEn | 1 | 0–1 | none | none | group maximum output enable | No GroupMax output. |
| b_fpatr_32_30c307e06d4a | RowMaxInit | 1 | 0–1 | none | none | row maximum initialization from RowMaxIn enable | Do not initialize RowMax from RowMaxIn. |
| b_fpatr_32_30c307e06d4a | MaxAbsEn | 1 | 0–1 | none | none | maximum-absolute-value reduction selector | Use signed maximum rather than maximum absolute value for enabled reductions. |
| b_fpatr_32_30c307e06d4a | Func | 3 | 2 | none | 0–1, 3–7 | fixed B.FPATR function discriminator equal to 2 | Encoded zero supplies numeric zero for the fixed B.FPATR function discriminator equal to 2. |
| b_fpatr_32_30c307e06d4a | ElementWiseEn | 1 | 0 | none | 1 | fixed complete-bundle selector equal to zero | Fixed zero selects complete-bundle Matrix post-processing. |
| b_fpatr_32_30c307e06d4a | TransA | 1 | 0–1 | none | none | logical transpose enable for a Shared A primary | Do not transpose Shared A. |
| b_fpatr_32_30c307e06d4a | TransB | 1 | 0–1 | none | none | logical transpose enable for a Shared B primary | Do not transpose Shared B. |
| b_fpatr_32_30c307e06d4a | CScaleEn | 1 | 0–1 | none | none | per-row FP32 accumulator C scaling enable | Do not scale the explicit FP32 accumulator C. |
| b_fpatr_32_30c307e06d4a | Reserved | 1 | 0 | none | 1 | fixed-zero reserved field | Bit 10 is fixed zero; every nonzero encoding is reserved. |
| b_fpatr_32_30c307e06d4a | Opc1 | 3 | 2 | none | 0–1, 3–7 | fixed command-class discriminator equal to 2 | Encoded zero supplies numeric zero for the fixed command-class discriminator equal to 2. |
| b_fpatr_32_30c307e06d4a | Opcode | 3 | 1 | none | 0, 2–7 | fixed block-attribute opcode discriminator equal to 1 | Encoded zero supplies numeric zero for the fixed block-attribute opcode discriminator equal to 1. |
| b_fpatr_32_30c307e06d4a | W | 1 | 1 | none | 0 | fixed 32-bit command-width discriminator equal to 1 | Encoded zero supplies numeric zero for the fixed 32-bit command-width discriminator equal to 1. |

- `b_fpatr_32_30c307e06d4a.PreQuantMode` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.
- `b_fpatr_32_30c307e06d4a.ReluMode` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.
- `b_fpatr_32_30c307e06d4a.GroupNCode` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.
- `b_fpatr_32_30c307e06d4a.Func` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.
- `b_fpatr_32_30c307e06d4a.ElementWiseEn` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.
- `b_fpatr_32_30c307e06d4a.Reserved` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.
- `b_fpatr_32_30c307e06d4a.Opc1` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.
- `b_fpatr_32_30c307e06d4a.Opcode` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.
- `b_fpatr_32_30c307e06d4a.W` reserved values: Reserved encodings raise Fault_IllegalInstruction before architectural effects.

## Operands and results

| Field | Architectural role |
| --- | --- |
| PreQuantMode | closed Matrix destination pre-quantization and output-type selector |
| ReluMode | pre-conversion activation multiplier selector |
| GroupNCode | group maximum column-count selector |
| RowMaxEn | row maximum input/output enable |
| GroupMaxEn | group maximum output enable |
| RowMaxInit | row maximum initialization from RowMaxIn enable |
| MaxAbsEn | maximum-absolute-value reduction selector |
| Func | fixed B.FPATR function discriminator equal to 2 |
| ElementWiseEn | fixed complete-bundle selector equal to zero |
| TransA | logical transpose enable for a Shared A primary |
| TransB | logical transpose enable for a Shared B primary |
| CScaleEn | per-row FP32 accumulator C scaling enable |
| Reserved | fixed-zero reserved field |
| Opc1 | fixed command-class discriminator equal to 2 |
| Opcode | fixed block-attribute opcode discriminator equal to 1 |
| W | fixed 32-bit command-width discriminator equal to 1 |

## Decode

<!-- GENERATED-ASL-BEGIN: decode source=asl/block/attributes/B.FPATR.asl -->
```asl
    let pre_quant = PreQuantMode;
    let activation = ReluMode;
    let group_n_code = GroupNCode;
    let row_max = RowMaxEn == '1';
    let group_max = GroupMaxEn == '1';
    let row_max_init = RowMaxInit == '1';
    let max_abs = MaxAbsEn == '1';
    let trans_a = TransA == '1';
    let trans_b = TransB == '1';
    let scale_c = CScaleEn == '1';
    // Shared Decode checks PreQuantMode, ReluMode and GroupNCode domains.
    // The encoding fixes Func=2, ElementWiseEn=0, Reserved=0, Opc1=2, Opcode=1, W=1.
```
<!-- GENERATED-ASL-END: decode -->

## Block composition

```asm
Required exactly once in a CUBE Matrix block after BSTART and before scalar or tile bindings and the first body instruction.
The complete block schema places mathematical Local sources first, then optional RowMaxIn, vector pre-quantization, and vector PReLU sources; Local destinations are D, optional RowMaxOut, then optional GroupMaxOut.
Scalar pre-quantization and LReLU/PReLU parameters use the dense B.IOR schema; LReLU-only consumes RegSrc0.
```

## Operation

<!-- GENERATED-ASL-BEGIN: operation source=asl/block/attributes/B.FPATR.asl -->
```asl
    // Placement and local reduction-control checks precede the latch.
    SetBundleFixedPointAttributeState(pre_quant, activation, group_n_code, row_max,
        group_max, row_max_init, max_abs, trans_a, trans_b, scale_c);
```
<!-- GENERATED-ASL-END: operation -->

## Defaults and encoded zero

- Encoded PreQuantMode=0 and ReluMode=0 disable pre-quantization and activation. GroupNCode=0 selects no group maximum. All four reduction enable bits default to disabled. TransA=0 and TransB=0 select no logical transpose; CScaleEn=0 disables accumulator scaling.
- Omitting B.FPATR is not a default for a CUBE Matrix block: complete-bundle preflight rejects the missing command before allocation or effects.
- CCTRL[0]=0 selects the final-output path. CCTRL[0]=1 requires final-output post-processing and auxiliary-output controls to remain zero except for legal accumulator-input CScale.

## Legality

- PreQuantMode accepts exactly codes 0..5, 12..13, 16..20, 23..28, and 32..39; all other six-bit codes are reserved.
- Each nonzero PreQuantMode accepts exactly its assigned S32 or FP32 accumulator class; code zero accepts FP32, S32, or U32 and preserves that type.
- ReluMode codes 0..3 select None, ReLU, scalar LReLU/PReLU, and vector PReLU; codes 4..7 are reserved.
- GroupNCode codes 0..9 select 0, 8, 16, 32, 48, 64, 80, 96, 112, and 128 columns; codes 10..15 are reserved.
- RowMaxInit requires RowMaxEn. GroupMaxEn requires nonzero GroupNCode and nonzero GroupNCode requires GroupMaxEn. MaxAbsEn requires RowMaxEn or GroupMaxEn.
- TransA and TransB are independent one-bit controls accepted only when the corresponding A or B primary is Shared. CScaleEn is accepted only by FP32 TMATMUL.ACC and TMATMULMX.ACC.
- Func=2, ElementWiseEn=0, Reserved[10]=0, Opc1=2, Opcode=1, and W=1 are fixed encoding discriminators.
- Matrix B.DATR supplies only destination conversion controls when B.FPATR is present: None requires RMode=NONE and Sat=0; fixed floating modes require RMode=NONE; fixed shift modes require RMode=NONE and Sat=0; programmable integer modes retain the complete rounding selector and final clamp/wrap control.
- The derived scalar/vector parameter count, Local source count, and Local destination count must fit the complete-bundle schema without duplicate destinations or illegal source/destination aliases.
- When matrix CCTRL[0]=1, PreQuantMode, ReluMode, GroupNCode, RowMaxEn, GroupMaxEn, RowMaxInit, and MaxAbsEn must all be zero; legal CScale remains an accumulator-input transform and D publishes the raw accumulator type.
- EffectiveDType is the accumulator type when PreQuantMode is zero and the assigned output type otherwise. If RowMaxEn or GroupMaxEn is enabled, EffectiveDType must be FP32, FP16, or BF16; RowMaxIn, RowMaxOut, and GroupMaxOut must all use that type.

## State effects

- Latch the accepted fixed-point post-processing descriptor once for the active block; bundle reset clears its presence and every field, including TransA, TransB, and CScaleEn.
- Trap save and recovery preserve the complete latched descriptor with the pending block.
- Successful execution selects any activation-dependent multiplier before destination conversion, encodes each final D value, reduces those final D values in EffectiveDType, and atomically commits all enabled outputs through the numeric-profile hook.
- CCTRL[0]=1 bypasses final-output post-processing and auxiliary publication while preserving legal CScale before raw accumulator-type D publication.

## Memory effects and ordering

### Memory effects

- none

### Ordering

- Complete field, B.DATR, operand-schema, alias, shape, and allocation preflight precedes every source consumption and destination effect.
- D, RowMaxOut, and GroupMaxOut are published as one atomic complete-block output group; rejection exposes none of them.
- Raw-partial CCTRL validation is part of complete preflight; transparent-cache hints cannot change B.FPATR legality, D publication, auxiliary-output suppression, faults, or numeric status.

## Exceptions

- Missing, duplicate, or non-CUBE-Matrix use raises Fault_BundleControl before operand consumption, allocation, payload, or destination effects.
- Decode-reserved field values do not decode and raise Fault_IllegalInstruction. Accepted encodings with inconsistent reduction enables, invalid B.DATR conversion controls, invalid parameters, malformed operand streams, illegal aliases, or invalid derived shapes raise Fault_TileLegality before effects.
- Fixed-bit mismatch does not decode as B.FPATR and is rejected by normal command decoding before this handler executes.

## Examples

- B.FPATR None, None, 0, 0, 0, 0, 0, 0, 0, 0
- B.FPATR S8Vector, LReLU, 2, 1, 1, 1, 1, 1, 1, 0
