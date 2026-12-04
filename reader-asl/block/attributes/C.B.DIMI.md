---
id: PTO-BLOCK-C-B-DIMI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(LoopNest);
let immediate = imm8;
// Shared Decode rejects slot 3.
```

## Operation

```asl
let value : bits(PTO_XLEN) = ZeroExtend{PTO_XLEN}(immediate);
LB[d] = value;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/attributes/C.B.DIMI.asl) — accepted fields, encoding forms and contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction`.
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — `ExecuteCommandInstruction` and generated `CommandFormOperandsLegal`.
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — the immediate arm of `CommandHandler_SetBundleDimension`.
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — `CommandDecodedBundleDimension` and unsigned `CommandDecodedWord`.
- [dimensions.asl](../../../asl/block/model/schema/dimensions.asl) — `SetBundleDimension`.
- [block-bound-c-b-dimi-values-001.asl](../../../tests/asl/block/attributes/C.B.DIMI/block-bound-c-b-dimi-values-001.asl) — immediate values including 0 and 255.
- [block-fault-c-b-dimi-duplicate-001.asl](../../../tests/asl/block/attributes/C.B.DIMI/block-fault-c-b-dimi-duplicate-001.asl) — duplicate slot rejection.

The header placement check precedes the write. Each LB slot is write-once
across compressed and full forms. An explicit immediate of zero marks the
slot present. The selecting operation owns the slot's meaning. Successful
command dispatch advances TPC by two bytes.
