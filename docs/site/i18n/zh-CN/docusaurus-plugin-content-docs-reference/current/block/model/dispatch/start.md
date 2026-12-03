<!-- GENERATED FROM: asl/block/model/dispatch/start.asl -->
# Start

**Normative ASL source:** `asl/block/model/dispatch/start.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-BLOCK-MODEL-DISPATCH-START}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: block-model-dispatch-start-purpose role=purpose-scope -->
## 用途与范围

本单元执行已译码的 `BSTART` 形式。`BSTART` 打开一个指令束：一组头部命令和主体指令，在 `BSTOP` 或下一个 `BSTART` 处作为一个整体提交。

`ExecuteDecodedBundleStartWithAcceptedApplicabilityRules` 按固定顺序完成四件事：校验操作描述符，计算候选续行目标，提交任何活动的前驱指令束，然后打开新的指令束。`ExecuteDecodedBundleStart` 是以 `NumericApplicabilityRules_None` 调用的同一函数。命令分派器针对 `CommandHandler_ExecuteBundleStart` 调用它。

<!-- PTO-READER-BLOCK: block-model-dispatch-start-concepts role=concepts-state -->
## 概念与可见状态

- 操作描述符由 `DecodeBundleOperationDescriptor` 从指令中译码。它给出指令束在提交时要执行的操作类别、选择子、数据类型以及可选的分支类型。
- 当设置了 `branch_type_valid` 时，转移种类取自描述符的分支类型，否则取自已编码的形式。
- 顺序地址是指令 PC 加上以字节计的指令长度。
- 返回目标是顺序地址；但如果该形式带有 `uimm5` 字段，则返回目标是指令 PC 加上长度减 2，再加上左移 1 位的 `uimm5`。
- 只有条件转移的 `taken` 为假。

本单元读取 `_BundleActive`、`_BARG`、`_ReturnAddress` 和 `TPC`。它通过 `CompleteBundleAtWithAcceptedApplicabilityRules`（前驱提交）、`ClearBundleHeaderState`、`BeginBundleAt` 和 `InstallBundleOperationDescriptor` 写入指令束状态，并用 `SetFault` 记录故障。

<!-- PTO-READER-BLOCK: block-model-dispatch-start-rules role=rules-interactions -->
## 规则与交互

目标按以下顺序选择：`Return` 使用 `_ReturnAddress`；`Indirect` 和 `IndirectCall` 使用即将退役指令束的 `BARG.BPCN`；`Fallthrough` 使用顺序地址；带有符号偏移的形式使用 `TPC` 加上左移 1 位的偏移；其他形式使用顺序地址。

会引发故障的检查依次为：

1. 非法描述符，或被已接受适用性规则拒绝的描述符，引发 `Fault_IllegalInstruction`。
2. 没有即将退役的 Standard 或 Floating 指令束时的间接转移，引发 `Fault_BundleControl`。
3. 位 0 置位的目标引发 `Fault_InstructionPC`。

这三项都在前驱提交之前发生，因此被拒绝的 `BSTART` 会保留活动的前驱指令束。

设计要点：间接 `BSTART` 在即将退役的指令束提交之前读取其 `BARG.BPCN`。`RetiringBundleBPCNAvailable` 要求存在活动的 Standard 或 Floating 指令束，因为只有这两类带有候选字。该值以快照形式保存在 `retiring_bpcn` 中，因此提交不会改变它。

设计要点：NDF 条款 `PTO-REQ-BSTART-PREDECESSOR-TRANSFER-001` 要求只有当前驱提交选择了本指令 PC 时才安装取到的 `BSTART`。如果前驱提交失败，或转移到其他位置，函数直接返回而不打开指令束。该 `BSTART` 位于程序未走的路径上，前驱选定的 `TPC` 被保留。

前驱步骤之后，本单元清除头部状态并调用 `BeginBundleAt`。只有未记录故障时，它才安装描述符。

<!-- PTO-READER-BLOCK: block-model-dispatch-start-boundaries role=boundaries -->
## 架构边界

本单元不译码命令形式，也不检查该形式的操作数字段；顶层命令分派器先完成这些。它不定义提交的内容，那属于提交校验所有者，它执行选定的 Tile 操作然后停止指令束。它也不直接写入 `BARG`、`BPC` 或执行域令牌；这些写入由 `BeginBundleAt` 负责。

<!-- PTO-READER-BLOCK: block-model-dispatch-start-example role=example-usage -->
## 非规范阅读示例

本示例只用于演示当前 ASL 所有者，不替代规范操作。

假设一个 Standard 指令束处于活动状态，其 `BARG` 选择顺序续行。位于 `0x1010` 的 4 字节 `BSTART` 带有符号偏移 `0x40`。目标为 `0x1010 + 0x80 = 0x1090`，是偶数。前驱提交后续行地址为 `0x1010`，等于指令 PC。新指令束打开，`BPCN` 为 `0x1090`，`TPC` 为 `0x1014`。如果前驱选择的是 `0x2000`，该 `BSTART` 不会打开指令束，执行在 `0x2000` 继续。

<!-- PTO-READER-BLOCK: block-model-dispatch-start-related role=related-owners-navigation -->
## 相关所有者

- [Begin](../lifecycle/begin.md) 定义打开指令束的状态转换。
- [Commit validation](../commit/validation.md) 定义前驱提交。
- [Commands](commands.md) 将 `CommandHandler_ExecuteBundleStart` 路由到本单元。
- [Descriptor legality](descriptor-legality.md) 定义描述符合法性与分支类型映射。
- [BSTART](../../lifecycle/BSTART.md) 是普通启动形式的指令页面。
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/block/model/dispatch/start.asl -->
```asl
// PTO-UNIT: {"id":"PTO-BLOCK-MODEL-DISPATCH-START","surface":"block","classification":["model","dispatch","start"],"depends_on":["PTO-BLOCK-MODEL-COMMIT-VALIDATION","PTO-BLOCK-BSTART","PTO-BLOCK-C-BSTART","PTO-BLOCK-BSTART-STD","PTO-BLOCK-BSTART-FP","PTO-BLOCK-C-BSTART-STD","PTO-BLOCK-C-BSTART-FP","PTO-BLOCK-BSTART-SYS","PTO-BLOCK-C-BSTART-SYS","PTO-BLOCK-BSTART-ICALL","PTO-BLOCK-BSTART-TEPL","PTO-BLOCK-BSTART-VEC","PTO-BLOCK-BSTART-SFU","PTO-BLOCK-BSTART-TMOV","PTO-BLOCK-BSTART-GMOV","PTO-BLOCK-BSTART-TIMG2COL","PTO-BLOCK-BSTART-TLOAD","PTO-BLOCK-BSTART-TSTORE","PTO-BLOCK-BSTART-TPREFETCH","PTO-BLOCK-BSTART-TGEMV-ACC","PTO-BLOCK-BSTART-TGEMV-BIAS","PTO-BLOCK-BSTART-TGEMV","PTO-BLOCK-BSTART-TGEMVMX-ACC","PTO-BLOCK-BSTART-TGEMVMX-BIAS","PTO-BLOCK-BSTART-TGEMVMX","PTO-BLOCK-BSTART-TMATMUL-ACC","PTO-BLOCK-BSTART-TMATMUL-BIAS","PTO-BLOCK-BSTART-TMATMUL","PTO-BLOCK-BSTART-TMATMULMX-ACC","PTO-BLOCK-BSTART-TMATMULMX-BIAS","PTO-BLOCK-BSTART-TMATMULMX","PTO-BLOCK-BSTART-MGATHER-ADD","PTO-BLOCK-BSTART-MGATHER-AND","PTO-BLOCK-BSTART-MGATHER-CAS","PTO-BLOCK-BSTART-MGATHER-DEC","PTO-BLOCK-BSTART-MGATHER-EXCH","PTO-BLOCK-BSTART-MGATHER-INC","PTO-BLOCK-BSTART-MGATHER-MASK","PTO-BLOCK-BSTART-MGATHER-MAX","PTO-BLOCK-BSTART-MGATHER-MIN","PTO-BLOCK-BSTART-MGATHER-OR","PTO-BLOCK-BSTART-MGATHER-XOR","PTO-BLOCK-BSTART-MGATHER","PTO-BLOCK-BSTART-MSCATTER-ADD","PTO-BLOCK-BSTART-MSCATTER-AND","PTO-BLOCK-BSTART-MSCATTER-DEC","PTO-BLOCK-BSTART-MSCATTER-INC","PTO-BLOCK-BSTART-MSCATTER-MASK","PTO-BLOCK-BSTART-MSCATTER-MAX","PTO-BLOCK-BSTART-MSCATTER-MIN","PTO-BLOCK-BSTART-MSCATTER-OR","PTO-BLOCK-BSTART-MSCATTER-POPC","PTO-BLOCK-BSTART-MSCATTER-XOR","PTO-BLOCK-BSTART-MSCATTER"]}

// NDF-BEGIN: PTO-REQ-BSTART-PREDECESSOR-TRANSFER-001
// ndf: kind=contract level=L1 layer=block status=accepted
// A following BSTART MUST first commit an active predecessor.  It MUST install
// the fetched BSTART only when the predecessor-selected TPC equals the fetched
// instruction PC; otherwise it MUST preserve that selected TPC and MUST NOT
// install the BSTART from the unselected path.
// NDF-END: PTO-REQ-BSTART-PREDECESSOR-TRANSFER-001

readonly func CommandDecodedBundleTarget(
    instruction: bits(64),
    form: integer {0..PTO_COMMAND_FORM_COUNT-1}) => Word
begin
    let offset = CommandSignedOffsetOfForm(instruction, form);
    return ReadTPC() + LSL(offset, 1);
end;

func ExecuteDecodedBundleStartWithAcceptedApplicabilityRules(
    rules: NumericApplicabilityRuleSet,
    instruction: bits(64),
    form: integer {0..PTO_COMMAND_FORM_COUNT-1},
    length_bits: integer {16,32,48,64}) => CommandExecutionStatus
begin
    let instruction_pc = ReadTPC();
    let kind = CommandBundleKindOfForm(form);
    let descriptor = DecodeBundleOperationDescriptor(instruction, form);
    if !BundleOperationDescriptorLegal(descriptor) then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return CommandExecution_Rejected;
    end;
    if BundleOperationDescriptorRejectedByAcceptedApplicabilityRules(
        rules, descriptor) then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return CommandExecution_Rejected;
    end;
    case CommandOperationOfForm(form) of
        when CommandOperation_bstart_32_7eb93b649748,
             CommandOperation_bstart_32_e11e678a32ac =>
            return ExecuteBSTART(rules, instruction, form, length_bits, descriptor);
        when CommandOperation_c_bstart_16_c4e238a9227a,
             CommandOperation_c_bstart_16_f833d2a4753c =>
            return ExecuteCBSTART(rules, instruction, form, length_bits, descriptor);
        when CommandOperation_bstart_std_32_1ef99c4cedcb,
             CommandOperation_bstart_std_32_441ad677fffe,
             CommandOperation_bstart_std_32_816dfa76cc4a,
             CommandOperation_bstart_std_32_986b7ee2cf6a,
             CommandOperation_bstart_std_32_c1de85e06878,
             CommandOperation_bstart_std_32_b05390d367cf =>
            return ExecuteBSTARTSTD(rules, instruction, form, length_bits, descriptor);
        when CommandOperation_bstart_fp_32_0c671a644214,
             CommandOperation_bstart_fp_32_58ad7954fb49,
             CommandOperation_bstart_fp_32_7978795a29a1,
             CommandOperation_bstart_fp_32_d00a708a81f0,
             CommandOperation_bstart_fp_32_face4f238d84,
             CommandOperation_bstart_fp_32_dd7bc8dd694c =>
            return ExecuteBSTARTFP(rules, instruction, form, length_bits, descriptor);
        when CommandOperation_c_bstart_std_16_8b40f078c14a =>
            return ExecuteCBSTARTSTD(rules, instruction, length_bits, descriptor);
        when CommandOperation_c_bstart_fp_16_9dcef7e3a85b =>
            return ExecuteCBSTARTFP(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_sys_32_762d9d84a6d8 =>
            return ExecuteBSTARTSYS(rules, instruction, length_bits, descriptor);
        when CommandOperation_c_bstart_sys_16_ec213ce96eb7 =>
            return ExecuteCBSTARTSYS(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_icall_32_50166001 =>
            return ExecuteBSTARTICALL(rules, instruction, form, length_bits, descriptor);
        when CommandOperation_bstart_tepl_32_d022db6dacb3 =>
            let decoded = DecodeTileOperation(TileDecode_TEPL,
                BundleOperationDecodeCode(descriptor));
            if decoded != PTO_TILE_OPERATION_COUNT then
                let operation = decoded as integer {0..PTO_TILE_OPERATION_COUNT-1};
                if BSTARTSFUAcceptsTileOperation(operation) then
                    return ExecuteBSTARTSFU(rules, instruction, length_bits, descriptor);
                elsif BSTARTVECAcceptsTileOperation(operation) then
                    return ExecuteBSTARTVEC(rules, instruction, length_bits, descriptor);
                end;
            end;
            return ExecuteBSTARTTEPL(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tmov_32_211446509efb =>
            return ExecuteBSTARTTMOV(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_gmov_32_6c21e223eaa7 =>
            return ExecuteBSTARTGMOV(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_timg2col_32_7a0f8d6c3e21 =>
            return ExecuteBSTARTTIMG2COL(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tload_32_d0c18bb0ab15 =>
            return ExecuteBSTARTTLOAD(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tstore_32_4048b6e8b0f4 =>
            return ExecuteBSTARTTSTORE(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tprefetch_32_d5f83e5aadf6 =>
            return ExecuteBSTARTTPREFETCH(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tgemv_acc_32_9a471b21913e =>
            return ExecuteBSTARTTGEMVACC(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tgemv_bias_32_186ee96c0a8b =>
            return ExecuteBSTARTTGEMVBIAS(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tgemv_32_ae19f5b678f5 =>
            return ExecuteBSTARTTGEMV(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tgemvmx_acc_32_368647b04bb0 =>
            return ExecuteBSTARTTGEMVMXACC(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tgemvmx_bias_32_d23011f15171 =>
            return ExecuteBSTARTTGEMVMXBIAS(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tgemvmx_32_ae5e005f6589 =>
            return ExecuteBSTARTTGEMVMX(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tmatmul_acc_32_0c8c62e5f00a =>
            return ExecuteBSTARTTMATMULACC(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tmatmul_bias_32_4d5a498d12f3 =>
            return ExecuteBSTARTTMATMULBIAS(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tmatmul_32_f9da70e4e0ad =>
            return ExecuteBSTARTTMATMUL(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tmatmulmx_acc_32_70fa59b0ab4c =>
            return ExecuteBSTARTTMATMULMXACC(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tmatmulmx_bias_32_098c7efa51b0 =>
            return ExecuteBSTARTTMATMULMXBIAS(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_tmatmulmx_32_e26cb3874648 =>
            return ExecuteBSTARTTMATMULMX(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_add_32_gm12 =>
            return ExecuteBSTARTMGATHERADD(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_and_32_gm16 =>
            return ExecuteBSTARTMGATHERAND(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_cas_32_fd8c8a3b720a =>
            return ExecuteBSTARTMGATHERCAS(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_dec_32_gm15 =>
            return ExecuteBSTARTMGATHERDEC(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_exch_32_gm09 =>
            return ExecuteBSTARTMGATHEREXCH(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_inc_32_gm14 =>
            return ExecuteBSTARTMGATHERINC(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_mask_32_5573241cd944 =>
            return ExecuteBSTARTMGATHERMASK(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_max_32_gm10 =>
            return ExecuteBSTARTMGATHERMAX(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_min_32_gm11 =>
            return ExecuteBSTARTMGATHERMIN(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_or_32_gm17 =>
            return ExecuteBSTARTMGATHEROR(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_xor_32_gm18 =>
            return ExecuteBSTARTMGATHERXOR(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mgather_32_c9defbf18276 =>
            return ExecuteBSTARTMGATHER(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_add_32_gm21 =>
            return ExecuteBSTARTMSCATTERADD(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_and_32_gm24 =>
            return ExecuteBSTARTMSCATTERAND(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_dec_32_gm23 =>
            return ExecuteBSTARTMSCATTERDEC(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_inc_32_gm22 =>
            return ExecuteBSTARTMSCATTERINC(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_mask_32_2a33eed646f7 =>
            return ExecuteBSTARTMSCATTERMASK(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_max_32_gm19 =>
            return ExecuteBSTARTMSCATTERMAX(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_min_32_gm20 =>
            return ExecuteBSTARTMSCATTERMIN(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_or_32_gm25 =>
            return ExecuteBSTARTMSCATTEROR(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_popc_32_gm27 =>
            return ExecuteBSTARTMSCATTERPOPC(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_xor_32_gm26 =>
            return ExecuteBSTARTMSCATTERXOR(rules, instruction, length_bits, descriptor);
        when CommandOperation_bstart_mscatter_32_0f0ba08bd798 =>
            return ExecuteBSTARTMSCATTER(rules, instruction, length_bits, descriptor);
        otherwise =>
            let transfer = if descriptor.branch_type_valid then
                BundleTransferOfBranchType(descriptor.branch_type)
                else CommandBundleTransferOfForm(form);
            let fallthrough = instruction_pc + (Zeros{PTO_XLEN} + (length_bits DIV 8));
            let direct_target = if CommandHasSignedOffset(form) then
                CommandDecodedBundleTarget(instruction, form) else fallthrough;
            let return_target = if CommandOperandPresent(form, CommandField_uimm5) then
                instruction_pc + (Zeros{PTO_XLEN} + ((length_bits DIV 8) - 2)) +
                LSL(CommandDecodedWord(instruction, form, CommandField_uimm5), 1)
                else fallthrough;
            return StartBundleWithTransfer(rules, instruction, descriptor,
                kind, transfer, instruction_pc, direct_target, fallthrough, return_target);
    end;
end;

func ExecuteDecodedBundleStart(instruction: bits(64),
                              form: integer {0..PTO_COMMAND_FORM_COUNT-1},
                              length_bits: integer {16,32,48,64})
                              => CommandExecutionStatus
begin
    return ExecuteDecodedBundleStartWithAcceptedApplicabilityRules(
        NumericApplicabilityRules_None, instruction, form, length_bits);
end;
```
<!-- GENERATED-ASL-END: unit -->
