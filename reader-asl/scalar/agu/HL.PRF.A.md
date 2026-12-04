---
id: PTO-SCALAR-HL-PRF-A
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

**Ordinary 48-bit form**

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
let modifier = SrcRType;
let shift = UInt(shamt);
// Shared Decode rejects modifier '11'.
let hint_level = UInt(model) + 1;
// Shared Decode admits model 0, 1 and 2 for L1, L2 and L3.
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

// A nonbinding 1-byte hint, with no architectural memory access.
- = (address, hint_level);
Reg5[d] = address;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/agu/HL.PRF.A.asl) — encoding, fields and accepted contract.
- [Scalar dispatch](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`, generated operand legality, request context and retirement.
- [AGU dispatch](../../../asl/scalar/model/dispatch/agu.asl) — `ExecuteDecodedAGUForm`, `ScalarDecodedAGUBase`, `ScalarDecodedAGUOffset`.
- [Decode helpers](../../../asl/scalar/model/dispatch/decode.asl) — `DecodeAddressModifier`.
- [Prefetch hint](../../../asl/scalar/model/agu/addressing.asl) — `ScalarPrefetch` and `ScalarPrefetchAddress`.
- [Body-entry AVS](../../../tests/asl/scalar/model/dispatch/top-level/scalar-fault-body-entry-decoded-001.asl) — a decoded scalar applicability rejection preserves the body-entry transition.

Generated base form 229 checked for mask/match, field pieces, width,
signedness, operand constraints and AGU properties.
The hint has no scoped encoding. Ordinary execution retires by 6 bytes.
Modify the register value before applying the encoded logical-left shift.
The shared dispatch retains the Prefetch request class and its kernel
obligation boundary. The hint itself performs no translation, transfer, event,
reservation update, ordering edge or guaranteed cache placement.
With model 3 and other operands zero, 0x00007009181e decodes as this base
form. Generated operand legality rejects reserved cache-model codes before
scalar source reads and prefetch-specific effects. The accepted PTO-REQ-
SCALAR-BODY-ENTRY-001 requires a successfully decoded Scalar form to enter the
inactive block body before operand legality, and preserves that transition if
legality fails.
