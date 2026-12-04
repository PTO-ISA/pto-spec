---
id: PTO-SCALAR-CASH
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

**Ordinary and 64-bit scoped forms**

The following fields come from the 32-bit base form. For the scoped
form they come from bits 47:16, with bits 63:48 reserved zero.

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
let replacement = UInt(SrcD);
let order = MemOrder(aq == '1', rl == '1');
let far_hint = FALSE;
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
let expected = Reg5[m][15:0];
let desired = ZeroExtend{PTO_XLEN}(Reg5[replacement][15:0]);

let request = MemRequest(order, scope, AtomicRequest);
let (ok, access) = ProbeAtomic(address, 2, request);
if !ok then return; end;

let (txn, old) = BeginAtomic(access);
EndAtomic(txn, old[15:0] == expected, desired);
Reg5[d] = ZeroExtend{PTO_XLEN}(old[15:0]);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/amo/CASH.asl) — operand roles, defaults, exceptions and the accepted 16-bit effect.
- [Scalar catalog](../../../spec/catalog/scalar-forms.json) and [decoder generator](../../../scripts/generate-asl-decoders) — base operand pieces, `DecodeScalarOperandRaw` and `DecodeScopedScalarForm`.
- [Architecture dispatch](../../../asl/arch/dispatch/top-level.asl) and [Scalar entry](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecutePTOInstruction`, `ExecuteScalarInstructionWithShareability` and `ExecuteScalarInstructionCore`.
- [AMO dispatch](../../../asl/scalar/model/dispatch/amo.asl) — `ExecuteDecodedAMOForm` then ExecuteDecodedCompareAndSwap.
- [Scalar Decode](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedAtomicAddress` and `ScalarDecodedMemoryOrder`.
- [AMO semantics](../../../asl/scalar/model/amo/semantics.asl) — CompareAndSwap and NormalizeAtomicReturn.
- [Memory and reservation model](../../../asl/scalar/model/agu/memory.asl) and [atomicity](../../../asl/arch/memory-model/atomicity.asl) — access checks, little-endian memory, reservation granules, and `RecordAtomicEvent` and event provenance.
- [Ordering rules](../../../asl/arch/memory-model/ordering.asl) — compatible domains and applicable ordering edges.

The aligned 2-byte RMW snapshots its scalar operands before effects and preflights read and write access to the same translated location. Comparing the low operand bits controls the store. A mismatch leaves memory and reservations unchanged, records an ordered atomic event with the proposed replacement and write-performed clear, and still returns the prior value. The destination receives the prior value after the event. A write places the low bytes in little-endian order and invalidates overlapping reservations in compatible domains. The ordinary encoding uses Private scope. Each successful attempt advances TPC by the outer encoding length under common retirement. Reg5 sources are read without consuming queue contents.
