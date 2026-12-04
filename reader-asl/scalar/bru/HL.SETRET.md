---
id: PTO-SCALAR-HL-SETRET
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let offset = ZeroExtend{PTO_XLEN}(imm32);
```

## Operation

```asl
let address = TPC + LSL(offset, 1);

GPR[10] = address;
ReturnAddress = address;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/HL.SETRET.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `SetReturnAddress`
- [Canonical AVS witness](../../../tests/asl/scalar/bru/HL.SETRET/scalar-decode-hl-setret-canonical-001.asl) and [execution AVS](../../../tests/asl/scalar/bru/HL.SETRET/scalar-exec-hl-setret-direct-001.asl)

The unsigned halfword offset is relative to current TPC. The same XLEN address is written to Ra and the bundle return address. Ordinary retirement adds 6 bytes.
