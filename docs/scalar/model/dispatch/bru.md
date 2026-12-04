<!-- GENERATED FROM: asl/scalar/model/dispatch/bru.asl -->
# BRU

**Normative ASL source:** `asl/scalar/model/dispatch/bru.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-SCALAR-MODEL-DISPATCH-BRU}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: scalar-model-dispatch-bru-purpose role=purpose-scope -->
## Purpose and scope

This unit executes every decoded scalar branch-unit form: comparisons (`CMP.*`, `C.CMP.*`), commit-condition setters (`SETC.*`, `C.SETC.*`), jumps (`J`, `JR`), and PC-relative helpers (`ADDTPC`, `SETRET`, and their `HL` forms).

`ExecuteDecodedBRUForm` switches on the operation, picks the immediate field, and calls a helper from [BRU semantics](../bru/semantics.md). `ScalarConditionForOperation` maps each relational compare or setter mnemonic to one `ScalarCondition`: EQ, NE, LT, GE, LTU, or GEU.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-bru-concepts role=concepts-state -->
## Concepts and visible state

For comparison and setter forms, the immediate field follows the mnemonic:

| Forms | Field |
| --- | --- |
| signed 32-bit forms, such as `CMP.LTI`, `SETC.EQI`, `CMP.ANDI` | `simm12` |
| unsigned 32-bit forms, `CMP.LTUI`, `CMP.GEUI`, `SETC.LTUI`, `SETC.GEUI` | `uimm12` |
| signed 48-bit `HL` forms | `simm24` |
| unsigned 48-bit `HL` forms | `uimm24` |
| `C.CMP.EQI`, `C.CMP.NEI` | `simm5` |

Signed fields are sign-extended and unsigned fields are zero-extended to 64 bits.

The right operand of a register comparison may carry a `SrcRType` modifier. Relational comparisons and setters use `ApplyRestrictedCompareModifier`, so raw `11` means no change. The logical `CMP.AND`, `CMP.OR`, `SETC.AND`, and `SETC.OR` forms use the full modifier with `logical_family` TRUE, so raw `11` applies bitwise NOT.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-bru-rules role=rules-interactions -->
## Rules and interactions

Comparison forms write a 0 or 1 word through the Reg5 destination rules. Setter forms write `_CommitArgument` and, inside a bundle, `_BARG.taken`.

Immediate `SETC.*` forms shift the extended immediate left by the decoded `shamt` before comparing. Immediate `CMP.*` forms do not shift.

Design point: only the setters shift their immediate. The same 12-bit or 24-bit field therefore reaches a wider range of constants in a `SETC.*` form than in the matching `CMP.*` form. The shift is plain 64-bit arithmetic; bits shifted out are lost.

`C.CMP.EQI` and `C.CMP.NEI` read T#1 as the left operand and push the result to T (selector 31). The old T#1 becomes T#2.

`J` adds its halfword offset from `simm22` to TPC. `JR` reads `SrcL`, adds `simm12` shifted left by 1, and faults on an odd target.

`ADDTPC` and `HL.ADDTPC` sign-extend `imm20` or `imm32` and add it, shifted left by 12, to TPC. `SETRET` and `HL.SETRET` zero-extend `imm20` or `imm32` and write TPC plus the value shifted left by 1 to GPR 10 and to `_ReturnAddress`.

Design point: `SETRET` is written as a separate form with a fixed destination. The broader `ADDTPC` and `HL.ADDTPC` encodings exclude `RegDst == 10`, and two of the three reviewed overlaps listed by top-level dispatch give that slot to `SETRET` and `HL.SETRET`; the third gives the `C.MOVI` slot to `C.SETRET`, which ALU dispatch executes.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-bru-boundaries role=boundaries -->
## Architectural boundaries

Whether a setter is allowed in the current bundle is checked earlier, by `ScalarOperationApplicable` in top-level dispatch. It requires an active conditional bundle body whose condition is not yet set; otherwise the instruction raises `Fault_BundleControl` before the setter runs; only the body-entry transition made by top-level dispatch remains.

Only `J` and `JR` install TPC here; top-level dispatch advances TPC for every other BRU form after success.

`ScalarImplicitSourceOperandsLegal` checks T#1 availability for `C.SDI`, `C.SLLI`, `C.SRLI`, and `C.SWI`. It does not list `C.CMP.EQI` or `C.CMP.NEI`.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-bru-example role=example-usage -->
## Non-normative reading example

Take the 32-bit word 0xFFF1C275. It matches `SETC.LTI` (mask 0x707F, match 0x4075).

| Field | Bits | Raw | Value |
| --- | --- | --- | --- |
| `shamt` | 11:7 | 4 | shift by 4 |
| `SrcL` | 19:15 | 3 | GPR 3 |
| `simm12` | 31:20 | 0xFFF | -1 |

The right operand is -1 shifted left by 4, which is -16. If GPR 3 holds -20, the signed test `-20 < -16` is true. `_CommitArgument` becomes 1, `_BARG.taken` becomes TRUE, and `_BundleConditionSet` becomes TRUE.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-bru-related role=related-owners-navigation -->
## Related owners

- [BRU semantics](../bru/semantics.md) owns conditions, setters, jumps, and PC-relative helpers.
- [Scalar decode helpers](decode.md) own the comparison modifier table.
- [SYS semantics](../sys/semantics.md) owns `ScalarOperationApplicable`.
- [Scalar top-level dispatch](top-level.md) owns TPC advance and the reviewed encoding overlaps.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/scalar/model/dispatch/bru.asl -->
```asl
// PTO-UNIT: {"id":"PTO-SCALAR-MODEL-DISPATCH-BRU","surface":"scalar","classification":["model","dispatch","bru"],"depends_on":["PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-BRU-SEMANTICS","PTO-SCALAR-ADDTPC","PTO-SCALAR-C-CMP-EQI","PTO-SCALAR-C-CMP-NEI","PTO-SCALAR-C-SETC-EQ","PTO-SCALAR-C-SETC-NE","PTO-SCALAR-CMP-AND","PTO-SCALAR-CMP-ANDI","PTO-SCALAR-CMP-EQ","PTO-SCALAR-CMP-EQI","PTO-SCALAR-CMP-GE","PTO-SCALAR-CMP-GEI","PTO-SCALAR-CMP-GEU","PTO-SCALAR-CMP-GEUI","PTO-SCALAR-CMP-LT","PTO-SCALAR-CMP-LTI","PTO-SCALAR-CMP-LTU","PTO-SCALAR-CMP-LTUI","PTO-SCALAR-CMP-NE","PTO-SCALAR-CMP-NEI","PTO-SCALAR-CMP-OR","PTO-SCALAR-CMP-ORI","PTO-SCALAR-HL-ADDTPC","PTO-SCALAR-HL-CMP-ANDI","PTO-SCALAR-HL-CMP-EQI","PTO-SCALAR-HL-CMP-GEI","PTO-SCALAR-HL-CMP-GEUI","PTO-SCALAR-HL-CMP-LTI","PTO-SCALAR-HL-CMP-LTUI","PTO-SCALAR-HL-CMP-NEI","PTO-SCALAR-HL-CMP-ORI","PTO-SCALAR-HL-SETC-ANDI","PTO-SCALAR-HL-SETC-EQI","PTO-SCALAR-HL-SETC-GEI","PTO-SCALAR-HL-SETC-GEUI","PTO-SCALAR-HL-SETC-LTI","PTO-SCALAR-HL-SETC-LTUI","PTO-SCALAR-HL-SETC-NEI","PTO-SCALAR-HL-SETC-ORI","PTO-SCALAR-HL-SETRET","PTO-SCALAR-J","PTO-SCALAR-JR","PTO-SCALAR-SETC-AND","PTO-SCALAR-SETC-ANDI","PTO-SCALAR-SETC-EQ","PTO-SCALAR-SETC-EQI","PTO-SCALAR-SETC-GE","PTO-SCALAR-SETC-GEI","PTO-SCALAR-SETC-GEU","PTO-SCALAR-SETC-GEUI","PTO-SCALAR-SETC-LT","PTO-SCALAR-SETC-LTI","PTO-SCALAR-SETC-LTU","PTO-SCALAR-SETC-LTUI","PTO-SCALAR-SETC-NE","PTO-SCALAR-SETC-NEI","PTO-SCALAR-SETC-OR","PTO-SCALAR-SETC-ORI","PTO-SCALAR-SETRET"]}

func ExecuteDecodedBRUForm(instruction: bits(48),
                           form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let operation = ScalarOperationOfForm(form);
    case operation of
        when ScalarOperation_CMP_EQ =>
            ExecuteCMPEQ(instruction, form);
        when ScalarOperation_CMP_NE =>
            ExecuteCMPNE(instruction, form);
        when ScalarOperation_CMP_LT =>
            ExecuteCMPLT(instruction, form);
        when ScalarOperation_CMP_GE =>
            ExecuteCMPGE(instruction, form);
        when ScalarOperation_CMP_LTU =>
            ExecuteCMPLTU(instruction, form);
        when ScalarOperation_CMP_GEU =>
            ExecuteCMPGEU(instruction, form);
        when ScalarOperation_CMP_EQI =>
            ExecuteCMPEQI(instruction, form);
        when ScalarOperation_CMP_NEI =>
            ExecuteCMPNEI(instruction, form);
        when ScalarOperation_CMP_LTI =>
            ExecuteCMPLTI(instruction, form);
        when ScalarOperation_CMP_GEI =>
            ExecuteCMPGEI(instruction, form);
        when ScalarOperation_CMP_LTUI =>
            ExecuteCMPLTUI(instruction, form);
        when ScalarOperation_CMP_GEUI =>
            ExecuteCMPGEUI(instruction, form);
        when ScalarOperation_HL_CMP_EQI =>
            ExecuteHLCMPEQI(instruction, form);
        when ScalarOperation_HL_CMP_NEI =>
            ExecuteHLCMPNEI(instruction, form);
        when ScalarOperation_HL_CMP_LTI =>
            ExecuteHLCMPLTI(instruction, form);
        when ScalarOperation_HL_CMP_GEI =>
            ExecuteHLCMPGEI(instruction, form);
        when ScalarOperation_HL_CMP_LTUI =>
            ExecuteHLCMPLTUI(instruction, form);
        when ScalarOperation_HL_CMP_GEUI =>
            ExecuteHLCMPGEUI(instruction, form);
        when ScalarOperation_CMP_AND =>
            ExecuteCMPAND(instruction, form);
        when ScalarOperation_CMP_OR =>
            ExecuteCMPOR(instruction, form);
        when ScalarOperation_CMP_ANDI =>
            ExecuteCMPANDI(instruction, form);
        when ScalarOperation_CMP_ORI =>
            ExecuteCMPORI(instruction, form);
        when ScalarOperation_HL_CMP_ANDI =>
            ExecuteHLCMPANDI(instruction, form);
        when ScalarOperation_HL_CMP_ORI =>
            ExecuteHLCMPORI(instruction, form);
        when ScalarOperation_C_CMP_EQI =>
            ExecuteCCMPEQI(instruction, form);
        when ScalarOperation_C_CMP_NEI =>
            ExecuteCCMPNEI(instruction, form);
        when ScalarOperation_SETC_EQ =>
            ExecuteSETCEQ(instruction, form);
        when ScalarOperation_SETC_NE =>
            ExecuteSETCNE(instruction, form);
        when ScalarOperation_SETC_LT =>
            ExecuteSETCLT(instruction, form);
        when ScalarOperation_SETC_GE =>
            ExecuteSETCGE(instruction, form);
        when ScalarOperation_SETC_LTU =>
            ExecuteSETCLTU(instruction, form);
        when ScalarOperation_SETC_GEU =>
            ExecuteSETCGEU(instruction, form);
        when ScalarOperation_SETC_EQI =>
            ExecuteSETCEQI(instruction, form);
        when ScalarOperation_SETC_NEI =>
            ExecuteSETCNEI(instruction, form);
        when ScalarOperation_SETC_LTI =>
            ExecuteSETCLTI(instruction, form);
        when ScalarOperation_SETC_GEI =>
            ExecuteSETCGEI(instruction, form);
        when ScalarOperation_SETC_LTUI =>
            ExecuteSETCLTUI(instruction, form);
        when ScalarOperation_SETC_GEUI =>
            ExecuteSETCGEUI(instruction, form);
        when ScalarOperation_HL_SETC_EQI =>
            ExecuteHLSETCEQI(instruction, form);
        when ScalarOperation_HL_SETC_NEI =>
            ExecuteHLSETCNEI(instruction, form);
        when ScalarOperation_HL_SETC_LTI =>
            ExecuteHLSETCLTI(instruction, form);
        when ScalarOperation_HL_SETC_GEI =>
            ExecuteHLSETCGEI(instruction, form);
        when ScalarOperation_HL_SETC_LTUI =>
            ExecuteHLSETCLTUI(instruction, form);
        when ScalarOperation_HL_SETC_GEUI =>
            ExecuteHLSETCGEUI(instruction, form);
        when ScalarOperation_SETC_AND =>
            ExecuteSETCAND(instruction, form);
        when ScalarOperation_SETC_OR =>
            ExecuteSETCOR(instruction, form);
        when ScalarOperation_SETC_ANDI =>
            ExecuteSETCANDI(instruction, form);
        when ScalarOperation_SETC_ORI =>
            ExecuteSETCORI(instruction, form);
        when ScalarOperation_HL_SETC_ANDI =>
            ExecuteHLSETCANDI(instruction, form);
        when ScalarOperation_HL_SETC_ORI =>
            ExecuteHLSETCORI(instruction, form);
        when ScalarOperation_C_SETC_EQ =>
            ExecuteCSETCEQ(instruction, form);
        when ScalarOperation_C_SETC_NE =>
            ExecuteCSETCNE(instruction, form);
        when ScalarOperation_J =>
            ExecuteJ(instruction, form);
        when ScalarOperation_JR =>
            ExecuteJR(instruction, form);
        when ScalarOperation_ADDTPC =>
            ExecuteADDTPC(instruction, form);
        when ScalarOperation_HL_ADDTPC =>
            ExecuteHLADDTPC(instruction, form);
        when ScalarOperation_SETRET =>
            ExecuteSETRET(instruction, form);
        when ScalarOperation_HL_SETRET =>
            ExecuteHLSETRET(instruction, form);
        otherwise => unreachable;
    end;
end;
```
<!-- GENERATED-ASL-END: unit -->
