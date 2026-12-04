---
id: PTO-SCALAR-C-LWI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

**Ordinary and 64-bit scoped forms**

The fields below come from the 16-bit base instruction. In the
scoped envelope they come from its inner instruction in bits 31:16.

```asl
let d = 31; // Implicit T queue push.
let n = UInt(SrcL);
let offset = LSL(SignExtend{PTO_XLEN}(simm5), 2);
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
let request = MemRequest(Relaxed, scope, ScalarRequest);

let (ok, access) = ProbeMem(address, 4, 4, FALSE, request);
if !ok then return; end;

let value = MemRead(access);
Reg5[d] = SignExtend{PTO_XLEN}(value[31:0]);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/agu/C.LWI.asl) — encoding, fields and accepted contract.
- [Scalar dispatch](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`, generated operand legality, request context and retirement.
- [AGU dispatch](../../../asl/scalar/model/dispatch/agu.asl) — `ExecuteDecodedAGUForm`, `ScalarDecodedAGUBase`, `ScalarDecodedAGUOffset`, `ExecuteDecodedAGULoad`, `NormalizeScalarLoadResult`.
- [Decode helpers](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedWord`.
- [Memory](../../../asl/scalar/model/agu/memory.asl) — `ProbeDataAccess`, little-endian transfers and relaxed events.
- [Scoped dispatch](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction` extracts the inner encoding and supplies its scope.
- [Implicit T operand](../../../asl/scalar/model/types/operands.asl) — `WriteCompressedTResult`.

Generated base form 30 checked for mask/match, field pieces, width,
signedness, operand constraints and AGU properties.
The three generated envelope forms retain the 16-bit inner encoding. The
ordinary form uses Private scope and retires by 2 bytes. Every envelope
retires by eight bytes.
The signed 5-bit displacement uses a multiplier of 4.
Data preflight checks alignment before translation and permission. Failure
prevents all transfer, destination and sequential retirement effects. A retry
recomputes the entire attempt.
The relaxed little-endian read precedes publication of its sign-extended
32-bit value.
The compressed form pushes the result into T.
