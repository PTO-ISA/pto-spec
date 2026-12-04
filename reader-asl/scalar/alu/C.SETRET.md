---
id: PTO-SCALAR-C-SETRET
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let halfwords = ZeroExtend{PTO_XLEN}(uimm5);
```

## Operation

```asl
let target : bits(PTO_XLEN) = TPC + LSL(halfwords, 1);

GPR[10] = target;
ReturnAddress = target;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/C.SETRET.asl) — fields, defaults, applicability and accepted contract.
- [Scalar form catalog](../../../spec/catalog/scalar-forms.json) — `c_setret_16_335651ef6c27`
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [Generated decode](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `ScalarOperationOfForm`, `DecodeScalarOperandRaw`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm`
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedWord`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `SetReturnAddress`

The unsigned displacement counts halfwords, and zero captures the pre-increment TPC. GPR10
(ra) and the return-address state receive the same target during the instruction. Later
writes to ra leave the captured value alone. The shared Scalar boundary covers decoding,
applicability, operand readiness and sequential retirement.
