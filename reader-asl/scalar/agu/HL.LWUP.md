---
id: PTO-SCALAR-HL-LWUP
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

**Ordinary and 64-bit scoped forms**

The fields below come from the 48-bit base instruction. In the
scoped envelope they come from its inner instruction in bits 63:16.

```asl
let d0 = UInt(RegDst0);
let d1 = UInt(RegDst1);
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
let address = base + LSL(offset, shift);
let second_address = address + 4;
let request = MemRequest(Relaxed, scope, ScalarRequest);

let (ok0, access0) = ProbeMem(address, 4, 4, FALSE, request);
if !ok0 then return; end;
let (ok1, access1) = ProbeMem(second_address, 4, 4, FALSE, request);
if !ok1 then return; end;

let first = ReadMemValue(access0);
let second = ReadMemValue(access1);
RecordMemRead(access0, first);
RecordMemRead(access1, second);
Reg5[d0] = ZeroExtend{PTO_XLEN}(first[31:0]);
Reg5[d1] = ZeroExtend{PTO_XLEN}(second[31:0]);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/agu/HL.LWUP.asl) — encoding, fields and accepted contract.
- [Scalar dispatch](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`, generated operand legality, request context and retirement.
- [AGU dispatch](../../../asl/scalar/model/dispatch/agu.asl) — `ExecuteDecodedAGUForm`, `ScalarDecodedAGUBase`, `ScalarDecodedAGUOffset`, `ExecuteDecodedAGULoadPair`, `NormalizeScalarLoadResult`.
- [Decode helpers](../../../asl/scalar/model/dispatch/decode.asl) — `DecodeAddressModifier`.
- [Memory](../../../asl/scalar/model/agu/memory.asl) — `ProbeDataAccess`, little-endian transfers and relaxed events.
- [Scoped dispatch](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction` extracts the inner encoding and supplies its scope.

Generated base form 219 checked for mask/match, field pieces, width,
signedness, operand constraints and AGU properties.
The three generated envelope forms retain the 48-bit inner encoding. The
ordinary form uses Private scope and retires by 6 bytes. Every envelope
retires by eight bytes.
Modify the register value before applying the encoded logical-left shift.
Data preflight checks alignment before translation and permission. Failure
prevents all transfer, destination and sequential retirement effects. A retry
recomputes the entire attempt.
Probe the first address, then the adjacent address. Neither access commits
unless both probes succeed.
The two payload samples precede both ordered read events. The two
Reg5 results follow the events in destination order.
