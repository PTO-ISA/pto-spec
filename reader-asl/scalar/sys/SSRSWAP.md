---
id: PTO-SCALAR-SSRSWAP
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let address = ZeroExtend{24}(SSR_ID);
let n = UInt(SrcL);
let d = UInt(RegDst);
```

## Operation

```asl
if !SystemRegisterSwapPermitted(address) then
    IllegalInstruction();
    return;
end;

let value = Reg5[n];
let old = SystemRegister[address];
if !ScalarEffectSucceeded() then
    return;
end;
SystemRegister[address] = value;
if ScalarEffectSucceeded() then
    Reg5[d] = old;
end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/sys/SSRSWAP.asl) — accepted fields, placement, effects and catalog form `ssrswap_32_a01c7e2c7c29`.
- [generate-asl-decoders](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`.
- [sys.asl](../../../asl/scalar/model/dispatch/sys.asl) — `ExecuteDecodedSYSForm`.
- [decode.asl](../../../asl/scalar/model/dispatch/decode.asl) — `ScalarDecodedSystemRegisterAddress`.
- [system-registers.asl](../../../asl/arch/data-types/system-registers.asl) — register addresses and access classes projected into `SystemRegisterAccessOf`.
- [registers.asl](../../../asl/scalar/model/sys/registers.asl) — `SystemRegisterAccessPermitted`, the `Execute*SystemRegister*` bindings, and addressed reads/writes.
- [semantics.asl](../../../asl/scalar/model/sys/semantics.asl) — `ReadSystemRegister`, `WriteSystemRegister` for base registers and CORE_STATE/ACR.
- [message-buffer.asl](../../../asl/arch/state/message-buffer.asl) — `PTO-ARCH-MSGB-SSR-001`, `MessageBufferWritePreflight`, and operational reads/writes.
- [scalar-decode-ssrswap-canonical-001](../../../tests/asl/scalar/sys/SSRSWAP/scalar-decode-ssrswap-canonical-001.asl)
- [scalar-exec-ssrswap-direct-001](../../../tests/asl/scalar/sys/SSRSWAP/scalar-exec-ssrswap-direct-001.asl)

Common scalar placement requires an active SYS body, entered after form decode. Placement and source readiness are checked before the shown effects. Success advances TPC by 4 bytes.

Combined read/write permission requires an RW register and rejects every MSGB address before reading SrcL or the old register. Low indices 0xf00 and above require ACR0 even when a writable register in another bank is addressed. The accepted exchange reads the snapshotted source and old value, writes the new value, then publishes the old value as one operation. The admitted swap excludes the MSGB blocking path, so the success guard and the model’s fault-only guard agree.
