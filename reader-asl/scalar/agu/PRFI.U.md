---
id: PTO-SCALAR-PRFI-U
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

**Ordinary 32-bit form**

```asl
let n = UInt(SrcL);
let offset = SignExtend{PTO_XLEN}(simm12);
let hint_level = 1; // Implicit L1 hint.
// RegDst is ignored for every encoding.
```

## Operation

```asl
let base = Reg5[n];
let address = base + offset;

// A nonbinding 1-byte hint, with no architectural memory access.
- = (address, hint_level);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/agu/PRFI.U.asl) — encoding, fields and accepted contract.
- [Scalar dispatch](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`, generated operand legality, request context and retirement.
- [AGU dispatch](../../../asl/scalar/model/dispatch/agu.asl) — `ExecuteDecodedAGUForm`, `ScalarDecodedAGUBase`, `ScalarDecodedAGUOffset`.
- [Decode helpers](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedWord`.
- [Prefetch hint](../../../asl/scalar/model/agu/addressing.asl) — `ScalarPrefetch` and `ScalarPrefetchAddress`.

Generated base form 371 checked for mask/match, field pieces, width,
signedness, operand constraints and AGU properties.
The hint has no scoped encoding. Ordinary execution retires by 4 bytes.
The signed 12-bit displacement uses a multiplier of 1.
The shared dispatch retains the Prefetch request class and its kernel
obligation boundary. The hint itself performs no translation, transfer, event,
reservation update, ordering edge or guaranteed cache placement.
The absent model field extracts zero, corresponding to L1. Every encoded
destination alias is ignored.
