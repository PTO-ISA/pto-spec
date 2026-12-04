---
id: PTO-BLOCK-B-ASSEMBLE
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let init = INIT == '1';
let last = LAST == '1';
let n = UInt(RegSrc);
let imm = uimm11;
let size = UInt(WriterSizeCode);
// Shared Decode requires an absolute GPR and a raw size in 0..12.
```

## Operation

```asl
// The contiguous group must be open.
if RangeGroup.discarded then return; end;

// INIT uses the allocating destination. A continuation uses the final
// Local source as the ParentRef or the source-form Shared ID as the reused
// destination. The continuation operand must encode reuse.
let offset : bits(PTO_XLEN) = GPR[n] + ZeroExtend{PTO_XLEN}(imm);
BindAssemble(init, last, n, imm, size, offset);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/operands/B.ASSEMBLE.asl) — accepted fields, encoding forms and contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`.
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated `CommandFormOperandsLegal`.
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — `CommandHandler_ApplyBundleAssemble`.
- [range-modifiers.asl](../../../asl/block/model/operands/range-modifiers.asl) — `BundleRangeAssembleLegal` and `RecordBundleRangeAssemble`.
- [local-generation.asl](../../../asl/block/model/operands/local-generation.asl) — Local writer ranges and publication.
- [shared-generation.asl](../../../asl/block/model/operands/shared-generation.asl) — Shared generation selection and collective publication.
- [shared-generation-pe-requests.asl](../../../asl/block/model/operands/shared-generation-pe-requests.asl) — Shared per-PE requests.
- [block-exec-b-assemble-001.asl](../../../tests/asl/block/operands/B.ASSEMBLE/block-exec-b-assemble-001.asl) — range carrier behavior.

Raw validation precedes the discarded-group shortcut. A live group checks
role order and requires nonzero size, with Local codes 1–10 and Shared codes
1–12. After reading the offset, the recorder rejects a last-use continuation
binder before reclassifying a Local source or storing a modifier. INIT/LAST
choose the writer phase. WriterSizeCode always describes the current writer
extent. Parent capacity comes from the allocating destination on INIT, the
Local ParentRef on Local continuation, or the exact open Shared generation on
Shared continuation. The modifier records controls and a wrapped offset.
Allocation, coverage checks and final publication occur during block completion.
