<!-- GENERATED FROM: asl/block/model/dispatch/start.asl -->
# Start

**Normative ASL source:** `asl/block/model/dispatch/start.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-BLOCK-MODEL-DISPATCH-START}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: block-model-dispatch-start-purpose role=purpose-scope -->
## Purpose and scope

This unit executes a decoded `BSTART` form. A `BSTART` opens a bundle: a group of header commands and body instructions that commits as one unit at `BSTOP` or at the next `BSTART`.

`ExecuteDecodedBundleStartWithAcceptedApplicabilityRules` does four jobs in a fixed order. It validates the operation descriptor, computes the candidate continuation target, commits any active predecessor bundle, and then opens the new bundle. `ExecuteDecodedBundleStart` is the same function with `NumericApplicabilityRules_None`. The command dispatcher calls it for `CommandHandler_ExecuteBundleStart`.

<!-- PTO-READER-BLOCK: block-model-dispatch-start-concepts role=concepts-state -->
## Concepts and visible state

- The operation descriptor is decoded from the instruction by `DecodeBundleOperationDescriptor`. It names the operation class, selector, data type, and optional branch type that the bundle will run at commit.
- The transfer kind comes from the descriptor branch type when `branch_type_valid` is set, and otherwise from the encoded form.
- The fallthrough address is the instruction PC plus the instruction length in bytes.
- The return target is the fallthrough address, unless the form carries a `uimm5` field. Then it is the instruction PC plus the length minus 2, plus `uimm5` shifted left by 1.
- `taken` is false only for a conditional transfer.

The unit reads `_BundleActive`, `_BARG`, `_ReturnAddress`, and `TPC`. It writes bundle state through `CompleteBundleAtWithAcceptedApplicabilityRules` (the predecessor commit), `ClearBundleHeaderState`, `BeginBundleAt`, and `InstallBundleOperationDescriptor`, and records faults with `SetFault`.

<!-- PTO-READER-BLOCK: block-model-dispatch-start-rules role=rules-interactions -->
## Rules and interactions

The target is chosen in this order: `Return` uses `_ReturnAddress`; `Indirect` and `IndirectCall` use the retiring bundle's `BARG.BPCN`; `Fallthrough` uses the fallthrough address; a form with a signed offset uses `TPC` plus the offset shifted left by 1; any other form uses the fallthrough address.

The checks that fault are, in order:

1. An illegal descriptor, or one rejected by the accepted applicability rules, raises `Fault_IllegalInstruction`.
2. An indirect transfer with no retiring Standard or Floating bundle raises `Fault_BundleControl`.
3. A target with bit 0 set raises `Fault_InstructionPC`.

All three happen before the predecessor commits, so a rejected `BSTART` leaves the active predecessor in place.

Design point: an indirect `BSTART` reads the retiring bundle's `BARG.BPCN` before that bundle commits. `RetiringBundleBPCNAvailable` requires an active Standard or Floating bundle, because only those kinds carry a candidate word. The value is taken as a snapshot in `retiring_bpcn`, so the commit cannot change it.

Design point: the NDF clause `PTO-REQ-BSTART-PREDECESSOR-TRANSFER-001` requires the fetched `BSTART` to be installed only when the predecessor's commit selects this instruction PC. If the predecessor commit fails, or transfers somewhere else, the function returns without opening a bundle. The `BSTART` sat on a path the program did not take, and the predecessor's chosen `TPC` is kept.

After the predecessor step, the unit clears header state and calls `BeginBundleAt`. It installs the descriptor only if no fault was recorded.

<!-- PTO-READER-BLOCK: block-model-dispatch-start-boundaries role=boundaries -->
## Architectural boundaries

This unit does not decode the command form or check the form's operand fields; the top-level command dispatcher does that first. It does not define what commit does. That belongs to the commit validation owner, which runs the selected Tile operation and then stops the bundle. It also does not write `BARG`, `BPC`, or the execution-domain token directly; `BeginBundleAt` owns those writes.

<!-- PTO-READER-BLOCK: block-model-dispatch-start-example role=example-usage -->
## Non-normative reading example

This example illustrates the current ASL owner and does not replace the normative operation.

Suppose a Standard bundle is active and its `BARG` selects fallthrough. A 4-byte `BSTART` at `0x1010` has a signed offset of `0x40`. The target is `0x1010 + 0x80 = 0x1090`, which is even. The predecessor commits and its continuation is `0x1010`, which equals the instruction PC. The new bundle opens with `BPCN` equal to `0x1090` and `TPC` equal to `0x1014`. If the predecessor had instead selected `0x2000`, this `BSTART` would not open a bundle and execution would continue at `0x2000`.

<!-- PTO-READER-BLOCK: block-model-dispatch-start-related role=related-owners-navigation -->
## Related owners

- [Begin](../lifecycle/begin.md) defines the state transition that opens the bundle.
- [Commit validation](../commit/validation.md) defines the predecessor commit.
- [Commands](commands.md) routes `CommandHandler_ExecuteBundleStart` to this unit.
- [Descriptor legality](descriptor-legality.md) defines descriptor legality and the branch-type mapping.
- [BSTART](../../lifecycle/BSTART.md) is the instruction page for the plain start forms.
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
