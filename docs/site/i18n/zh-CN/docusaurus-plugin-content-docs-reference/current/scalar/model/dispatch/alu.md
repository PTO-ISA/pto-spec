<!-- GENERATED FROM: asl/scalar/model/dispatch/alu.asl -->
# ALU

**Normative ASL source:** `asl/scalar/model/dispatch/alu.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-SCALAR-MODEL-DISPATCH-ALU}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-purpose role=purpose-scope -->
## 用途与范围

本单元执行每个已译码的标量 ALU 形式。`ExecuteDecodedALUForm` 按运算分支。对大多数运算，它读取已译码操作数，并调用[ALU 语义](../alu/semantics.md)中的取值函数。

五个共享辅助函数覆盖常见形态：

- `ExecuteDecodedBinary` 用于带 `SrcRType` 和 `shamt` 的寄存器形式，例如 `ADD` 和 `XORW`；
- `ExecuteDecodedImmediateBinary` 用于立即数形式，例如 `ADDI` 和 `HL.ORI`；
- `ExecuteDecodedSimpleBinary` 用于寄存器移位和 `MIN`/`MAX`；
- `ExecuteDecodedShiftImmediate` 用于立即数移位；
- `ExecuteDecodedCompressedBinary` 用于 16 位的 `C.ADD`、`C.SUB`、`C.AND` 和 `C.OR`。

其余运算（包括除法、乘法、位域、选择和立即数物化形式）在分支内直接处理。

<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-concepts role=concepts-state -->
## 概念与可见状态

Reg5 选择子是 5 位寄存器码。作为源时，0 到 23 表示 GPR，24 到 27 表示 T#1 到 T#4，28 到 31 表示 U#1 到 U#4。作为目标时，1 到 23 写 GPR，30 压入 U，31 压入 T，其余丢弃。

大多数压缩 ALU 形式（例如 `C.ADD`、`C.ADDI` 和 `C.SEXT.B`）没有目标字段；`WriteCompressedTResult` 把其结果压入 T。`C.MOVI` 和 `C.MOVR` 带有 `RegDst` 字段。`C.SLLI` 和 `C.SRLI` 以 T#1 作为左操作数。

立即数字段取决于运算。`ADDI`、`SUBI` 及其 W 和 `HL` 版本使用无符号立即数（`uimm12`、`uimm24`）；`ANDI`、`ORI`、`XORI` 及其各版本使用有符号立即数（`simm12`、`simm24`）。

<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-rules role=rules-interactions -->
## 规则与交互

`ExecuteDecodedBinary` 读取 `SrcL` 和 `SrcR`，译码二元右操作数修饰符并应用它，把结果左移 `shamt` 位，然后执行 64 位运算或字运算。AND、OR 和 XOR 传入 `logical_family` 为 TRUE，因此修饰符 `.not` 对右操作数取反；ADD 和 SUB 使用 `.neg`。

设计要点：每个处理函数在调用 `WriteReg5` 之前把每个源读入局部值。同时作为源的目标，或压入某个源所读队列的操作，都无法改变同一指令中使用的值。

成对形式按固定顺序写两个目标：

| 运算 | 第一次写入 | 第二次写入 |
| --- | --- | --- |
| `HL.MUL`、`HL.MULU`、`HL.MADD`、`HL.MADDW` | `RegDst0` 低位 | `RegDst1` 高位 |
| `HL.DIV`、`HL.DIVU` 及 W 形式 | `RegDst0` 商 | `RegDst1` 余数 |
| `HL.REM`、`HL.REMU` 及 W 形式 | `RegDst0` 余数 | `RegDst1` 商 |
| `HL.CCAT`、`HL.CCATW` | `RegDst0` 低位 | `RegDst1` 高位 |

设计要点：固定的写入顺序使目标别名具有确定结果。如果两个字段指向同一 GPR，第二次写入就是最终值。

`CSEL` 读取 `SrcP`、`SrcL` 和 `SrcR`。若 `SrcP` 非零则返回 `SrcL`，否则返回 `SrcR`；当原始 `SrcRType` 为 `11` 时对其取负。

`C.SETC.TGT` 和 `C.SETRET` 是带控制效果的 ALU 形式。它们调用 `SetCompressedCommitTarget` 和 `SetReturnAddress`。

<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-boundaries role=boundaries -->
## 架构边界

ALU 取值运算都不产生故障。除以零返回已定义的值。故障仍可能来自顶层合法性检查（例如不可用的 T/U 源），以及在没有活动的 Standard 或 Floating 指令束、或该指令束的压缩提交目标已被设置时来自 `C.SETC.TGT`。

本单元不推进 TPC；处理函数返回后由顶层分派推进。

<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-example role=example-usage -->
## 非规范阅读示例

取 16 位字 0xC0C8。其低六位为 0x08，即掩码 0x3F 下 `C.ADD` 的匹配值。

| 字段 | 位 | 原始值 | 含义 |
| --- | --- | --- | --- |
| `SrcL` | 10:6 | 3 | GPR 3 |
| `SrcR` | 15:11 | 24 | T#1 |

设 GPR 3 持有 10，T#1 持有 5。

- 顶层分派确认 T#1 有效。
- 处理函数读取 10 和 5，相加，并把 15 压入 T。
- 原 T#1 变为 T#2，新的 T#1 为 15。
- TPC 推进 2。

<!-- PTO-READER-BLOCK: scalar-model-dispatch-alu-related role=related-owners-navigation -->
## 相关所有者

- [ALU 语义](../alu/semantics.md)拥有此处使用的所有取值规则。
- [标量译码辅助函数](decode.md)拥有字段译码和 `SrcRType` 表。
- [标量操作数](../types/operands.md)拥有 Reg5 读取、压入和丢弃。
- [SYS 语义](../sys/semantics.md)拥有 `SetCompressedCommitTarget`。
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
