<!-- GENERATED FROM: asl/tile/model/execution/comparison.asl -->
# Comparison

**Normative ASL source:** `asl/tile/model/execution/comparison.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-TILE-MODEL-EXECUTION-COMPARISON}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-model-execution-comparison-purpose role=purpose-scope -->
## Purpose and scope

This unit defines Tile comparison and selection. TCMP compares two Tiles, TCMPS compares a Tile with a scalar, TSEL picks between two Tiles under a mask, and TSELS picks between a Tile and a scalar.

The instruction units reach it through `ExecuteTileCompare`, `ExecuteTileCompareScalar`, `ExecuteTileSelect`, and `ExecuteTileSelectScalar`. The unit also provides `TileCompareCUBEToGPRAs`, which block dispatch calls when a CUBE TCMP writes its predicate into a GPR.

<!-- PTO-READER-BLOCK: tile-model-execution-comparison-concepts role=concepts-state -->
## Concepts and visible state

A comparison produces one Boolean per coordinate. The destination carrier depends on the source layout:

- RowMajor sources write a legacy predicate Tile, one bit per element, through `TileInfoWithPredicateBit`.
- CUBE_M16 and CUBE_M32 sources delegate to `ExecuteTileCompareCellAs` in [ExecutionMask comparison](execution-mask-comparison.md), which writes a PredicateCell of `0x00` or `0x01` bytes.
- The GPR form packs one bit per coordinate into a 64-bit word.

`TileCompareElement` computes the Boolean and a five-bit status value. Integer types are compared after sign or zero extension, signed or unsigned as the type says. Floating types use `TileProfileFloatingCompare`.

<!-- PTO-READER-BLOCK: tile-model-execution-comparison-rules role=rules-interactions -->
## Rules and interactions

Floating comparison handles special values first. If either operand is a NaN, the result is TRUE only for NE, and the NV flag is set only when a NaN is signaling. Positive and negative zero compare equal. Other values are ordered by `TileFloatingOrderKey`, which maps a sign-magnitude encoding to an increasing unsigned key.

Each executor asserts its legality helper first. Compare executors OR the per-element status into one value and call `RecordNumericStatusFlags` once, after the loop. Select executors compute no numeric status.

After a RowMajor compare, `PredicateTileWithPadding` fills bits outside the valid region: Max pads with 1, Zero and Min pad with 0, and Null leaves them undefined. TSEL and TSELS, on both RowMajor and CUBE layouts, call `TileWithValidRegionDefined` and then `TileWithPadding` with the bundle PadValue.

For CUBE layouts, TSEL and TSELS read the PredicateCell byte and select the true source only when it is exactly `0x01`. Each coordinate first asks `BundleExecutionMaskActiveAt`; inactive coordinates take `BundleExecutionMaskDestinationValue`.

The GPR form starts from `TilePredicateGPRPaddingValue`: all zeros for Zero or Min, all ones for Max, and a profile value for Null that this model sets to zero. It then overwrites the bit `row + field x rows`, where `rows` is 16 for CUBE_M16 or 32 for CUBE_M32, for each active valid coordinate. When an ExecutionMask is in force, block dispatch then passes the word to `TileExecutionMaskPredicateGPRResult`, which sets each inactive valid bit to 0 under ZERO or to the old GPR bit under MERGE.

Design point: each executor copies its source Tiles (`left_tile`, `right_tile`, `source_tile`, `true_tile`, `false_tile`, `mask_tile`) before the loop and builds the result in a private `result`; the destination changes once, at the final assignment, so a destination that aliases a source still sees old source values.

Design point: a NaN makes every ordered relation FALSE and NE TRUE. This keeps `!EQ` and NE consistent even for NaN inputs.

<!-- PTO-READER-BLOCK: tile-model-execution-comparison-boundaries role=boundaries -->
## Architectural boundaries

`TileCompareDataTypeSupported` and `TileSelectDataTypeSupported` both accept the 16-type VEC arithmetic set: FP64, FP32, TF32, HF32, FP16, BF16, E4M3, E5M2, and signed and unsigned 8-, 16-, 32-, and 64-bit integers.

The GPR form further requires a CUBE_M16 or CUBE_M32 source and a GPR predicate type. The `high` selector is legal only for 8-bit types; it moves the first column to 2 for CUBE_M32 or 4 for CUBE_M16.

`TileProfileCompare` has no caller in the current ASL.

<!-- PTO-READER-BLOCK: tile-model-execution-comparison-example role=example-usage -->
## Non-normative reading example

TCMP with CMode LT compares two FP32 RowMajor Tiles with a valid region of 1 row by 4 columns.

| Column | Left source row | Right source row | LT result |
| --- | --- | --- | --- |
| 0 | 1.0 | 2.0 | 1 |
| 1 | quiet NaN | 1.0 | 0 |
| 2 | -0.0 | +0.0 | 0 |
| 3 | 2.0 | 2.0 | 0 |

The predicate bits for columns 0 to 3 are 1, 0, 0, 0. No NaN is signaling, so no flag is recorded. With CMode NE instead, columns 1 and 2 would give 1 and 0, because NaN is unequal to everything and the two zeros are equal.

<!-- PTO-READER-BLOCK: tile-model-execution-comparison-related role=related-owners-navigation -->
## Related owners

- [ExecutionMask comparison](execution-mask-comparison.md) owns the CUBE PredicateCell compare path.
- [Predicate carriers](predicate-carriers.md) owns the scalar GPR compare and the GPR-mask select forms.
- [Operand schema](../legality/operand-schema.md) defines the compare and select legality helpers.
- [Numeric status](../../../arch/state/numeric-status.md) defines the sticky flag register.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/tile/model/execution/comparison.asl -->
```asl
// PTO-UNIT: {"id":"PTO-TILE-MODEL-EXECUTION-COMPARISON","surface":"tile","classification":["model","execution","comparison"],"depends_on":["PTO-TILE-MODEL-EXECUTION-ELEMENTWISE","PTO-TILE-MODEL-LEGALITY-PREDICATE-CARRIERS","PTO-TILE-MODEL-STATE-TYPES"]}
// PTO-REQ-TEPL-COMPARISON-001: packed predicate compare and select semantics.
pure func TileCompareDataTypeSupported(data_type: TileDataType) => boolean
begin
    return TileVecArithmeticDataTypeSupported(data_type);
end;
pure func TileSelectDataTypeSupported(data_type: TileDataType) => boolean
begin
    return TileVecArithmeticDataTypeSupported(data_type);
end;
pure func TileCompareBoolean(
    comparison: TileComparison,
    left_less: boolean,
    equal: boolean) => boolean
begin
    case comparison of
        when TileComparison_EQ => return equal;
        when TileComparison_NE => return !equal;
        when TileComparison_LT => return left_less;
        when TileComparison_LE => return left_less || equal;
        when TileComparison_GT => return !left_less && !equal;
        when TileComparison_GE => return !left_less || equal;
    end;
end;
pure func TileFloatingOrderKey(
    data_type: TileDataType,
    value: Word) => Word
begin
    var carrier = value;
    var sign_mask = Zeros{PTO_XLEN};
    var width_mask = Ones{PTO_XLEN};
    if data_type == TileDataType_FP64 then
        sign_mask = Zeros{PTO_XLEN} + 0x8000000000000000;
    elsif data_type == TileDataType_FP32 ||
          data_type == TileDataType_TF32 ||
          data_type == TileDataType_HF32 then
        carrier = ZeroExtend{PTO_XLEN}(value[31:0]);
        sign_mask = Zeros{PTO_XLEN} + 0x80000000;
        width_mask = Zeros{PTO_XLEN} + 0xffffffff;
    elsif data_type == TileDataType_FP16 ||
          data_type == TileDataType_BF16 then
        carrier = ZeroExtend{PTO_XLEN}(value[15:0]);
        sign_mask = Zeros{PTO_XLEN} + 0x8000;
        width_mask = Zeros{PTO_XLEN} + 0xffff;
    elsif data_type == TileDataType_E4M3 ||
          data_type == TileDataType_E5M2 then
        carrier = ZeroExtend{PTO_XLEN}(value[7:0]);
        sign_mask = Zeros{PTO_XLEN} + 0x80;
        width_mask = Zeros{PTO_XLEN} + 0xff;
    else
        unreachable;
    end;
    if (carrier AND sign_mask) != Zeros{PTO_XLEN} then
        return (NOT carrier) AND width_mask;
    end;
    return carrier OR sign_mask;
end;
func TileProfileFloatingCompare(
    comparison: TileComparison,
    data_type: TileDataType,
    left: Word,
    right: Word) => (boolean, bits(5))
begin
    let left_class = TileNumericValueClass(data_type, left);
    let right_class = TileNumericValueClass(data_type, right);
    let signaling_nan =
        left_class == NumericValue_SignalingNaN ||
        right_class == NumericValue_SignalingNaN;
    if NumericValueClassIsNaN(left_class) ||
       NumericValueClassIsNaN(right_class) then
        return (
            comparison == TileComparison_NE,
            if signaling_nan then Zeros{5} + 1 else Zeros{5});
    end;
    let both_zero = NumericValueClassIsZero(left_class) &&
        NumericValueClassIsZero(right_class);
    let equal = both_zero || left == right;
    let left_less = if both_zero then FALSE else
        UInt(TileFloatingOrderKey(data_type, left)) <
        UInt(TileFloatingOrderKey(data_type, right));
    return (TileCompareBoolean(comparison, left_less, equal), Zeros{5});
end;

readonly func TileProfilePredicateNullGPRPadding() => Word
begin
    return Zeros{PTO_XLEN};
end;

readonly func TilePredicateGPRPaddingValue() => Word
begin
    case CurrentBundlePadValue() of
        when TilePad_Zero, TilePad_Min => return Zeros{PTO_XLEN};
        when TilePad_Max => return Ones{PTO_XLEN};
        when TilePad_Null => return TileProfilePredicateNullGPRPadding();
    end;
end;

func TileCompareElement(
    comparison: TileComparison,
    data_type: TileDataType,
    left: Word,
    right: Word) => (boolean, bits(5))
begin
    assert TileCompareDataTypeSupported(data_type);
    if TileDataTypeIsFloating(data_type) then
        return TileProfileFloatingCompare(
            comparison,
            data_type,
            left,
            right);
    end;
    let left_value = TileIntegerOperandValue(left, data_type);
    let right_value = TileIntegerOperandValue(right, data_type);
    let equal = left_value == right_value;
    let left_less = if TileDataTypeIsSigned(data_type) then
        SInt(left_value) < SInt(right_value) else
        UInt(left_value) < UInt(right_value);
    return (TileCompareBoolean(comparison, left_less, equal), Zeros{5});
end;

func TileProfileCompare(
    comparison: TileComparison,
    data_type: TileDataType,
    left: Word,
    right: Word) => Word
begin
    let (predicate, -) = TileCompareElement(
        comparison,
        data_type,
        left,
        right);
    return if predicate then Zeros{PTO_XLEN} + 1 else Zeros{PTO_XLEN};
end;

// CUBE predicate-carrier extension.  The legacy packed row-major path above is
// intentionally unchanged; these helpers are selected only for CUBE layouts.
pure func TileCubePredicateColumnBase(data_type: TileDataType,
                                      layout: TileLayout,
                                      high: boolean) => integer {0..8}
begin
    if TileElementBits(data_type) != 8 then return 0; end;
    if layout == TileLayout_CUBE_M32 then return if high then 2 else 0; end;
    return if high then 4 else 0;
end;
readonly func TileOperandsLegal_ExecuteTileCompareGPRAs(
    source_left: TileIndex, source_right: TileIndex, high: boolean,
    operation_type: TileDataType) => boolean
begin
    if !TileCompareDataTypeSupported(operation_type) ||
       !TileCubeNumericShapeMatch(source_left, source_right) then
        return FALSE;
    end;
    let left = _Tiles[[source_left]];
    if left.layout != TileLayout_CUBE_M16 && left.layout != TileLayout_CUBE_M32 then
        return FALSE;
    end;
    return TileCubePredicateGPRDataTypeSupported(operation_type) &&
           TileCubePredicateGPRShapeLegalAs(source_left, operation_type) &&
           (TileElementBits(operation_type) == 8 || !high) &&
           TileCarrierWidthCompatible(left.data_type, operation_type) &&
           TileCarrierWidthCompatible(
               _Tiles[[source_right]].data_type, operation_type) &&
           TileCubeNumericSourceLegalAs(source_left, operation_type) &&
           TileCubeNumericSourceLegalAs(source_right, operation_type);
end;
readonly func TileOperandsLegal_ExecuteTileCompareGPR(
    source_left: TileIndex, source_right: TileIndex, high: boolean) => boolean
begin
    let (operation_type_valid, operation_type) =
        ResolveTileCarrierOperationType(_Tiles[[source_left]].data_type);
    return operation_type_valid &&
           TileOperandsLegal_ExecuteTileCompareGPRAs(
               source_left, source_right, high, operation_type);
end;
```
<!-- GENERATED-ASL-END: unit -->
