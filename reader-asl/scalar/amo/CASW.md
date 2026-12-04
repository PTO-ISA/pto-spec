---
id: PTO-SCALAR-CASW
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
let order = MemOrder(aq == '1', rl == '1');
let replacement = UInt(SrcD);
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
let expected = Reg5[m];
let desired = Reg5[replacement];

let request = MemRequest(order, scope, AtomicRequest);
let (ok, access) = ProbeAtomic(address, 4, request);
if !ok then return; end;

let (txn, old) = BeginAtomic(access);
EndAtomic(txn, old[31:0] == expected[31:0], ZeroExtend{PTO_XLEN}(desired[31:0]));
Reg5[d] = SignExtend{PTO_XLEN}(old[31:0]);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/amo/CASW.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [amo.asl](../../../asl/scalar/model/dispatch/amo.asl) — `ExecuteDecodedAMOForm → ExecuteDecodedCompareAndSwap`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedAtomicAddress`, `ScalarDecodedMemoryOrder`
- [semantics.asl](../../../asl/scalar/model/amo/semantics.asl) — `CompareAndSwap` and `NormalizeAtomicReturn`
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction` and scoped envelope selection

The aligned four-byte RMW snapshots all scalar inputs and requires identical read/write translation. The low-word comparison controls the store; mismatch still records the atomic event and returns the old word. Old-value sign extension and Reg5 publication follow the successful atomic event. A discarded result leaves the access intact.

The selected scope participates in reservation compatibility and event ordering. The ordinary form retires by four bytes and the scoped form by eight bytes.
