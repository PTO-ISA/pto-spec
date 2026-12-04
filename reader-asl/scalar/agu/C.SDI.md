---
id: PTO-SCALAR-C-SDI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

**Ordinary and 64-bit scoped forms**

The fields below come from the 16-bit base instruction. In the
scoped envelope they come from its inner instruction in bits 31:16.

```asl
let s = 24; // Implicit T#1 source.
let n = UInt(SrcL);
let offset = LSL(SignExtend{PTO_XLEN}(simm5), 3);
```

**Ordinary scope**

```asl
let scope = Private;
```

**Scoped envelope**

```asl
// Shared carrier Decode validates InnerLength == '00'. Bits 63:32 must be zero.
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
let address = base + offset;
let value = Reg5[s];
let request = MemRequest(Relaxed, scope, ScalarRequest);

let (ok, access) = ProbeMem(address, 8, 8, TRUE, request);
if !ok then return; end;

MemWrite(access, value);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/agu/C.SDI.asl) — encoding, fields and accepted contract.
- [Scalar dispatch](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`, generated operand legality, request context and retirement.
- [AGU dispatch](../../../asl/scalar/model/dispatch/agu.asl) — `ExecuteDecodedAGUForm`, `ScalarDecodedAGUBase`, `ScalarDecodedAGUOffset`, `ExecuteDecodedAGUStore`, `ReadDecodedAGUStoreSource`.
- [Decode helpers](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedWord`.
- [Memory](../../../asl/scalar/model/agu/memory.asl) — `ProbeDataAccess`, little-endian transfers and relaxed events.
- [Scoped dispatch](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction` extracts the inner encoding and supplies its scope.
- [Implicit T operand](../../../asl/scalar/model/types/operands.asl) — `ScalarImplicitSourceOperandsLegal` and `ReadReg5`.

Generated base form 34 checked for mask/match, field pieces, width,
signedness, operand constraints and AGU properties.
The three generated envelope forms retain the 16-bit inner encoding. The
ordinary form uses Private scope and retires by 2 bytes. Every envelope
retires by eight bytes.
The signed 5-bit displacement uses a multiplier of 8.
Data preflight checks alignment before translation and permission. Failure
prevents all transfer, destination and sequential retirement effects. A retry
recomputes the entire attempt.
The low accessed bytes are stored little-endian with matching reservation
invalidation and a relaxed store event.
The compressed form reads T#1 without consuming it.
