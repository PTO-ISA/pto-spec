---
id: PTO-SCALAR-SC-H
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

**Ordinary and 64-bit scoped forms**

The following fields come from the 32-bit base form. For the scoped
form they come from bits 47:16, with bits 63:48 reserved zero.

```asl
let d = UInt(RegDst);
let n = UInt(SrcR);
let m = UInt(SrcL);
let order = MemOrder(aq == '1', rl == '1');
let far_hint = far == '1';
```

**Ordinary scope**

```asl
let scope = Private;
```

**Scoped envelope**

```asl
// Shared carrier Decode requires InnerLength == '01' and zero padding.
var scope : ShareabilityDomain;
case Shareability of
    when '00' => scope = Private;
    when '01' => scope = IntraCore;
    when '10' => scope = InterCore;
end;
```

## Operation

```asl
let address = AtomicAddress(Reg5[n], far_hint);
let value = ZeroExtend{PTO_XLEN}(Reg5[m][15:0]);

let request = MemRequest(order, scope, AtomicRequest);
// Match the local reservation by scope and 64-byte line, then clear it.
let (ok, stored) = StoreIfReserved(address, 2, value, request);
if !ok then return; end;

let status = if stored then Zeros{PTO_XLEN} else Zeros{PTO_XLEN} + 1;
Reg5[d] = status;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/amo/SC.H.asl) — operand roles, defaults, exceptions and the accepted 16-bit effect.
- [Scalar catalog](../../../spec/catalog/scalar-forms.json) and [decoder generator](../../../scripts/generate-asl-decoders) — base operand pieces, `DecodeScalarOperandRaw` and `DecodeScopedScalarForm`.
- [Architecture dispatch](../../../asl/arch/dispatch/top-level.asl) and [Scalar entry](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecutePTOInstruction`, `ExecuteScalarInstructionWithShareability` and `ExecuteScalarInstructionCore`.
- [AMO dispatch](../../../asl/scalar/model/dispatch/amo.asl) — `ExecuteDecodedAMOForm` then ExecuteDecodedStoreConditional.
- [Scalar Decode](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedAtomicAddress` and `ScalarDecodedMemoryOrder`.
- [AMO semantics](../../../asl/scalar/model/amo/semantics.asl) — StoreConditional.
- [Memory and reservation model](../../../asl/scalar/model/agu/memory.asl) and [atomicity](../../../asl/arch/memory-model/atomicity.asl) — access checks, little-endian memory, reservation granules, and `RecordStoreEvent` and event provenance.
- [Scoped LR/SC fault AVS](../../../tests/asl/arch/dispatch/top-level/arch-fault-scoped-scalar-lrsc-001.asl) — existing evidence for scope mismatch, LR fault preservation and SC fault clearing.
- [Ordering rules](../../../asl/arch/memory-model/ordering.asl) — compatible domains and applicable ordering edges.

A miss completes without probing the address, even when it would fault. A match clears the reservation before the aligned 2-byte write probe. An access fault after a match leaves the reservation cleared and suppresses the store event and result. A successful write records one ordered store event after the little-endian store and invalidates overlapping compatible reservations. The comparison uses the containing line, independent of the original LR width or byte offset within that line.

The SC memory path uses SrcR as its address. The common GM obligation registration in the Scalar entry uses SrcL for its recorded base on all non-DMA AMOs, including SC. A kernel SC with SrcL=0x1122 and SrcR=0x100 following a reservation on the 0x100 line can store at 0x100 while its obligation's base field holds 0x1122. The Scalar path's obligation tracks completion and retry and does not execute a captured write from that field.

The ordinary encoding uses Private scope. Each successful attempt advances TPC by the outer encoding length under common retirement. Reg5 sources are read without consuming queue contents.
