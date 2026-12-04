// PTO-UNIT: {"id":"PTO-BLOCK-MODEL-DISPATCH-COMMANDS","surface":"block","classification":["model","dispatch","commands"],"depends_on":["PTO-BLOCK-MODEL-DISPATCH-COMMAND-DATA-ATTRIBUTES","PTO-BLOCK-MODEL-DISPATCH-INDEXED-TLSU-RANGE-COMMAND-STREAM","PTO-BLOCK-MODEL-DISPATCH-SCALAR-SCHEMA","PTO-BLOCK-MODEL-DISPATCH-START","PTO-BLOCK-MODEL-OPERANDS-RANGE-MODIFIERS","PTO-BLOCK-B-CATR","PTO-BLOCK-B-DATR","PTO-BLOCK-B-DIM","PTO-BLOCK-C-B-DIMI","PTO-BLOCK-B-FPATR","PTO-BLOCK-B-SUBVIEW","PTO-BLOCK-B-ASSEMBLE","PTO-BLOCK-B-IOR","PTO-BLOCK-B-IOT","PTO-BLOCK-B-IOS","PTO-BLOCK-BSTOP","PTO-BLOCK-C-BSTOP","PTO-BLOCK-L-BSTOP","PTO-BLOCK-B-HINT","PTO-BLOCK-MCOPY","PTO-BLOCK-MSET","PTO-BLOCK-FENTRY","PTO-BLOCK-FEXIT","PTO-BLOCK-FRET-RA","PTO-BLOCK-FRET-STK","PTO-BLOCK-HL-QMT","PTO-BLOCK-HL-QPOP","PTO-BLOCK-HL-QPUSH"]}
readonly func BundleFixedPointAttributesCanBePlaced() => boolean
begin
    if !_BundleActive ||
       _BundleBodyActive ||
       _BundleFixedPointAttributes.valid then
        return FALSE;
    end;
    if _BundleOperation.valid &&
       _BundleOperation.operation_class != BundleOperation_TileMatrix then
        return FALSE;
    end;
    return !_BundleScalarBindings[[0]].valid &&
           BundleTileBindingCount() == 0 &&
           BundleSharedBindingCount() == 0;
end;
func ExecuteDecodedBundleCommand(
    instruction: bits(64), form: integer {0..PTO_COMMAND_FORM_COUNT-1},
    length_bits: integer {16,32,48,64}) => CommandExecutionStatus
begin
    let handler = CommandHandlerOfForm(form);
    if !CommandHandlerSupported(handler) then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return CommandExecution_Rejected;
    end;
    if !BundleIndexedTLSURangeMaskCommandAllowed(handler == CommandHandler_BindBundleScalarIO) then return CommandExecution_Rejected; end;
    if !DecodedBundleCommandKeepsTGPR2TStreamLegal(instruction, form) ||
       !DecodedBundleCommandKeepsTIMG2COLStreamLegal(form) then
        SetFault(Fault_BundleControl, ReadTPC());
        return CommandExecution_Rejected;
    end;
    let range_modifier = handler == CommandHandler_ApplyBundleSubview ||
        handler == CommandHandler_ApplyBundleAssemble;
    if !range_modifier then
        // A non-modifier closes the preceding non-retroactive range group.
        CloseBundleRangeGroup();
    end;
    case handler of
        when CommandHandler_SetBundleControlAttributes =>
            if !_BundleActive || _BundleBodyActive ||
               _BundleControlAttributes.present then
                SetFault(Fault_BundleControl, ReadTPC());
                return CommandExecution_Rejected;
            end;
            ExecuteBCATR(instruction, form);
        when CommandHandler_SetBundleDataAttributes =>
            if !_BundleActive || _BundleBodyActive ||
               _BundleDataAttributesPresent then
                SetFault(Fault_BundleControl, ReadTPC());
                return CommandExecution_Rejected;
            end;
            ExecuteBDATR(instruction, form);
        when CommandHandler_SetBundleFixedPointAttributes =>
            if !BundleFixedPointAttributesCanBePlaced() then
                SetFault(Fault_BundleControl, ReadTPC());
                return CommandExecution_Rejected;
            end;
            ExecuteBFPATR(instruction, form);
        when CommandHandler_SetBundleDimension =>
            if !_BundleActive || _BundleBodyActive then
                SetFault(Fault_BundleControl, ReadTPC());
                return CommandExecution_Rejected;
            end;
            if CommandOperandPresent(form, CommandField_RegSrc) then
                ExecuteBDIM(instruction, form);
            else
                ExecuteCBDIMI(instruction, form);
            end;
        when CommandHandler_BindBundleSharedIO =>
            if ExecuteBIOS(instruction, form) then
                WriteTPC(ReadTPC() + (Zeros{PTO_XLEN} + (length_bits DIV 8)));
                return CommandExecution_Executed;
            end;
        when CommandHandler_BindBundleScalarIO =>
            ExecuteBIOR(instruction, form);
        when CommandHandler_BindBundleTileIO =>
            if ExecuteBIOT(instruction, form) then
                WriteTPC(ReadTPC() + (Zeros{PTO_XLEN} + (length_bits DIV 8)));
                return CommandExecution_Executed;
            end;
        when CommandHandler_ApplyBundleSubview =>
            ExecuteBSUBVIEW(instruction, form);
        when CommandHandler_ApplyBundleAssemble =>
            ExecuteBASSEMBLE(instruction, form);
        when CommandHandler_ExecuteBundleStart =>
            return ExecuteDecodedBundleStart(instruction, form, length_bits);
        when CommandHandler_ExecuteBundleStop =>
            let completed = if length_bits == 16 then ExecuteCBSTOP()
                else if length_bits == 32 then ExecuteBSTOP()
                else if length_bits == 64 then ExecuteLBSTOP()
                else CompleteBundleAt(ReadTPC() +
                    (Zeros{PTO_XLEN} + (length_bits DIV 8)));
            if !completed then
                if _LastFault != Fault_None then return CommandExecution_Rejected; end;
                if CurrentAtomicTStoreDrainPending() then return CommandExecution_Blocked; end;
            end;
        when CommandHandler_SetBundleHint =>
            return ExecuteBHINT(instruction, form, length_bits);
        when CommandHandler_SaveExecutionContext =>
            SaveExecutionContextState(
                ReadReg5(CommandDecodedReg5(instruction, form,
                    CommandField_RegSrc0)),
                ReadReg5(CommandDecodedReg5(instruction, form,
                    CommandField_RegSrc1)),
                ReadReg5(CommandDecodedReg5(instruction, form,
                    CommandField_RegSrc2)));
        when CommandHandler_RecoverExecutionContext =>
            RecoverExecutionContextState(
                ReadReg5(CommandDecodedReg5(instruction, form,
                    CommandField_RegSrc0)),
                ReadReg5(CommandDecodedReg5(instruction, form,
                    CommandField_RegSrc1)),
                ReadReg5(CommandDecodedReg5(instruction, form,
                    CommandField_RegSrc2)));
        when CommandHandler_ExecuteFrameEntry =>
            ExecuteFENTRY(instruction, form);
        when CommandHandler_ExecuteFrameExit =>
            ExecuteFEXIT(instruction, form);
        when CommandHandler_ExecuteFrameReturnAddress =>
            ExecuteFRETRA(instruction, form);
        when CommandHandler_ExecuteFrameReturnStack =>
            ExecuteFRETSTK(instruction, form);
        when CommandHandler_ExecuteQueueMove =>
            ExecuteHLQMT(instruction, form);
        when CommandHandler_ExecuteQueuePop =>
            ExecuteHLQPOP(instruction, form);
        when CommandHandler_ExecuteQueuePush =>
            ExecuteHLQPUSH(instruction, form);
        when CommandHandler_ExecuteMemoryCopy =>
            ExecuteMCOPY(instruction, form);
        when CommandHandler_ExecuteMemorySet =>
            ExecuteMSET(instruction, form);
        when CommandHandler_ExecuteCrossBlockTransfer =>
            ExecuteCrossBlockTransferState(
                DecodeCommandOperandRaw(instruction, form,
                    CommandField_ACR_ID)[9:0],
                DecodeCommandOperandRaw(instruction, form,
                    CommandField_CROSS_BID)[6:0]);
        otherwise =>
            unreachable;
    end;
    if _LastFault != Fault_None then
        return CommandExecution_Rejected;
    end;
    if CommandHandlerAdvancesSequentially(handler) then
        WriteTPC(ReadTPC() + (Zeros{PTO_XLEN} + (length_bits DIV 8)));
    end;
    return CommandExecution_Executed;
end;
