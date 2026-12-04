---
id: PTO-TILE-TCVT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.VEC selects TEPL Mode 0 Function 27. BSTART DataType specifies
the source operation interpretation. B.IOT supplies the persistent source
and the prepared destination. Ordinary layouts use the B.DATR transform.
A CUBE_M16 or CUBE_M32 source uses NORM and retains its layout with
destination-type physical geometry. Its effective LB2 must equal one,
including when LB2 is explicitly one. Omitted LB2 uses ValidCol for
RowMajor. Omitted LB0 and LB1 each supply one. With an admitted
odd-column RowMajor pair, TSize is a capacity bound for the source’s retained
physical shape. A legacy power-of-two column profile derives the full
physical row count from TSize.

Use the following closed set of source/destination profiles, subject to
the selected layout and rounding requirements. For the common set,
use FP64, FP32, TF32, HF32, FP16, BF16, E4M3, E5M2, S64, U64, S32,
U32, S16, U16, S8 or U8.

| Source operation type | Destination operation type |
| --- | --- |
| Common set | Common set |
| Any of S4X2, U4X2 and the common integers | Any of S4X2, U4X2 and the common integers |
| FP32, FP16 or BF16 | E2M1X2 or E1M2X2 |
| E2M1X2 or E1M2X2 | FP32, FP16 or BF16 |
| FP16 or BF16 | E6M2 |
| E6M2 or RCPE6M2 | FP16 or BF16 |
| FP16, BF16 or FP32 | E8M0 |
| E8M0 | FP16, BF16 or FP32 |

E6M2 and RCPE6M2 profiles admit RNE or RNA. Packed integer conversion
applies integer width and signedness per logical lane. Shared TCVT
preflight rejects any other type pair with Fault_TileLegality before
destination allocation or conversion effects.

```asl
let participate = Bundle.participating;
let n = Bundle.local_source0;
let d = Bundle.local_target;
let t = DecodeTileType(Bundle.data_type);
let rows = UInt(LB[1]);       // Omitted LB1 has value one.
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let dst_type = if !Bundle.datr_present || Bundle.datr_type == DTYPE_NONE
    then t else DecodeTileType(Bundle.datr_type);
let rm = if Bundle.datr_present then Bundle.rmode else '000';
let sat = Bundle.datr_present && Bundle.saturating;
let mask = Bundle.execution_mask;
let integral = rm != '000' && t == dst_type &&
    (t == FP16 || t == BF16 || t == FP32 || t == FP64);
let rounding = if rm == '000' then
    (if TileDataTypeIsFloating(t) && TileDataTypeIsInteger(dst_type)
        then RTZ else RNE)
    else DecodeBundleRounding(rm);
```

## Operation

```asl
if !participate then return; end;

let source = Tile[n];
var result = NewLocalTile(d);
var flags = Zeros{5};
for row = 0 to rows - 1 do
    for col = 0 to cols - 1 do
        var value : ElemBits(dst_type);
        if Active(mask, row, col) then
            let x = Elem(source, row, col);
            let (converted, step_flags) = if integral then
                RoundIntegral(t, rounding, sat, x)
                else Convert(t, dst_type, rounding, sat, x);
            value = converted;
            flags = flags OR step_flags;
        else
            value = Inactive(mask, row, col);
        end;
        result = PutElem(result, row, col, value);
    end;
end;
PublishTileGroup([(d, Pad(result, pad))], flags);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/elementwise-tile-tile/format-conversion/TCVT.asl) — canonical fields, applicable forms and accepted contract.
- [validation.asl](../../../../asl/block/model/commit/validation.asl) — `CompleteBundleAtWithAcceptedApplicabilityRules`
- [tile-execution.asl](../../../../asl/block/model/dispatch/tile-execution.asl) — `ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules` → generated prepared-destination selection
- [destination-operation.asl](../../../../asl/block/model/dispatch/destination-operation.asl) — `ResolveBundleTileDestinationsForOperationAndWriterEffects`
- [tile-instruction-operands.asl](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — `BundleTileInstructionOperands`
- [generate-asl-decoders](../../../../scripts/generate-asl-decoders) — `ExecuteTileInstructionWithoutTimeWithDestinationValue` cases
- [tcvt-schema.asl](../../../../asl/block/model/dispatch/tcvt-schema.asl) — `SelectedBundleClosedTCVTSchemaLegal`
- [tcvt-destination.asl](../../../../asl/block/model/dispatch/tcvt-destination.asl) — `ResolveBundleTCVTCubeDestination`
- [numeric-control.asl](../../../../asl/block/model/dispatch/numeric-control.asl) — `ResolveTileNumericExecutionControl`
- [formats.asl](../../../../asl/tile/model/numeric/formats.asl) — `TCVTToValue`
- [tcvt-conversion.asl](../../../../asl/tile/model/numeric/tcvt-conversion.asl) — `ReferenceTCVTConvert` and `ReferenceTCVTRoundIntegral`
- [execution-mask-state.asl](../../../../asl/tile/model/execution/execution-mask-state.asl) — `BundleExecutionMaskActiveAt` and `BundleExecutionMaskDestinationValue`
- [elements.asl](../../../../asl/tile/model/definedness/elements.asl) — `TileWithValidRegionDefined` and `TileWithPadding`
- [dimensions.asl](../../../../asl/block/model/schema/dimensions.asl) — shared accepted dimension default.
- [reset.asl](../../../../asl/block/model/lifecycle/reset.asl) — effective value and presence resets.

An explicit FP64 destination is distinct from DTYPE_NONE. Shared preflight
covers the assigned type pairs, their pair-specific rounding and saturation
constraints, transforms, numeric encoding, Canonicalize=0, destination
width/capacity, and RTO rejection for the same-format integral form.
Conversion and mask coordinates count logical elements, including individual
four-bit packed subelements. For E8M0 the conversion primitive owns exponent
rounding, endpoint saturation and NaN/status behavior.

**TCVT-DEFAULT-ROUNDING.** A U32-backed FP32 value of 1.75 converts to
S32 value 1 under the default RTZ. [RowMajor default AVS](../../../../tests/asl/tile/elementwise-tile-tile/format-conversion/TCVT/tile-exec-tcvt-operation-default-002.asl)

**TCVT-CUBE-LB2.** Omission and explicit one select the same CUBE
geometry. Explicit two faults before allocation.
[CUBE geometry AVS](../../../../tests/asl/tile/elementwise-tile-tile/format-conversion/TCVT/tile-exec-tcvt-cube-bundle-002.asl), [CUBE LB2 fault AVS](../../../../tests/asl/tile/elementwise-tile-tile/format-conversion/TCVT/tile-fault-tcvt-cube-lb2-001.asl)

**TCVT-ORDINARY-LB2.** For RowMajor, omitted LB2 uses ValidCol in source
validation and destination preparation.
[RowMajor default AVS](../../../../tests/asl/tile/elementwise-tile-tile/format-conversion/TCVT/tile-exec-tcvt-operation-default-002.asl)

**TCVT-COMPACT-PAIR-PROFILE.** E3M2 to FP32 faults before allocation and
numeric status changes.
[Compact pair AVS](../../../../tests/asl/tile/elementwise-tile-tile/format-conversion/TCVT/tile-fault-tcvt-compact-pair-002.asl)

- [Resolved destination shape](../../../../asl/block/model/dispatch/destination-shape.asl) — RowMajor physical column resolver.
- [Common conversion](../../../../asl/tile/model/numeric/reference-conversion.asl) — PTO-COMMON-CONVERSION-001 and ReferenceCommonConvert.
- [Integral-mask AVS](../../../../tests/asl/tile/elementwise-tile-tile/format-conversion/TCVT/tile-exec-tcvt-integral-mask-001.asl) — active-only reads and integral rounding status.
- [Packed-pair AVS](../../../../tests/asl/tile/elementwise-tile-tile/format-conversion/TCVT/tile-exec-tcvt-packed-pairing-001.asl) — row-local subelement placement and packing.
- [Conversion profiles](../../../../asl/tile/model/numeric/e8m0-conversion.asl) — the closed type-pair gate and E8M0 exponent rules.
