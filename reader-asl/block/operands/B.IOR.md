---
id: PTO-BLOCK-B-IOR
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

```asl
let d = UInt(RegDst);
let n0 = UInt(RegSrc0);
let n1 = UInt(RegSrc1);
let n2 = UInt(RegSrc2);
let exec_mask = ExecMaskPresent == '1';
// Shared Decode restricts all four selectors to absolute GPR codes 0..23.
```

## Operation

```asl
let slot = ScalarBindingSlot();
let encoded_arity = if Block.tgpr2t && slot == 1 && !exec_mask then 1 else 3;

// A separated final Local CUBE GPR mask record faults before binding.
// TGPR2T checks B.IOR adjacency before installing a participating destination.
BindScalarIO(slot, d, n0, n1, n2, encoded_arity, exec_mask);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/operands/B.IOR.asl) — accepted fields and `PTO-B-IOR-BINDING-001`.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`.
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated operand legality.
- [commands.asl](../../../asl/block/model/dispatch/commands.asl#L175) — `CommandHandler_BindBundleScalarIO`.
- [scalar-bindings.asl](../../../asl/block/model/operands/scalar-bindings.asl) — `SetBundleScalarBindingWithExecutionMask`.
- [scalar-schema.asl](../../../asl/block/model/dispatch/scalar-schema.asl#L109) — slot selection, placement, effective arity and GPR-mask legality.
- [indexed-tlsu-range-command-stream.asl](../../../asl/block/model/dispatch/indexed-tlsu-range-command-stream.asl) — indexed TLSU adjacency marker and checks.
- [tgpr2t-schema.asl](../../../asl/block/model/dispatch/tgpr2t-schema.asl) — closed TGPR2T schema.
- [timg2col-parameters.asl](../../../asl/block/model/operands/timg2col-parameters.asl#L208) — exact packed parameter records.
- [block-exec-b-ior-ordered-gpr-001.asl](../../../tests/asl/block/operands/B.IOR/block-exec-b-ior-ordered-gpr-001.asl) — ordered GPR consumption.
- [block-bound-exec-mask-gpr-stream-001.asl](../../../tests/asl/block/model/dispatch/scalar-schema/block-bound-exec-mask-gpr-stream-001.asl) — explicit zero GPR mask word and final-record flag.

The command stores selectors, presence and the carrier flag. The completed
schema reads the GPRs before publishing any scalar result. A present zero
selector still names GPR0. Omission selects the operation's defaults, such as
a dense row stride for TLOAD/TSTORE. Nonzero unconsumed selectors reject.
Ordinary schemas use one record. TGPR2T uses three operation operands then one,
while TIMG2COL uses base/zero/zero then three parameter selectors. An eligible
Local CUBE GPR ExecutionMask appends one or two mask words after the
operation inputs, with the flag only in the final record. The second record
is source-only. Indexed TLSU preserves the first flagged record's legacy
base-plus-mask role. An unflagged first record uses the last two selectors as
full-width signed relative byte bounds unless both selectors are zero. A
descriptor plus GPR mask uses a contiguous final flagged record. Only the
participating PE checks the order of its bounds.

**Stage 2 architecture decision A.** A zero-mask B.IOT may retire
between the two TGPR2T records. If the block later binds a participating
destination, its required B.IOR pair must be physically adjacent. A
nonadjacent pair raises `Fault_BundleControl` before installing that
destination binding.

For the two-record Local CUBE GPR ExecutionMask, verify adjacency
before installing the final record. A separated pair raises
Fault_BundleControl. The TSELS positive and negative AVS cases
distinguish these paths.

Model commit `af25ac1e204b3e894ea35c485c4519deb10580a1` verifies
the TGPR2T adjacency and zero-only completion cases along with the
boundary above.
[Focused closure evidence](../../SCALAR_BLOCK_CLOSURE.md#block-operand-streams)
