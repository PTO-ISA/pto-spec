# PTO Reader ASL · Stage 2 Block header and ranges

**Non-normative Reader Pseudocode · Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`**

These ten commands latch block-header controls and operand selectors, then
attach source views and writer ranges to the immediately preceding binder.
The batch adds seven pages and reviews the three Stage 1 samples B.DIM,
B.DATR and B.SUBVIEW.

| Chapter group | Active owners | Reader pages | RECONCILED | DRAFT | BLOCKED | Binary forms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Dimensions and attributes | 5 | 5 | 5 | 0 | 0 | 7 |
| Bindings and range modifiers | 5 | 5 | 3 | 2 | 0 | 18 |
| **Batch** | **10** | **10** | **8** | **2** | **0** | **25** |

The Block surface has 11 pages for 76 active owners, including the earlier
[BSTART.VEC](block/execution/BSTART.VEC.md) example. The other 65 owners
remain outside this batch.

## Reviewed patterns

| Commands | Review points |
| --- | --- |
| [B.DIM](block/attributes/B.DIM.md), [C.B.DIMI](block/attributes/C.B.DIMI.md) | Bind the selected LB slot and preserve register-plus-immediate low-16 reduction versus unsigned immediate zero-extension. Both forms share a write-once value and presence latch. |
| [B.CATR](block/attributes/B.CATR.md), [B.DATR](block/attributes/B.DATR.md), [B.FPATR](block/attributes/B.FPATR.md) | Latch the independent controls and presence. Separate compulsory header checks from the consumer's checks for interpretation, type, execution masks and result effects. |
| [B.IOR](block/operands/B.IOR.md), [B.IOT](block/operands/B.IOT.md), [B.IOS](block/operands/B.IOS.md) | Keep field presence and reuse explicit. Record effective bindings in order and show the zero-participation branch and group opening. Resolve the encoded selectors and lifetime at the selected operation's consumption boundary. |
| [B.SUBVIEW](block/operands/B.SUBVIEW.md), [B.ASSEMBLE](block/operands/B.ASSEMBLE.md) | Check raw encoding and contiguous group role, skip discarded groups, compute the XLEN-wrapped offset and latch the selected range. Keep Local ParentRef and Shared reused destination distinct. |

The [Shared Primitive Registry v0.5.0](SHARED_PRIMITIVES.md) defines the
common latches, PE-mask decoding, command boundary and binder effects.

## Repository dispositions

- **B.CATR traps on successful commit even when atom=0.** StopBundleAt
  clears the block before saving the selected continuation. The dedicated
  AVS sets trap with atom clear and checks the saved clean context.
  [B.CATR](block/attributes/B.CATR.md),
  [StopBundleAt](../asl/block/model/lifecycle/enter-stop.asl),
  [post-commit trap AVS](../tests/asl/block/attributes/B.CATR/block-fault-b-catr-post-trap-001.asl)
- **B.DATR latches raw selectors after its header checks.** CMode 6 and
  7 reach the contextual check after raw decode. An active TLSU Function
  1 Atomic TSTORE with Canonicalize set admits those modes. Consumer
  schemas interpret controls including the union, predicate inversion
  and inactive-result behavior.
  [B.DATR](block/attributes/B.DATR.md),
  [command checks](../asl/block/model/dispatch/command-data-attributes.asl#L135)
- **TIMG2COL requires physical adjacency.** After its first B.IOR, the
  command stream rejects a non-B.IOR command before a binder can apply
  the zero-participation shortcut. This covers zero-mask B.IOT and B.IOS.
  [TIMG2COL parameter contract](../asl/block/model/operands/timg2col-parameters.asl#L208),
  [stream checks](../asl/block/model/dispatch/scalar-schema.asl#L37),
  [interleaved command AVS](../tests/asl/block/model/dispatch/scalar-schema/block-exec-timg2col-ior-stream-001.asl)
- **Local CUBE GPR-mask B.IOR records have a settled adjacency requirement.**
  The B.IOR contract requires contiguous records. The pinned generic
  Local CUBE model checks their count, order of fields and final flag
  without tracking intervening commands. The B.IOR page records the
  source-traced TSELS witness and preserves the contract.
  [B.IOR owner](../asl/block/operands/B.IOR.asl#L3),
  [GPR-mask schema](../asl/block/model/dispatch/scalar-schema.asl#L216),
  [B.IOR disposition](block/operands/B.IOR.md)
- **B.IOT has a settled four-effective-record cap.** The accepted owner
  requires rejection before a fifth effective binding is added. The
  pinned header path can append a fifth same-mask record while there
  is room in its 16-slot model array and none has set L. L terminates
  the effective stream. The Reader preserves the architectural cap
  and records the pinned-model gap.
  [B.IOT](block/operands/B.IOT.md),
  [append loop](../asl/block/model/operands/tile-bindings.asl#L275),
  [completion check](../asl/block/model/dispatch/descriptor-legality.asl#L433)
- **Shared B.SUBVIEW evaluates each selected PE's address.** Header
  capture retains both raw operands and the derived offset. Local
  materialization uses the captured value. Shared materialization
  recomputes the offset from the raw selector and immediate in each
  participating PE's private GPR context.
  [B.SUBVIEW](block/operands/B.SUBVIEW.md),
  [Shared contract](../asl/block/model/operands/shared-generation.asl#L26),
  [per-PE offset](../asl/block/model/operands/shared-bindings.asl#L2)

## Confirmed architecture decision

**Decision A.** A zero-mask B.IOT may retire between two TGPR2T B.IOR
records. If a participating destination is later bound, the two required
B.IOR records must be physically adjacent. An interleave raises
`Fault_BundleControl` before that destination binding is installed.
The zero-only completion case keeps its existing behavior.

The pinned stream guard admits the zero-mask B.IOT, and the closed
schema checks only the effective records. The two Reader pages apply
the confirmed rule and remain `DRAFT` while the pinned model differs.
There is no pending architecture choice in this batch.
[B.IOR](block/operands/B.IOR.md), [B.IOT](block/operands/B.IOT.md)

The concrete sequence is the passing TGPR2T CUBE_M32 block with
`0x0008e013` inserted between B.IOR selectors `(2,3,4)` and `(5,0,0)`
and its original participating destination still present.
[TGPR2T contract](../asl/tile/layout-and-rearrangement/layout/TGPR2T.asl#L3),
[stream guard](../asl/block/model/dispatch/scalar-schema.asl#L14),
[closed schema](../asl/block/model/dispatch/tgpr2t-schema.asl#L17),
[passing decoded TGPR2T fixture](../tests/asl/block/model/dispatch/tile-schema/block-exec-tile-schema-tgpr2t-001.asl),
[zero-only AVS](../tests/asl/block/model/dispatch/commands/block-exec-tgpr2t-zero-mask-002.asl)

## Verification

`python3 reader-asl/check_samples.py --block-header-ranges --scalar-alu --scalar-chapters`
checks chapter coverage, page sections and statuses, Decode field and
local bindings, helper calls, expected header effects and source links.
The retained Scalar checks run their existing reference points.

Separate authoring checks compared all 25 generated encoding forms,
118 field maps and 64 operand constraints with the pinned owners.
The subagent checked eight focused decode witnesses and 22 value
points for the PE mask table, dimension writes, and offset wrapping.
The parent matched a legal word against generated decoder priority for
each form and independently checked the eight PE modes and six width
boundaries. The interleave and fifth-binding witnesses are static source
traces. This batch used static and standalone value checks.

`python3 reader-asl/inventory.py --check` and
`python3 scripts/project_asl_catalogs.py --check` confirm the pinned
inventory and catalog projection.
