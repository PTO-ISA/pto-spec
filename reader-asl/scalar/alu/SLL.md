---
id: PTO-SCALAR-SLL
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
```

## Operation

```asl
let left = Reg5[n];
let right = Reg5[m];
Reg5[d] = LSL(left, UInt(right[5:0]));
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/alu/SLL.asl) — canonical fields, applicable forms and accepted contract.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [alu.asl](../../../asl/scalar/model/dispatch/alu.asl) — `ExecuteDecodedALUForm → ExecuteDecodedSimpleBinary`
- [semantics.asl](../../../asl/scalar/model/alu/semantics.asl) — `ScalarBinary`, SLL case

The amount ranges from 0 to 63, with all upper SrcR bits ignored. Both sources precede the write. The XLEN shift drops bits that leave the carrier and produces no flags.
