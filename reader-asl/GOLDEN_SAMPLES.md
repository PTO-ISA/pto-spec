# PTO Reader ASL · Golden samples and authoring conventions

**Non-normative Reader Pseudocode · Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`**

These pages are worked examples of the Reader format. Each sample links
to its current Decode, Operation, and reconciliation evidence. Check the
page header or the delivery status index for the semantic status of a
sample. Several complex patterns use DRAFT pages with explicit model
differences. [Shared primitives](SHARED_PRIMITIVES.md)

## Golden samples

| Family | What the reader can trace | Samples |
| --- | --- | --- |
| Scalar integer and shifts | Read Reg5, apply the encoded right modifier and shift, wrap at the selected width, and write the single or paired result in order. | [ADD](scalar/alu/ADD.md), [ADDW](scalar/alu/ADDW.md), [SLL](scalar/alu/SLL.md), [HL.DIVUW](scalar/alu/HL.DIVUW.md) |
| Scalar compare and transfer | Produce a comparison bit, latch a block condition, or compute a retained return address. | [CMP.EQ](scalar/bru/CMP.EQ.md), [SETC.EQ](scalar/bru/SETC.EQ.md), [ADDTPC](scalar/bru/ADDTPC.md), [SETRET](scalar/bru/SETRET.md) |
| Scalar floating point and conversion | Clear a sign bit directly for FABS. Bind types, rounding, status, and the extended destination carrier for arithmetic and conversion. | [FABS](scalar/fsu/FABS.md), [FADD](scalar/fsu/FADD.md), [FCVT](scalar/fsu/FCVT.md), [FCVTA](scalar/fsu/FCVTA.md) |
| Scalar addressing and memory | Derive address and scope, validate accesses, sample the data, record events, and write the result and updated base in their defined order. | [LD](scalar/agu/LD.md), [SD](scalar/agu/SD.md), [HL.LDP](scalar/agu/HL.LDP.md), [HL.LDI.PO](scalar/agu/HL.LDI.PO.md) |
| Scalar atomics | Show the queried old word, compare or replacement, conditional store and ordered writeback at the selected byte width. | [SWAPW](scalar/amo/SWAPW.md), [CASW](scalar/amo/CASW.md), [SC.W](scalar/amo/SC.W.md) |
| Scalar system state | Publish the WaitEvent operand and epoch, or retire after the matching collective release. | [BWE](scalar/sys/BWE.md), [SYNC.CORE](scalar/sys/SYNC.CORE.md) |
| Block header, operands and ranges | Distinguish selector and immediate binding, raw attribute latching, and active or discarded range groups. | [B.DIM](block/attributes/B.DIM.md), [B.DATR](block/attributes/B.DATR.md), [B.IOR](block/operands/B.IOR.md), [B.SUBVIEW](block/operands/B.SUBVIEW.md), [B.ASSEMBLE](block/operands/B.ASSEMBLE.md) |
| Block entry and completion | Snapshot the selected transfer, complete the predecessor, and install the new BARG only on the selected path. | [BSTART.VEC](block/execution/BSTART.VEC.md), [BSTART.ICALL](block/execution/BSTART.ICALL.md), [BSTART.SYS](block/execution/BSTART.SYS.md), [C.BSTOP](block/lifecycle/C.BSTOP.md) |
| Block frame, queue and bulk memory | Identify the captured frame value or queue word and the state written at completion. Bulk copy shows its byte loop and progress boundary. | [FRET.RA](block/lifecycle/FRET.RA.md), [HL.QPOP](block/lifecycle/HL.QPOP.md), [MCOPY](block/lifecycle/MCOPY.md) |
| Tile arithmetic and conversion | Traverse active logical coordinates and show the typed step, rounding, flags, inactive policy, padding, and output. | [TABS](tile/elementwise-tile-tile/logical/TABS.md), [TADD](tile/elementwise-tile-tile/arithmetic/TADD.md), [TADDS](tile/tile-scalar-and-immediate/arithmetic/TADDS.md), [TCVT](tile/elementwise-tile-tile/format-conversion/TCVT.md) |
| Tile compare, select and predicate carriers | Keep predicate production and consumer selection visible. Map GPR predicate lanes or PredicateCell bits to the selected coordinate. | [TCMP](tile/elementwise-tile-tile/logical/TCMP.md), [TSEL](tile/elementwise-tile-tile/logical/TSEL.md), [TGPR2T](tile/layout-and-rearrangement/layout/TGPR2T.md) |
| Tile reduction and broadcast | Make the axis, identity or seed, scan order, winner and broadcast coordinate explicit. | [TROWMAX](tile/reduce-and-expand/row-reduction/TROWMAX.md), [TCOLARGMAX](tile/reduce-and-expand/column-reduction/TCOLARGMAX.md), [TROWEXPAND](tile/reduce-and-expand/row-expansion/TROWEXPAND.md) |
| Tile GM and movement | Show source roles, byte address calculation, independent masks, partial progress or atomic service and output definedness. A pure move shows its payload copy and Shared completion. | [TLOAD](tile/memory-and-data-movement/regular/TLOAD.md), [TSTORE](tile/memory-and-data-movement/regular/TSTORE.md), [MGATHER_CAS](tile/memory-and-data-movement/irregular/MGATHER_CAS.md), [TMOV](tile/layout-and-rearrangement/layout/TMOV.md) |
| CUBE contraction and postprocess | Show M/N/K traversal, scale selection, product and sum rounding, accumulator or bias inputs, and raw or final publication. | [TMATMUL](tile/matrix-and-matrix-vector/matrix-matrix/TMATMUL.md), [TMATMUL_MX_ACC](tile/matrix-and-matrix-vector/matrix-matrix/TMATMUL_MX_ACC.md), [TGEMV_ACC](tile/matrix-and-matrix-vector/matrix-vector/TGEMV_ACC.md) |
| Tile generation, rearrangement and address output | Expose generation steps, raw byte mapping, indexed coordinates or the final address expression. | [TCI](tile/irregular-and-complex/initialization/TCI.md), [TPERMUTE](tile/layout-and-rearrangement/layout/TPERMUTE.md), [TSCATTER](tile/irregular-and-complex/layout/TSCATTER.md), [TLEA](tile/tile-scalar-and-immediate/arithmetic/TLEA.md) |

## Common conventions

1. **Bind the form before the effects.** Use the owner’s raw field names in
   Decode and short typed locals in Operation. Bind signed pieces,
   reserved selectors, omitted controls, and any fixed form values where
   they affect the result. Variant tables can supply constants to a shared
   Operation.
2. **Name the inputs and expose the computation.** Read via Reg5, GPR,
   Tile, SharedTile, or the appropriate memory or block accessor. Keep
   transforms, width changes, coordinate mapping, comparisons,
   arithmetic, and folds at the call site. Use a typed numeric primitive
   for shared rounding and special values.
3. **Show the result and the destination.** Include discarded Reg5 results,
   queue pushes, flags, writeback, memory or BARG effects, pad and
   definedness, and any additional output that can be observed. Snapshot
   sources before writes when aliases are legal.
4. **Keep shared mechanisms at their owning boundary.** Translation,
   access validation, readiness, and finalization can use a registry
   primitive. Expose the order or early return when changing it could
   change effects. A Block start shows the configuration effect and a Tile
   page shows the deferred computation at block completion.
5. **Use one vocabulary.** Reuse the registered spelling and signature.
   Format and profile arguments make differences explicit. Preserve the
   distinction between whole-PE participation and per-coordinate masking,
   and between Tile operation type and backing carrier. Link the spelling
   to its stable primitive anchor. Keep the ASL fragment as plain code.
   [Shared primitive lookup](SHARED_PRIMITIVES.md#find-a-primitive),
   [Scalar example](scalar/alu/ADD.md#operation),
   [Block example](block/attributes/B.DIM.md#operation),
   [Tile example](tile/elementwise-tile-tile/logical/TABS.md#operation)
6. **Keep the source trail with the page.** Internal reconciliation links
   the owner, the concrete execution path, and focused evidence. Record
   differences with a distinguishing input or state whenever possible
   and use the status in the page header.

[Stage 1 samples and original dispositions](STAGE_1.md) ·
[Stage 3 chapter evidence](STAGE_3.md#chapter-coverage)
