---
id: PTO-BLOCK-BSTART-TIMG2COL
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// DataType admits 1..8, 13, 17..19, and 25..27.
let type_code = DataType;
let descriptor = BlockDescriptor {
    operation_class = TileMemory, selector = 28, data_type = type_code,
    form_identity = MatchedForm
};
```

## Operation

```asl
let start = TPC;
let next = start + 4;
if next[0] == '1' then InstructionPCFault(next); return; end;
if Block.active then
    if !CommitBlock(start) then return; end;
    if TPC != start then return; end;
end;

OpenBlock(start, TileMemory, Fallthrough, next, next, next, TRUE, descriptor);
```

### Dataflow at block completion

The common completion path short-circuits zero participation before
the specialized dataflow. For a participating block, two contiguous
source-only B.IOR records bind `(GMBase, zero, zero)` and
`(p0, p1, p2)`. The participating PEs agree on all four GPR values.
LB0, LB1 and LB2 supply ValidCol, ValidRow and TotalCol.

| Carrier | Unsigned fields |
|---|---|
| `p0` | `[15:0]` input height, `[31:16]` input width, `[47:32]` Cin, `[55:48]` kernel height, `[63:56]` kernel width |
| `p1` | `[7:0]`, `[15:8]`, `[23:16]`, `[31:24]` top, left, bottom, right padding. `[36:32]` and `[41:37]` height and width dilation. `[47:42]` and `[53:48]` height and width stride. `[63:54]` is zero in this version. |
| `p2` | `[31:0]` RowStart and `[63:32]` ColStart |

Each effective kernel span is `(kernel_extent - 1) * dilation + 1`. An output
extent is zero when the padded input extent is smaller than the span.
Otherwise it is `(padded_extent - span) DIV stride + 1`. Let `C0` be
`256 DIV element_bits` and round Cin up to a multiple of C0 to obtain
`PaddedCin`. The crop must fit within `Hout * Wout` rows and
`kernel_height * kernel_width * PaddedCin` columns. ColStart, ValidCol and
TotalCol are multiples of C0.

A singleton Shared writer takes all ValidRow rows. Cooperative output
partitions the rows across the four PEs. A Local M16 or M32 destination
takes 16 or 32 rows per PE respectively, clipped to the crop. Cooperative
Shared output uses 16 rows per PE for ValidRow at most 64 and 32 otherwise,
also clipped. Let `first_row` be the number of rows assigned to preceding
PEs, or zero for a singleton. For each valid logical destination cell
`(r, c)` in that writer's fragment, compute the source as follows. The
integer quotients in the coordinate formulas round down.

```text
expanded_row = RowStart + first_row + r
expanded_col = ColStart + c
out_h = expanded_row DIV Wout
out_w = expanded_row MOD Wout
kernel = expanded_col DIV PaddedCin
channel = expanded_col MOD PaddedCin
in_h = out_h * stride_h + (kernel DIV kernel_width) * dilation_h - pad_top
in_w = out_w * stride_w + (kernel MOD kernel_width) * dilation_w - pad_left
```

If either input coordinate is out of range or `channel >= Cin`, put a
defined raw zero in the destination cell and perform no memory read.
Otherwise compute the dense element index according to the source view.

| Source view | Dense element index | B.DATR Layout |
|---|---|---|
| ND | `(in_h * input_width + in_w) * Cin + channel` | NORM, ND2M16, ND2M32 |
| DN | `channel * input_height * input_width + in_h * input_width + in_w` | DN2ND, CUBE_M16, CUBE_M32 |

Read one little-endian element at `GMBase + index * element_bytes` after the
whole-crop address, translation and permission preflight. Publish its raw
element bits in the candidate. Physical tails remain undefined.

Local output publishes each nonempty PE's completed CUBE fragment. Singleton
Shared output atomically publishes the completed row-major Tile. Cooperative
Shared writers stage at cell offset `first_row * TotalCol DIV C0` with
`writer_rows * TotalCol DIV C0` payload cells. PE0 initializes, PE1 and PE2
continue, and PE3 finalizes publication, including coverage across any
untouched physical tail. A zero-row participant produces no GM reads or
payload writes.

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/execution/BSTART.TIMG2COL.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — DecodeBundleOperationDescriptor, CommandDecodedWord
- [descriptor-legality.asl](../../../asl/block/model/dispatch/descriptor-legality.asl) — BundleOperationDescriptorLegal
- [start.asl](../../../asl/block/model/dispatch/start.asl) — ExecuteDecodedBundleStartWithAcceptedApplicabilityRules
- [validation.asl](../../../asl/block/model/commit/validation.asl) — CompleteBundleAtWithAcceptedApplicabilityRules
- [begin.asl](../../../asl/block/model/lifecycle/begin.asl) — BeginBundleAt
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — command_bundle_kind, command_bundle_operation_class, command_bundle_transfer and command_bundle_selector
- [tile-execution.asl](../../../asl/block/model/dispatch/tile-execution.asl) — ExecuteBundleTileOperationLocallyWithAcceptedApplicabilityRules and specialized TIMG2COL route
- [scalar-schema.asl](../../../asl/block/model/dispatch/scalar-schema.asl) — DecodedBundleCommandKeepsTIMG2COLStreamLegal
- [timg2col-parameters.asl](../../../asl/block/model/operands/timg2col-parameters.asl) — BundleTIMG2COLParametersFromWords, BundleTIMG2COLIORBindingsPreflight
- [timg2col-schema.asl](../../../asl/block/model/dispatch/timg2col-schema.asl) — BundleTIMG2COLShapeLegal, BundleTIMG2COLCell and cohort geometry
- [timg2col-execution.asl](../../../asl/block/model/dispatch/timg2col-execution.asl) — BundleTIMG2COLStateLegal, BundleTIMG2COLBuildAndPublish and BundleTIMG2COLAbortFailedAttempt
- [timg2col-gm.asl](../../../asl/block/model/memory/timg2col-gm.asl) — BundleTIMG2COLPreflightGM, BundleTIMG2COLGMIndexND and BundleTIMG2COLGMIndexDN

Field and descriptor applicability checks precede the target-alignment check and any predecessor completion. An atomic drain can block completion; an incomplete non-Atomic predecessor remains active. A completed predecessor which selects another PC leaves the fetched start uninstalled. OpenBlock clears prior header state, initializes the fresh block and advances to its first header/body instruction.
Function 28 is recognized only with the pinned BSTART.TIMG2COL form identity. The descriptor check uses the command-only route, not a generic Tile selector. At completion BundleTIMG2COLStateLegal validates the present B.DATR, packed parameters, operand stream, crop and target. The GM preflight covers the complete crop on PEs having work. A failed attempt invokes specialized rollback for Local allocations or provisional Shared assembly. Shared LAST extends coverage to the end of parent capacity without inventing valid payload in the physical tail.
