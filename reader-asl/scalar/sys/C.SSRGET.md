---
id: PTO-SCALAR-C-SSRGET
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let address = ZeroExtend{24}(SSRID);
let d = 31;
// Shared decode accepts direct IDs 0 (THREAD_PTR), 1 (GLOBAL_PTR), and 16 (TIME).
```

## Operation

```asl
let value = SystemRegister[address];
if ScalarEffectSucceeded() then
    Reg5[d] = value;
end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/C.SSRGET.asl) — accepted fields, placement, effects and catalog form `c_ssrget_16_9d83a6f2749a`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedSystemRegisterAddress`.
- [system-registers.asl](../../../asl/arch/data-types/system-registers.asl) — register addresses and access classes projected into `SystemRegisterAccessOf`.
- [registers.asl](../../../asl/scalar/model/sys/registers.asl) — `SystemRegisterAccessPermitted`, the `Execute*SystemRegister*` bindings, and addressed reads/writes.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ReadSystemRegister`, `WriteSystemRegister` for base registers and CORE_STATE/ACR.
- [message-buffer.asl](../../../asl/arch/state/message-buffer.asl) — `PTO-ARCH-MSGB-SSR-001`, `MessageBufferWritePreflight`, and operational reads/writes.
- [scalar-decode-c-ssrget-canonical-001](../../../tests/asl/scalar/sys/C.SSRGET/scalar-decode-c-ssrget-canonical-001.asl)
- [scalar-exec-c-ssrget-direct-001](../../../tests/asl/scalar/sys/C.SSRGET/scalar-exec-c-ssrget-direct-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 2 bytes.

The compressed table admits only THREAD_PTR, GLOBAL_PTR and the current TIME carrier. On success the implicit destination pushes the full word to T.
