---
id: PTO-SCALAR-HL-ADDTPC
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// Shared decode selects HL.SETRET when RegDst equals 10.
let d = UInt(RegDst);
let offset = SignExtend{PTO_XLEN}(imm32);
```

## Operation

```asl
let address = TPC + LSL(offset, 12);

Reg5[d] = address;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/HL.ADDTPC.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `AddToPC`
- [Canonical AVS witness](../../../tests/asl/scalar/bru/HL.ADDTPC/scalar-decode-hl-addtpc-canonical-001.asl) and [execution AVS](../../../tests/asl/scalar/bru/HL.ADDTPC/scalar-exec-hl-addtpc-direct-001.asl)

The signed immediate scales in 4096-byte units and the XLEN result wraps. The broad ADDTPC form excludes RegDst 10 and the reviewed narrow form decodes that encoding as HL.SETRET. Ordinary retirement adds 6 bytes.
