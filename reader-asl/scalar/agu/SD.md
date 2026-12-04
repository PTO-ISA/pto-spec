---
id: PTO-SCALAR-SD
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

**Ordinary and 64-bit scoped forms**

The following fields come from the 32-bit base form. For the scoped
form they come from the validated inner instruction in bits 63:16.

```asl
let s = UInt(SrcD);
let n = UInt(SrcL);
let m = UInt(SrcR);
let modifier = SrcRType;
let shift = 3;
// Shared Decode rejects modifier '11'.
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
let base = Reg5[n];
let right = Reg5[m];
var offset = right;
case modifier of
    when '00' => offset = right;
    when '01' => offset = SignExtend{PTO_XLEN}(right[31:0]);
    when '10' => offset = ZeroExtend{PTO_XLEN}(right[31:0]);
end;
let address = base + LSL(offset, shift);
let request = MemRequest(Relaxed, scope, ScalarRequest);

let value = Reg5[s];
let (ok, access) = ProbeMem(address, 8, 8, TRUE, request);
if !ok then return; end;
MemWrite(access, value);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/agu/SD.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [agu.asl](../../../asl/scalar/model/dispatch/agu.asl) — `ExecuteDecodedAGUForm → ExecuteDecodedAGUStore`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `DecodeAddressModifier` and signed field extraction
- [memory.asl](../../../asl/scalar/model/agu/memory.asl) — `ProbeDataAccess`, little-endian access and memory-event publication
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction` and scoped envelope selection

The scale is the fixed shift by three. The complete 64-bit source is read before the single store. The address modifier precedes the shift. The default scope is Private, and the scoped encoding retires by eight bytes. A failed access prevents destination effects and sequential retirement.

The owner’s generic default and legality text describe encoded shamt. The
encoding and generated decoder contain no such field and the executable
offset uses the fixed form scale.
