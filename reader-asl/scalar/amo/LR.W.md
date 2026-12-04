---
id: PTO-SCALAR-LR-W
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
let order = MemOrder(aq == '1', rl == '1');
let far_hint = far == '1';
// SrcZero is ignored and does not select a source operand.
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

let request = MemRequest(order, scope, AtomicRequest);
let (ok, old) = Reserve(address, 4, request);
if !ok then return; end;

Reg5[d] = SignExtend{PTO_XLEN}(old[31:0]);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/amo/LR.W.asl) — operand roles, defaults, exceptions and the accepted 32-bit effect.
- [Scalar catalog](../../../spec/catalog/scalar-forms.json) and [decoder generator](../../../scripts/generate-asl-decoders) — base operand pieces, `DecodeScalarOperandRaw` and `DecodeScopedScalarForm`.
- [Architecture dispatch](../../../asl/arch/dispatch/top-level.asl) and [Scalar entry](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecutePTOInstruction`, `ExecuteScalarInstructionWithShareability` and `ExecuteScalarInstructionCore`.
- [AMO dispatch](../../../asl/scalar/model/dispatch/amo.asl) — `ExecuteDecodedAMOForm` then ExecuteDecodedLoadReserved.
- [Scalar Decode](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedAtomicAddress` and `ScalarDecodedMemoryOrder`.
- [AMO semantics](../../../asl/scalar/model/amo/semantics.asl) — LoadReserved and NormalizeAtomicReturn.
- [Memory and reservation model](../../../asl/scalar/model/agu/memory.asl) and [atomicity](../../../asl/arch/memory-model/atomicity.asl) — access checks, little-endian memory, reservation granules, and `RecordLoadEvent` and event provenance.
- [Scoped LR/SC fault AVS](../../../tests/asl/arch/dispatch/top-level/arch-fault-scoped-scalar-lrsc-001.asl) — existing evidence for scope mismatch, LR fault preservation and SC fault clearing.
- [Ordering rules](../../../asl/arch/memory-model/ordering.asl) — compatible domains and applicable ordering edges.

The aligned 4-byte little-endian load records an ordered load event before replacing the executing PE’s reservation with the original address, access width and effective scope. The reservation survives a fault. A discarded result still leaves the successful reservation in place. The ordinary encoding uses Private scope. Each successful attempt advances TPC by the outer encoding length under common retirement. Reg5 sources are read without consuming queue contents.
