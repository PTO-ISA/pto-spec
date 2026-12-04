<!-- GENERATED FROM: asl/scalar/model/dispatch/alu.asl -->
# ALU

**Normative ASL source:** `asl/scalar/model/dispatch/alu.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-SCALAR-MODEL-DISPATCH-ALU}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-purpose role=purpose-scope -->
## Purpose and scope

This unit executes every decoded scalar ALU form. `ExecuteDecodedALUForm` switches on the operation. For most operations it reads the decoded operands and calls a value function from [ALU semantics](../alu/semantics.md).

Five shared helpers cover the common shapes:

- `ExecuteDecodedBinary` for register forms with `SrcRType` and `shamt`, such as `ADD` and `XORW`;
- `ExecuteDecodedImmediateBinary` for immediate forms, such as `ADDI` and `HL.ORI`;
- `ExecuteDecodedSimpleBinary` for register shifts and `MIN`/`MAX`;
- `ExecuteDecodedShiftImmediate` for immediate shifts;
- `ExecuteDecodedCompressedBinary` for 16-bit `C.ADD`, `C.SUB`, `C.AND`, and `C.OR`.

The remaining operations, including divide, multiply, bitfield, select, and immediate-materialization forms, are handled inline.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-concepts role=concepts-state -->
## Concepts and visible state

A Reg5 selector is a 5-bit register code. As a source, 0 through 23 name GPRs, 24 through 27 name T#1 through T#4, and 28 through 31 name U#1 through U#4. As a destination, 1 through 23 write GPRs, 30 pushes U, 31 pushes T, and the rest discard.

Most compressed ALU forms, such as `C.ADD`, `C.ADDI`, and `C.SEXT.B`, have no destination field; `WriteCompressedTResult` pushes their result to T. `C.MOVI` and `C.MOVR` have a `RegDst` field. `C.SLLI` and `C.SRLI` read T#1 as their left operand.

The immediate field depends on the operation. `ADDI`, `SUBI`, and their W and `HL` versions use unsigned immediates (`uimm12`, `uimm24`); `ANDI`, `ORI`, `XORI`, and their versions use signed ones (`simm12`, `simm24`).

<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-rules role=rules-interactions -->
## Rules and interactions

`ExecuteDecodedBinary` reads `SrcL` and `SrcR`, decodes the binary right modifier, applies it, shifts the result left by `shamt`, and then performs the 64-bit or word operation. AND, OR, and XOR pass `logical_family` TRUE, so modifier `.not` inverts the right operand; ADD and SUB use `.neg`.

Design point: each handler reads every source into a local value before it calls `WriteReg5`. A destination that is also a source, or a push to the queue that a source reads, cannot change the value used in the same instruction.

Pair forms write two destinations in a fixed order:

| Operation | First write | Second write |
| --- | --- | --- |
| `HL.MUL`, `HL.MULU`, `HL.MADD`, `HL.MADDW` | `RegDst0` low | `RegDst1` high |
| `HL.DIV`, `HL.DIVU`, and W forms | `RegDst0` quotient | `RegDst1` remainder |
| `HL.REM`, `HL.REMU`, and W forms | `RegDst0` remainder | `RegDst1` quotient |
| `HL.CCAT`, `HL.CCATW` | `RegDst0` low | `RegDst1` high |

Design point: a fixed write order makes aliased destinations deterministic. If both fields name the same GPR, the second write is the final value.

`CSEL` reads `SrcP`, `SrcL`, and `SrcR`. It returns `SrcL` if `SrcP` is nonzero, otherwise `SrcR`, negated when the raw `SrcRType` is `11`.

`C.SETC.TGT` and `C.SETRET` are ALU forms with control effects. They call `SetCompressedCommitTarget` and `SetReturnAddress`.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-boundaries role=boundaries -->
## Architectural boundaries

No ALU value operation faults. Division by zero returns defined values. Faults can still come from top-level legality, for example an unavailable T/U source, and from `C.SETC.TGT` when there is no active Standard or Floating bundle or the bundle's compressed commit target is already set.

This unit does not advance TPC; top-level dispatch does that after the handler returns.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-example role=example-usage -->
## Non-normative reading example

Take the 16-bit word 0xC0C8. Its low six bits are 0x08, the `C.ADD` match under mask 0x3F.

| Field | Bits | Raw | Meaning |
| --- | --- | --- | --- |
| `SrcL` | 10:6 | 3 | GPR 3 |
| `SrcR` | 15:11 | 24 | T#1 |

Suppose GPR 3 holds 10 and T#1 holds 5.

- Top-level dispatch confirms that T#1 is valid.
- The handler reads 10 and 5, adds them, and pushes 15 to T.
- The old T#1 becomes T#2, and the new T#1 is 15.
- TPC advances by 2.

<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-related role=related-owners-navigation -->
## Related owners

- [ALU semantics](../alu/semantics.md) owns every value rule used here.
- [Scalar decode helpers](decode.md) own field decoding and the `SrcRType` tables.
- [Scalar operands](../types/operands.md) owns Reg5 reads, pushes, and discards.
- [SYS semantics](../sys/semantics.md) owns `SetCompressedCommitTarget`.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/scalar/model/dispatch/alu.asl -->
```asl
// PTO-UNIT: {"id":"PTO-SCALAR-MODEL-DISPATCH-ALU","surface":"scalar","classification":["model","dispatch","alu"],"depends_on":["PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-ALU-SEMANTICS","PTO-SCALAR-ADD","PTO-SCALAR-ADDI","PTO-SCALAR-ADDIW","PTO-SCALAR-ADDW","PTO-SCALAR-AND","PTO-SCALAR-ANDI","PTO-SCALAR-ANDIW","PTO-SCALAR-ANDW","PTO-SCALAR-BCNT","PTO-SCALAR-BIC","PTO-SCALAR-BIS","PTO-SCALAR-BXS","PTO-SCALAR-BXU","PTO-SCALAR-C-ADD","PTO-SCALAR-C-ADDI","PTO-SCALAR-C-AND","PTO-SCALAR-C-MOVI","PTO-SCALAR-C-MOVR","PTO-SCALAR-C-OR","PTO-SCALAR-C-SETC-TGT","PTO-SCALAR-C-SETRET","PTO-SCALAR-C-SEXT-B","PTO-SCALAR-C-SEXT-H","PTO-SCALAR-C-SEXT-W","PTO-SCALAR-C-SLLI","PTO-SCALAR-C-SRLI","PTO-SCALAR-C-SUB","PTO-SCALAR-C-ZEXT-B","PTO-SCALAR-C-ZEXT-H","PTO-SCALAR-C-ZEXT-W","PTO-SCALAR-CLZ","PTO-SCALAR-CSEL","PTO-SCALAR-CTZ","PTO-SCALAR-DIV","PTO-SCALAR-DIVU","PTO-SCALAR-DIVUW","PTO-SCALAR-DIVW","PTO-SCALAR-HL-ADDI","PTO-SCALAR-HL-ADDIW","PTO-SCALAR-HL-ANDI","PTO-SCALAR-HL-ANDIW","PTO-SCALAR-HL-BFI","PTO-SCALAR-HL-CCAT","PTO-SCALAR-HL-CCATW","PTO-SCALAR-HL-DIV","PTO-SCALAR-HL-DIVU","PTO-SCALAR-HL-DIVUW","PTO-SCALAR-HL-DIVW","PTO-SCALAR-HL-LIS","PTO-SCALAR-HL-LIU","PTO-SCALAR-HL-LUI","PTO-SCALAR-HL-MADD","PTO-SCALAR-HL-MADDW","PTO-SCALAR-HL-MIADD","PTO-SCALAR-HL-MISUB","PTO-SCALAR-HL-MUL","PTO-SCALAR-HL-MULU","PTO-SCALAR-HL-ORI","PTO-SCALAR-HL-ORIW","PTO-SCALAR-HL-REM","PTO-SCALAR-HL-REMU","PTO-SCALAR-HL-REMUW","PTO-SCALAR-HL-REMW","PTO-SCALAR-HL-SUBI","PTO-SCALAR-HL-SUBIW","PTO-SCALAR-HL-XORI","PTO-SCALAR-HL-XORIW","PTO-SCALAR-LUI","PTO-SCALAR-MADD","PTO-SCALAR-MADDW","PTO-SCALAR-MAX","PTO-SCALAR-MAXU","PTO-SCALAR-MIN","PTO-SCALAR-MINU","PTO-SCALAR-MUL","PTO-SCALAR-MULU","PTO-SCALAR-MULUW","PTO-SCALAR-MULW","PTO-SCALAR-OR","PTO-SCALAR-ORI","PTO-SCALAR-ORIW","PTO-SCALAR-ORW","PTO-SCALAR-REM","PTO-SCALAR-REMU","PTO-SCALAR-REMUW","PTO-SCALAR-REMW","PTO-SCALAR-REV","PTO-SCALAR-SLL","PTO-SCALAR-SLLI","PTO-SCALAR-SLLIW","PTO-SCALAR-SLLW","PTO-SCALAR-SRA","PTO-SCALAR-SRAI","PTO-SCALAR-SRAIW","PTO-SCALAR-SRAW","PTO-SCALAR-SRL","PTO-SCALAR-SRLI","PTO-SCALAR-SRLIW","PTO-SCALAR-SRLW","PTO-SCALAR-SUB","PTO-SCALAR-SUBI","PTO-SCALAR-SUBIW","PTO-SCALAR-SUBW","PTO-SCALAR-XOR","PTO-SCALAR-XORI","PTO-SCALAR-XORIW","PTO-SCALAR-XORW"]}

func ExecuteDecodedALUForm(instruction: bits(48),
                           form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let operation = ScalarOperationOfForm(form);
    case operation of
        when ScalarOperation_ADD =>
            ExecuteADD(
                DecodeScalarOperandRaw(instruction, form, ScalarField_RegDst)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcL)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcR)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcRType)[1:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_shamt)[4:0]);
        when ScalarOperation_ADDW =>
            ExecuteADDW(
                DecodeScalarOperandRaw(instruction, form, ScalarField_RegDst)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcL)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcR)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcRType)[1:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_shamt)[4:0]);
        when ScalarOperation_AND =>
            ExecuteAND(
                DecodeScalarOperandRaw(instruction, form, ScalarField_RegDst)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcL)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcR)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcRType)[1:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_shamt)[4:0]);
        when ScalarOperation_ANDW =>
            ExecuteANDW(instruction, form);
        when ScalarOperation_OR =>
            ExecuteOR(instruction, form);
        when ScalarOperation_ORW =>
            ExecuteORW(instruction, form);
        when ScalarOperation_SUB =>
            ExecuteSUB(instruction, form);
        when ScalarOperation_SUBW =>
            ExecuteSUBW(instruction, form);
        when ScalarOperation_XOR =>
            ExecuteXOR(instruction, form);
        when ScalarOperation_XORW =>
            ExecuteXORW(instruction, form);

        when ScalarOperation_ADDI =>
            ExecuteADDI(
                DecodeScalarOperandRaw(instruction, form, ScalarField_RegDst)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcL)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_uimm12)[11:0]);
        when ScalarOperation_ADDIW =>
            ExecuteADDIW(instruction, form);
        when ScalarOperation_ANDI =>
            ExecuteANDI(instruction, form);
        when ScalarOperation_ANDIW =>
            ExecuteANDIW(instruction, form);
        when ScalarOperation_ORI =>
            ExecuteORI(instruction, form);
        when ScalarOperation_ORIW =>
            ExecuteORIW(instruction, form);
        when ScalarOperation_SUBI =>
            ExecuteSUBI(instruction, form);
        when ScalarOperation_SUBIW =>
            ExecuteSUBIW(instruction, form);
        when ScalarOperation_XORI =>
            ExecuteXORI(instruction, form);
        when ScalarOperation_XORIW =>
            ExecuteXORIW(instruction, form);

        when ScalarOperation_HL_ADDI =>
            ExecuteHLADDI(
                DecodeScalarOperandRaw(instruction, form, ScalarField_RegDst)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcL)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_uimm24)[23:0]);
        when ScalarOperation_HL_ADDIW =>
            ExecuteHLADDIW(instruction, form);
        when ScalarOperation_HL_ANDI =>
            ExecuteHLANDI(instruction, form);
        when ScalarOperation_HL_ANDIW =>
            ExecuteHLANDIW(instruction, form);
        when ScalarOperation_HL_ORI =>
            ExecuteHLORI(instruction, form);
        when ScalarOperation_HL_ORIW =>
            ExecuteHLORIW(instruction, form);
        when ScalarOperation_HL_SUBI =>
            ExecuteHLSUBI(instruction, form);
        when ScalarOperation_HL_SUBIW =>
            ExecuteHLSUBIW(instruction, form);
        when ScalarOperation_HL_XORI =>
            ExecuteHLXORI(instruction, form);
        when ScalarOperation_HL_XORIW =>
            ExecuteHLXORIW(instruction, form);

        when ScalarOperation_C_ADD =>
            ExecuteCADD(
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcL)[4:0],
                DecodeScalarOperandRaw(instruction, form, ScalarField_SrcR)[4:0]);
        when ScalarOperation_C_AND =>
            ExecuteCAND(instruction, form);
        when ScalarOperation_C_OR =>
            ExecuteCOR(instruction, form);
        when ScalarOperation_C_SUB =>
            ExecuteCSUB(instruction, form);
        when ScalarOperation_C_ADDI =>
            ExecuteCADDI(instruction, form);
        when ScalarOperation_C_SLLI =>
            ExecuteCSLLI(instruction, form);
        when ScalarOperation_C_SRLI =>
            ExecuteCSRLI(instruction, form);

        when ScalarOperation_SLL =>
            ExecuteSLL(instruction, form);
        when ScalarOperation_SLLW =>
            ExecuteSLLW(instruction, form);
        when ScalarOperation_SRL =>
            ExecuteSRL(instruction, form);
        when ScalarOperation_SRLW =>
            ExecuteSRLW(instruction, form);
        when ScalarOperation_SRA =>
            ExecuteSRA(instruction, form);
        when ScalarOperation_SRAW =>
            ExecuteSRAW(instruction, form);
        when ScalarOperation_SLLI =>
            ExecuteSLLI(instruction, form);
        when ScalarOperation_SLLIW =>
            ExecuteSLLIW(instruction, form);
        when ScalarOperation_SRLI =>
            ExecuteSRLI(instruction, form);
        when ScalarOperation_SRLIW =>
            ExecuteSRLIW(instruction, form);
        when ScalarOperation_SRAI =>
            ExecuteSRAI(instruction, form);
        when ScalarOperation_SRAIW =>
            ExecuteSRAIW(instruction, form);

        when ScalarOperation_MAX =>
            ExecuteMAX(instruction, form);
        when ScalarOperation_MAXU =>
            ExecuteMAXU(instruction, form);
        when ScalarOperation_MIN =>
            ExecuteMIN(instruction, form);
        when ScalarOperation_MINU =>
            ExecuteMINU(instruction, form);

        when ScalarOperation_DIV =>
            ExecuteDIV(instruction, form);
        when ScalarOperation_DIVU =>
            ExecuteDIVU(instruction, form);
        when ScalarOperation_DIVW =>
            ExecuteDIVW(instruction, form);
        when ScalarOperation_DIVUW =>
            ExecuteDIVUW(instruction, form);
        when ScalarOperation_REM =>
            ExecuteREM(instruction, form);
        when ScalarOperation_REMU =>
            ExecuteREMU(instruction, form);
        when ScalarOperation_REMW =>
            ExecuteREMW(instruction, form);
        when ScalarOperation_REMUW =>
            ExecuteREMUW(instruction, form);
        when ScalarOperation_MUL =>
            ExecuteMUL(instruction, form);
        when ScalarOperation_MULU =>
            ExecuteMULU(instruction, form);
        when ScalarOperation_MULW =>
            ExecuteMULW(instruction, form);
        when ScalarOperation_MULUW =>
            ExecuteMULUW(instruction, form);
        when ScalarOperation_MADD =>
            ExecuteMADD(instruction, form);
        when ScalarOperation_MADDW =>
            ExecuteMADDW(instruction, form);
        when ScalarOperation_HL_MUL =>
            ExecuteHLMUL(instruction, form);
        when ScalarOperation_HL_MULU =>
            ExecuteHLMULU(instruction, form);
        when ScalarOperation_HL_MADD =>
            ExecuteHLMADD(instruction, form);
        when ScalarOperation_HL_MADDW =>
            ExecuteHLMADDW(instruction, form);
        when ScalarOperation_HL_DIV =>
            ExecuteHLDIV(instruction, form);
        when ScalarOperation_HL_DIVU =>
            ExecuteHLDIVU(instruction, form);
        when ScalarOperation_HL_REM =>
            ExecuteHLREM(instruction, form);
        when ScalarOperation_HL_REMU =>
            ExecuteHLREMU(instruction, form);
        when ScalarOperation_HL_DIVW =>
            ExecuteHLDIVW(instruction, form);
        when ScalarOperation_HL_DIVUW =>
            ExecuteHLDIVUW(instruction, form);
        when ScalarOperation_HL_REMW =>
            ExecuteHLREMW(instruction, form);
        when ScalarOperation_HL_REMUW =>
            ExecuteHLREMUW(instruction, form);
        when ScalarOperation_HL_CCAT =>
            ExecuteHLCCAT(instruction, form);
        when ScalarOperation_HL_CCATW =>
            ExecuteHLCCATW(instruction, form);
        when ScalarOperation_HL_MIADD =>
            ExecuteHLMIADD(instruction, form);
        when ScalarOperation_HL_MISUB =>
            ExecuteHLMISUB(instruction, form);
        when ScalarOperation_BXS =>
            ExecuteBXS(instruction, form);
        when ScalarOperation_BXU =>
            ExecuteBXU(instruction, form);
        when ScalarOperation_CLZ =>
            ExecuteCLZ(instruction, form);
        when ScalarOperation_CTZ =>
            ExecuteCTZ(instruction, form);
        when ScalarOperation_BCNT =>
            ExecuteBCNT(instruction, form);
        when ScalarOperation_BIC =>
            ExecuteBIC(instruction, form);
        when ScalarOperation_BIS =>
            ExecuteBIS(instruction, form);
        when ScalarOperation_REV =>
            ExecuteREV(instruction, form);
        when ScalarOperation_HL_BFI =>
            ExecuteHLBFI(instruction, form);
        when ScalarOperation_CSEL =>
            ExecuteCSEL(instruction, form);
        when ScalarOperation_LUI =>
            ExecuteLUI(instruction, form);
        when ScalarOperation_HL_LUI =>
            ExecuteHLLUI(instruction, form);
        when ScalarOperation_HL_LIS =>
            ExecuteHLLIS(instruction, form);
        when ScalarOperation_HL_LIU =>
            ExecuteHLLIU(instruction, form);
        when ScalarOperation_C_MOVI =>
            ExecuteCMOVI(instruction, form);
        when ScalarOperation_C_MOVR =>
            ExecuteCMOVR(instruction, form);
        when ScalarOperation_C_SEXT_B =>
            ExecuteCSEXTB(instruction, form);
        when ScalarOperation_C_ZEXT_B =>
            ExecuteCZEXTB(instruction, form);
        when ScalarOperation_C_SEXT_H =>
            ExecuteCSEXTH(instruction, form);
        when ScalarOperation_C_ZEXT_H =>
            ExecuteCZEXTH(instruction, form);
        when ScalarOperation_C_SEXT_W =>
            ExecuteCSEXTW(instruction, form);
        when ScalarOperation_C_ZEXT_W =>
            ExecuteCZEXTW(instruction, form);
        when ScalarOperation_C_SETC_TGT =>
            ExecuteCSETCTGT(instruction, form);
        when ScalarOperation_C_SETRET =>
            ExecuteCSETRET(instruction, form);
        otherwise => unreachable;
    end;
end;
```
<!-- GENERATED-ASL-END: unit -->
