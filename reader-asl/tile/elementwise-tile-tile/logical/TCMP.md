---
id: PTO-TILE-TCMP
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.VEC selects TEPL Mode 0 Function 13 (0x00D).
RowMajor packed Predicate and CUBE PredicateCell use two numeric B.IOT
sources and a Tile destination. The CUBE GPR form uses a source-only B.IOT
and a B.IOR destination register.
The mutually exclusive RowMajor packed Predicate, CUBE PredicateCell, and
CUBE GPR forms share logical geometry. Omitted LB0 and LB1 supply one.
Ordinary omitted LB2 uses ValidCol. CUBE_M16/M32 geometry and GPR packing
derive from the admitted layout and operation type, including CUBE_M32
two-CELL-per-column mapping for 64-bit storage. Each numeric backing
type is independently checked for same-type or equal-width non-four-bit
reinterpretation. ExecutionMask participation is independent of the
operation predicate. RowMajor has no ExecutionMask carrier.
CMode 0–5 selects EQ, NE, LT, GT, LE, GE in that order. Codes 6
and 7 are rejected. Omitted B.DATR selects EQ and Null padding. For
a GPR producer with U8, S8, E4M3, or E5M2 operation type, Sat selects the
low or high column group.

```asl
let participate = Bundle.participating;
let gpr_carrier = Predicate.gpr_carrier;
let d = if gpr_carrier then None else Bundle.local_target;
let t = DecodeTileType(Bundle.data_type);
let rows = UInt(LB[1]);
let cols = UInt(LB[0]);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id) else Null;
let mask = Bundle.execution_mask;
let layout = Bundle.layout;
let w = TileElementBits(t);
let packed_rows = if layout == CUBE_M32 then 32 else 16;
let n = Bundle.local_source0;
let dest_reg = if gpr_carrier then Predicate.dest_reg else None;
let masked = Bundle.execution_mask_present;
let zero_inactive = Bundle.zero_inactive;
let cmp = if Bundle.datr_present then UInt(Bundle.cmode) else 0;
let high = gpr_carrier && w == 8 && Bundle.datr_present && Bundle.saturating;
let fields = if layout == CUBE_M32 || w == 32 then 2 else 4;
let first_col = if high then fields else 0;
let end_col = if gpr_carrier then Min(cols, first_col + fields) else cols;
let fp = TileDataTypeIsFloating(t);
let signed = TileDataTypeIsSigned(t);
let m = Bundle.local_source1;
```

## Operation

```asl
if !participate then return; end;

let left = Tile[n];
let right = Tile[m];
let old_word = if gpr_carrier && masked then GPR[dest_reg] else Zeros{64};
var word = if pad == Max then NOT Zeros{64} else Zeros{64};
var result = if gpr_carrier then None else NewLocalTile(d);
var flags = Zeros{5};
for row = 0 to rows - 1 do
    for col = first_col to end_col - 1 do
        let bit_index = row + (col - first_col) * packed_rows;
        var bit_value = '0';
        if Active(mask, row, col) then
            let x = Elem(left, row, col);
            let y = Elem(right, row, col);
            let unordered = fp && (FPIsNaN(t, x) || FPIsNaN(t, y));
            if unordered then
                bit_value = if cmp == 1 then '1' else '0';
                if FPIsSignalingNaN(t, x) || FPIsSignalingNaN(t, y) then
                    flags = flags OR '00001';
                end;
            else
                let both_zero = fp && x[w-2:0] == Zeros{w-1} &&
                    y[w-2:0] == Zeros{w-1};
                let equal = both_zero || x == y;
                let less = if both_zero then FALSE
                    else if fp then FPOrderedLess(t, x, y)
                    else if signed then SInt(x) < SInt(y)
                    else UInt(x) < UInt(y);
                var test = FALSE;
                case cmp of
                    when 0 => test = equal;
                    when 1 => test = !equal;
                    when 2 => test = less;
                    when 3 => test = !less && !equal;
                    when 4 => test = less || equal;
                    when 5 => test = !less || equal;
                end;
                bit_value = if test then '1' else '0';
            end;
        elsif gpr_carrier then
            bit_value = if zero_inactive then '0' else old_word[bit_index];
        else
            bit_value = Inactive(mask, row, col)[0];
        end;
        if gpr_carrier then
            word[bit_index] = bit_value;
        else
            result = PutPredBit(result, row, col, bit_value);
        end;
    end;
end;
if gpr_carrier then
    // The checked GPR write and sticky flags complete together.
    RaiseFPFlags(flags);
    GPR[dest_reg] = word;
else
    PublishTileGroup([(d, Pad(result, pad))], flags);
end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/elementwise-tile-tile/logical/TCMP.asl) — selector, closed forms and accepted contract.
- [Block completion](../../../../asl/block/model/commit/validation.asl) — participation, readiness and retirement.
- [Tile execution](../../../../asl/block/model/dispatch/tile-execution.asl) — participation boundary, preflight and Local publication.
- [Bundle operand binding](../../../../asl/block/model/dispatch/tile-instruction-operands.asl) — resolved operation operands.
- [Destination preparation](../../../../asl/block/model/dispatch/destination-operation.asl) — target sizing and writer effects.
- [Generated dispatch source](../../../../scripts/generate-asl-decoders) — prepared-destination legality and value routes.
- [ExecutionMask](../../../../asl/tile/model/execution/execution-mask-state.asl) — active coordinate and inactive destination policy.
- [Dimension rule](../../../../asl/block/model/schema/dimensions.asl) — effective LB values and decoded default geometry.
- [Closed bundle schema](../../../../asl/block/model/dispatch/comparison-schema.asl) — SelectedBundleClosedTCMPSchemaLegal.
- [RowMajor shape preflight](../../../../asl/block/model/dispatch/comparison-schema.asl) — SelectedBundleComparisonShapeMatches.
- [Value execution](../../../../asl/tile/model/execution/comparison-value.asl) — prepared Local Predicate or numeric result path.
- [Predicate carrier dispatch](../../../../asl/block/model/dispatch/predicate-destination.asl) — ResolveBundlePredicateDestination and ExecuteBundleComparisonGPRCarrier.
- [CUBE GPR carrier geometry](../../../../asl/tile/model/legality/predicate-carriers.asl) — TileCubePredicateGPRDataTypeSupported and TileCubePredicateFieldCount.
- [Eight-bit GPR carrier AVS](../../../../tests/asl/tile/model/execution/predicate-carriers/tile-exec-gpr-mask-eight-bit-001.asl) — low and high compare words across U8, S8, E4M3, E5M2.
- [Value execution](../../../../asl/tile/model/execution/comparison.asl) — TileCompareElement and TileCompareCUBEToGPRAs.
- [Value execution](../../../../asl/tile/model/execution/execution-mask-comparison.asl) — prepared PredicateCell writes and inactive merge.
- [Value execution](../../../../asl/tile/model/execution/predicate-carriers.asl) — TileCompareCUBEScalarToGPRAs and TileExecutionMaskPredicateGPRResult.
- [AVS tile-exec-tcmp-local64-decoded-cell-001](../../../../tests/asl/tile/elementwise-tile-tile/logical/TCMP/tile-exec-tcmp-local64-decoded-cell-001.asl) — focused source evidence.
- [AVS tile-exec-tcmp-local64-decoded-gpr-001](../../../../tests/asl/tile/elementwise-tile-tile/logical/TCMP/tile-exec-tcmp-local64-decoded-gpr-001.asl) — focused source evidence.
- [AVS tile-fault-tcmp-capacity-001](../../../../tests/asl/tile/elementwise-tile-tile/logical/TCMP/tile-fault-tcmp-capacity-001.asl) — focused source evidence.

Full carrier, type, encoding, shape, mask and capacity preflight precedes compare
payload snapshots. CUBE PredicateCell holds canonical U8 bytes 0x00/0x01 and
records the operation type as its basis. RowMajor packs a predicate bit per
coordinate. GPR results lay out consecutive column fields, each with 16 or
32 row bits; shift the selected eight-bit high group down into that word.
Max initializes unused GPR bits to one. Zero, Min, and the reference GPR
Null profile use zero. Null Tile padding is undefined.
Inactive MERGE uses the old carrier and inactive ZERO contributes zero.
Only active comparisons can produce NV.
