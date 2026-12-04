---
id: PTO-SCALAR-HL-LDI-PO
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

**Ordinary and 64-bit scoped forms**

The following fields come from the 48-bit base form. For the scoped
form they come from the validated inner instruction in bits 63:16.

```asl
let d = UInt(RegDst0);
let wb = UInt(RegDst1);
let n = UInt(SrcL);
let offset = LSL(SignExtend{PTO_XLEN}(simm17), 3);
```

**Ordinary scope**

```asl
let scope = Private;
```

**Scoped envelope**

```asl
// Shared carrier Decode requires InnerLength == '10' and zero padding.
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
let updated = base + offset;
let request = MemRequest(Relaxed, scope, ScalarRequest);
let (ok, access) = ProbeMem(base, 8, 8, FALSE, request);
if !ok then return; end;

let value = MemRead(access);
Reg5[d] = value;
Reg5[wb] = updated;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/agu/HL.LDI.PO.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [agu.asl](../../../asl/scalar/model/dispatch/agu.asl) — `ExecuteDecodedAGUForm → ExecuteDecodedAGULoad`, post-index mode
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `DecodeAddressModifier` and signed field extraction
- [memory.asl](../../../asl/scalar/model/agu/memory.asl) — `ProbeDataAccess`, little-endian access and memory-event publication
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — `ExecutePTOInstruction` and scoped envelope selection

The signed 17-bit offset is scaled by eight. The unmodified base addresses the read and the separately selected Reg5 destination receives the updated base after the data result. Fault prevents both writes. Base and destinations may alias.
