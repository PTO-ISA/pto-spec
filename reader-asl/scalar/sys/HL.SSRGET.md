---
id: PTO-SCALAR-HL-SSRGET
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let address = SSR_ID;
let d = UInt(RegDst);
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
- [Mnemonic owner](../../../asl/scalar/sys/HL.SSRGET.asl) — accepted fields, placement, effects and catalog form `hl_ssrget_48_fde37e58a3c4`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedSystemRegisterAddress`.
- [system-registers.asl](../../../asl/arch/data-types/system-registers.asl) — register addresses and access classes projected into `SystemRegisterAccessOf`.
- [registers.asl](../../../asl/scalar/model/sys/registers.asl) — `SystemRegisterAccessPermitted`, the `Execute*SystemRegister*` bindings, and addressed reads/writes.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ReadSystemRegister`, `WriteSystemRegister` for base registers and CORE_STATE/ACR.
- [message-buffer.asl](../../../asl/arch/state/message-buffer.asl) — `PTO-ARCH-MSGB-SSR-001`, `MessageBufferWritePreflight`, and operational reads/writes.
- [scalar-decode-hl-ssrget-canonical-001](../../../tests/asl/scalar/sys/HL.SSRGET/scalar-decode-hl-ssrget-canonical-001.asl)
- [scalar-exec-hl-ssrget-direct-001](../../../tests/asl/scalar/sys/HL.SSRGET/scalar-exec-hl-ssrget-direct-001.asl)
- [arch-state-msgb-ssrget-blocked-001](../../../tests/asl/arch/state/message-buffer/arch-state-msgb-ssrget-blocked-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 6 bytes.

The complete normalized address selects privilege, access class and register-specific behavior. Unknown or write-only addresses trap. On assigned addresses, low indices 0xf00 and above require ACR0, as do MSGB configuration addresses. Operational MSGB accesses use the executing Core, PE, thread, ACR and bound kernel invocation. A base read can return the executing PE identity at THREAD_ID or an HSCB dispatch-scoped BLOCKNUM/BLOCKID; timer-pending reads can refresh state. MSGB operational reads use the current enabled bank and, for payload data, the current stable receive claim. A fault or blocked read produces no destination or queue publication and no normal TPC advance.
