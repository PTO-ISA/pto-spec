# PTO Reader ASL · Stage 2 Scalar compare, floating, memory and atomic chapters

**Non-normative Reader Pseudocode · Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`**

This batch covers 327 active Scalar mnemonic owners. It contains 314 new
pages and reviews 13 Stage 1 examples. Each page carries its status and the
source path used to reconcile Decode and Operation. Scoped variants share
their mnemonic page and retain their own envelope Decode.

| Chapter | Active owners | Reader pages | RECONCILED | DRAFT | BLOCKED | Scoped encodings |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Compare and transfer (BRU) | 56 | 56 | 54 | 2 | 0 | 0 |
| Floating and conversion (FSU) | 29 | 29 | 29 | 0 | 0 | 0 |
| GM and addressing (AGU) | 183 | 183 | 183 | 0 | 0 | 531 |
| Atomic and DMA (AMO) | 59 | 59 | 59 | 0 | 0 | 174 |
| **Batch** | **327** | **327** | **325** | **2** | **0** | **705** |

With the [ALU chapter](STAGE_2_SCALAR_ALU.md), the Scalar surface has
432 Reader pages for 468 owners. Of those, 430 are reconciled and two are
drafts. The 34 Scalar SYS owners are outside this batch.

## Reviewed patterns

| Chapter | Representative pages and review points |
| --- | --- |
| BRU | [CMP.EQ](scalar/bru/CMP.EQ.md), [SETC.EQ](scalar/bru/SETC.EQ.md), [ADDTPC](scalar/bru/ADDTPC.md), [HL.SETRET](scalar/bru/HL.SETRET.md). Keep signed and unsigned comparisons explicit and distinguish Boolean register publication, commit condition, target transfer and return-address capture. Register jump alignment failure uses common trap entry. |
| FSU | [FABS](scalar/fsu/FABS.md), [FADD](scalar/fsu/FADD.md), [FCVT](scalar/fsu/FCVT.md), [FNMSUB](scalar/fsu/FNMSUB.md), [FEQS](scalar/fsu/FEQS.md), [FRECIP](scalar/fsu/FRECIP.md). Select source widths and rounding at the call site. Preserve signaling rules, sticky flags before publication, and the finite and special-value paths of each primitive. |
| AGU | [LD](scalar/agu/LD.md), [SD](scalar/agu/SD.md), [HL.LDP](scalar/agu/HL.LDP.md), [HL.LDI.PO](scalar/agu/HL.LDI.PO.md), [HL.PRF.A](scalar/agu/HL.PRF.A.md). Preserve operand transforms, selected access widths, address alignment, ordered probes, extension and pre/post base writeback. Keep prefetch address-returning forms distinct. |
| AMO | [SWAPW](scalar/amo/SWAPW.md), [CASW](scalar/amo/CASW.md), [LW.UMIN](scalar/amo/LW.UMIN.md), [LR.W](scalar/amo/LR.W.md), [SC.W](scalar/amo/SC.W.md), [DMA](scalar/amo/DMA.md). Expose the width-specific update, conditional publication, old-value extension, local reservation transition and DMA snapshot effects. |

[Shared Primitive Registry v0.4.0](SHARED_PRIMITIVES.md) defines all calls used
in the fragments. Ordinary GM and atomic forms default to Private scope.
The scoped carrier binds the admitted scope, original inner form and
carrier-length retirement. Prefetch and legacy DMA are excluded from that
carrier.

## Repository dispositions

- **ADDTPC and SETRET have a settled decode distinction.** A RegDst of 10
  selects the reviewed SETRET overlap for each instruction length. The
  ADDTPC and C.MOVI pages identify the alternate decode.
  [Reviewed overlaps](../asl/scalar/model/dispatch/top-level.asl),
  [ADDTPC](scalar/bru/ADDTPC.md), [SETRET](scalar/bru/SETRET.md),
  [C.MOVI](scalar/alu/C.MOVI.md)
- **Fixed-scale store addressing is settled.** Twenty-five fixed-scale
  store owners retain wording about encoded `shamt`. Their fields omit it.
  The generated decoder uses the fixed scale for each form. Each affected
  page records the wording discrepancy.
  [Representative SD page](scalar/agu/SD.md),
  [decoder generator](../scripts/generate-asl-decoders)
- **Reserved prefetch models reject at settled boundaries.** Raw matching
  recognizes the four explicit-model prefetch forms before model operand
  legality is checked. The accepted Scalar entry rule preserves entry
  into an active body-inactive bundle on a later fault. Reserved models
  reject before prefetch operand reads or effects. PRF and PRFI.U ignore
  their destination field. Only HL.PRF.A and HL.PRFI.UA publish an address.
  [Scalar entry contract](../asl/scalar/model/dispatch/top-level.asl#L26),
  [body-entry AVS](../tests/asl/scalar/model/dispatch/top-level/scalar-fault-body-entry-decoded-001.asl),
  [HL.PRF.A](scalar/agu/HL.PRF.A.md), [PRF](scalar/agu/PRF.md)
- **Paired loads keep both probes ahead of any payload access.** The
  executable path reads both payloads before emitting the ordered events.
  Reader `MemRead` combines each preflighted read and its event. No
  architectural effect intervenes between the executable model's two
  payload reads and their ordered events. Both results are written after
  the events.
  [Ordered pair example](scalar/agu/HL.LDP.md),
  [memory operations](../asl/scalar/model/agu/memory.asl)
- **SC.B/H/W/D have settled address and payload roles.** The mnemonic
  owners and executing memory path use SrcR for the address and SrcL for
  the payload. Common Scalar dispatch records SrcL as the GM obligation's
  base for these forms. The synchronous SC path does not perform a
  captured write from that bookkeeping field. The four pages record the
  discrepancy and describe the actual architectural memory effect.
  [SC.W](scalar/amo/SC.W.md), [Scalar entry](../asl/scalar/model/dispatch/top-level.asl),
  [AMO dispatch](../asl/scalar/model/dispatch/amo.asl),
  [captured obligation progress](../asl/tile/model/memory/gm-obligation-progress.asl)
- **The fused and special-value profiles are sourced directly.** The
  fused flags select subtraction of the addend and negation of the
  combined result independently. The executable rational exact-zero
  path encodes +0. The registry carries those reference paths.
  [FP special values](../asl/scalar/model/fsu/reference-scalar-fp-specials.asl),
  [fused finite path](../asl/scalar/model/fsu/reference-quantization.asl),
  [FSU arithmetic](../asl/scalar/model/fsu/arithmetic.asl)

## Confirmed architecture decision

| Pages | Decision A, confirmed by the operator | Pinned executable model |
| --- | --- | --- |
| [C.CMP.EQI](scalar/bru/C.CMP.EQI.md), [C.CMP.NEI](scalar/bru/C.CMP.NEI.md) | Unavailable implicit T#1 raises `Fault_IllegalInstruction` before the source read, compare, T push or sequential retirement, as for C.SLLI and C.SRLI. Any common bundle-body entry already performed is preserved. | The generated check sees no encoded source, and the implicit-source dispatch omits these forms. The read returns backing storage. With an empty reset queue and immediate zero, EQ pushes 1 and NE pushes 0, and both retire. |

Both Reader pages apply the confirmed readiness rule at the shared
Scalar operand boundary. They are `DRAFT` while the pinned executable
path still omits it. There is no pending architecture choice for this
batch.
[Scalar body-entry contract](../asl/scalar/model/dispatch/top-level.asl#L26),
[BRU dispatch](../asl/scalar/model/dispatch/bru.asl#L171),
[operand legality](../asl/scalar/model/types/operands.asl#L26),
[queue read](../asl/arch/programming-model/execution-context.asl#L97),
[reset initialization](../asl/arch/system-registers/addressing.asl#L32),
[C.SLLI readiness AVS](../tests/asl/scalar/alu/C.SLLI/scalar-fault-c-slli-readiness-001.asl)

## Verification

- `python3 reader-asl/check_samples.py --scalar-chapters --scalar-alu`
  checks the pinned page set, statuses, Decode field references, local
  names, registered calls, source links, scope map and selected effects.
  It also runs 14 Stage 1 and 20 Scalar ALU fixed-width reference points.
- Three GPT-6.2 Sol Medium subagents authored and checked the four
  chapters. Their focused checks compared BRU and FSU with 88 generated
  base decoder witnesses, 244 BRU reference points, and 84 conversion
  selector entries plus five fixed-rounding forms. AGU checks compared
  183 base forms and 531 scoped rows, with 19 address and load reference
  points. AMO checks compared 59 base and 174 scoped witnesses, with 114
  fixed-width reference points. These were temporary authoring checks.
- `python3 reader-asl/inventory.py --check` and
  `python3 scripts/project_asl_catalogs.py --check` confirm the pinned
  inventory and catalog projection. Verification for this batch consisted
  of source tracing, static checks and standalone reference calculations.
