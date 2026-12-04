---
id: PTO-SCALAR-HL-LHU-PO
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

**Ordinary and 64-bit scoped forms**

The fields below come from the 48-bit base instruction. In the
scoped envelope they come from its inner instruction in bits 63:16.

```asl
let d = UInt(RegDst0);
let wb = UInt(RegDst1);
let n = UInt(SrcL);
let m = UInt(SrcR);
let modifier = SrcRType;
let shift = UInt(shamt);
// Shared Decode rejects modifier '11'.
```

**Ordinary scope**

```asl
let scope = Private;
```

**Scoped envelope**

```asl
// Shared carrier Decode validates InnerLength == '10'.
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
let updated = base + LSL(offset, shift);
let request = MemRequest(Relaxed, scope, ScalarRequest);

let (ok, access) = ProbeMem(base, 2, 2, FALSE, request);
if !ok then return; end;

let value = MemRead(access);
Reg5[d] = ZeroExtend{PTO_XLEN}(value[15:0]);
Reg5[wb] = updated;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/agu/HL.LHU.PO.asl) — encoding, fields and accepted contract.
- [Scalar dispatch](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`, generated operand legality, request context and retirement.
- [AGU dispatch](../../../asl/scalar/model/dispatch/agu.asl) — `ExecuteDecodedAGUForm`, `ScalarDecodedAGUBase`, `ScalarDecodedAGUOffset`, `ExecuteDecodedAGULoad`, `NormalizeScalarLoadResult`.
- [Decode helpers](../../../asl/scalar/model/dispatch/decode.asl) — `DecodeAddressModifier`.
- [Memory](../../../asl/scalar/model/agu/memory.asl) — `ProbeDataAccess`, little-endian transfers and relaxed events.
- [Scoped dispatch](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction` extracts the inner encoding and supplies its scope.

Generated base form 182 checked for mask/match, field pieces, width,
signedness, operand constraints and AGU properties.
The three generated envelope forms retain the 48-bit inner encoding. The
ordinary form uses Private scope and retires by 6 bytes. Every envelope
retires by eight bytes.
Modify the register value before applying the encoded logical-left shift.
Data preflight checks alignment before translation and permission. Failure
prevents all transfer, destination and sequential retirement effects. A retry
recomputes the entire attempt.
The relaxed little-endian read precedes publication of its zero-extended
16-bit value.
The unmodified base addresses memory. Writeback is a separate Reg5 destination
published after the successful data result.
