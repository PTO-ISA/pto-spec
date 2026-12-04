---
id: PTO-SCALAR-HL-SSRSET
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let address = SSR_ID;
let n = UInt(SrcL);
```

## Operation

```asl
if !SystemRegisterWritePermitted(address) then
    IllegalInstruction();
    return;
end;
if !MessageBufferWritePreflight(address) then
    return;
end;

let value = Reg5[n];
SystemRegister[address] = value;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/HL.SSRSET.asl) — accepted fields, placement, effects and catalog form `hl_ssrset_48_dd25753307c2`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedSystemRegisterAddress`.
- [system-registers.asl](../../../asl/arch/data-types/system-registers.asl) — register addresses and access classes projected into `SystemRegisterAccessOf`.
- [registers.asl](../../../asl/scalar/model/sys/registers.asl) — `SystemRegisterAccessPermitted`, the `Execute*SystemRegister*` bindings, and addressed reads/writes.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ReadSystemRegister`, `WriteSystemRegister` for base registers and CORE_STATE/ACR.
- [message-buffer.asl](../../../asl/arch/state/message-buffer.asl) — `PTO-ARCH-MSGB-SSR-001`, `MessageBufferWritePreflight`, and operational reads/writes.
- [scalar-decode-hl-ssrset-canonical-001](../../../tests/asl/scalar/sys/HL.SSRSET/scalar-decode-hl-ssrset-canonical-001.asl)
- [scalar-exec-hl-ssrset-direct-001](../../../tests/asl/scalar/sys/HL.SSRSET/scalar-exec-hl-ssrset-direct-001.asl)
- [arch-state-msgb-ssrset-config-blocked-001](../../../tests/asl/arch/state/message-buffer/arch-state-msgb-ssrset-config-blocked-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 6 bytes.

Check the addressed register privilege and write access class, then perform any MSGB effect preflight, before the explicit source read. On assigned addresses, low indices 0xf00 and above require ACR0, as do MSGB configuration addresses. Operational MSGB accesses use the executing Core, PE, thread, ACR and bound kernel invocation. MSGB configuration addresses require ACR0 and can select another bank within their defined scope. Operational writes act on the currently enabled bank and may stage words, manage receive state or report a command result. The addressed write also handles CORE_STATE/ACR and timer/interrupt effects according to the register selected. A preflight fault or block bypasses the read and addressed write.
