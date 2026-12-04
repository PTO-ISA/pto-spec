---
id: PTO-SCALAR-HL-SETC-ANDI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
// Shared preflight requires an active Conditional body with its condition unset.
let n = UInt(SrcL);
let immediate = SignExtend{PTO_XLEN}(simm24);
let shift = UInt(shamt);
```

## Operation

```asl
let operand = LSL(immediate, shift);
let left = Reg5[n];
let combined = left AND operand;
let condition = combined != Zeros{PTO_XLEN};

SetCommitCondition(condition);
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/bru/HL.SETC.ANDI.asl) — encoding fields and accepted contract.
- [Decoder generator](../../../scripts/generate-asl-decoders) — `DecodeScalarForm`, `DecodeScalarOperandRaw`, `ScalarFormOperandsLegal`, and `ScalarRegisterOperandsLegal`.
- [top-level.asl](../../../asl/scalar/model/dispatch/top-level.asl) — `ExecuteScalarInstructionCore`
- [bru.asl](../../../asl/scalar/model/dispatch/bru.asl) — `ExecuteDecodedBRUForm`
- [semantics.asl](../../../asl/scalar/model/bru/semantics.asl) — `ExecuteSetCommitLogical`
- [SYS semantics](../../../asl/scalar/model/sys/semantics.asl) — `ScalarOperationApplicable`
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — `ScalarSourceSelectorLegal`, `ScalarImplicitSourceOperandsLegal`, `ReadReg5`, `WriteReg5`
- [Canonical AVS witness](../../../tests/asl/scalar/bru/HL.SETC.ANDI/scalar-decode-hl-setc-andi-canonical-001.asl) and [execution AVS](../../../tests/asl/scalar/bru/HL.SETC.ANDI/scalar-exec-hl-setc-andi-direct-001.asl)

simm24 is sign-extended to XLEN. The full XLEN immediate is shifted by the encoded 0–31 count before comparison. Test the full bitwise combination for nonzero after reading the sources. Pending body entry follows successful form decode. Applicability checks the active Conditional transfer and clear occurrence marker before explicit source readiness. The effect sets CommitArgument, BARG.TAKEN and the shared condition-present marker. An inapplicable or repeated setter raises Fault_BundleControl.
