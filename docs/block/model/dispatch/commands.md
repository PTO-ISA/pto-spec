<!-- GENERATED FROM: asl/block/model/dispatch/commands.asl -->
# Commands

**Normative ASL source:** `asl/block/model/dispatch/commands.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-BLOCK-MODEL-DISPATCH-COMMANDS}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: block-model-dispatch-commands-purpose role=purpose-scope -->
## Purpose and scope

This unit is the central switch for block commands. After the top-level owner decodes a command form and checks its operands, it calls `ExecuteDecodedBundleCommand`. That function selects the semantic handler of the form, runs the handler-specific checks, updates bundle or architectural state, and advances `TPC` when the handler is sequential.

The commands it routes include the header commands `B.CATR`, `B.DATR`, `B.FPATR`, `B.DIM`, `B.IOR`, `B.IOT`, `B.IOS`, `B.SUBVIEW`, and `B.ASSEMBLE`, the lifecycle commands `BSTART`, `BSTOP`, and `B.HINT`, the frame commands, the `HL.Q*` queue commands, and `MCOPY` and `MSET`.

The command handler uses `BundleFixedPointAttributesCanBePlaced` from the [command data attributes](command-data-attributes.md) unit to check `B.FPATR` placement.

<!-- PTO-READER-BLOCK: block-model-dispatch-commands-concepts role=concepts-state -->
## Concepts and visible state

A bundle has a header phase and a body phase. Header commands are legal only while `_BundleActive` is true and `_BundleBodyActive` is false. Most header handlers also reject a second copy: for example, a second `B.CATR` or `B.DATR` raises `Fault_BundleControl`.

The handlers write header state such as `_BundleControlAttributes`, `_BundleDataAttributes`, `_BundleFixedPointAttributes`, `_BundleDimensions`, the scalar, Tile, and Shared binding tables, the range group used by `B.SUBVIEW` and `B.ASSEMBLE`, and `_BundleHint`.

A range group is the open window that lets a following `B.SUBVIEW` or `B.ASSEMBLE` attach to the preceding `B.IOT` or `B.IOS`. Every command other than these two range modifiers closes it first.

<!-- PTO-READER-BLOCK: block-model-dispatch-commands-rules role=rules-interactions -->
## Rules and interactions

The function checks in a fixed order before any handler effect:

1. Handlers for `ESAVE`, `ERCOV`, and cross-block transfer are unsupported and raise `Fault_IllegalInstruction`.
2. A command that breaks an open `TGPR2T` or `TIMG2COL` command stream raises `Fault_BundleControl`.
3. For `HL.QMT`, `HL.QPUSH`, and `HL.QPOP`, reserved flag combinations or illegal GPR selectors raise `Fault_IllegalInstruction`.
4. The handler runs its own placement and field checks.

If any fault is recorded, the function returns `CommandExecution_Rejected` and does not advance `TPC`.

`B.FPATR` must appear in the header, at most once, before any effective GPR, Local Tile, or Shared Tile binding. The selected operation must be a Tile matrix operation, or the operation descriptor must still be absent. An earlier zero-mask `B.IOT` or `B.IOS` alone leaves `B.FPATR` eligible.

`B.DIM` in register form adds a GPR value and an optional `uimm17` and keeps the low 16 bits. The immediate form uses `imm8`. A second value for the same dimension raises `Fault_BundleControl`.

Design point: a `B.IOT` or `B.IOS` whose `PEMode` is `000` names no PE. After its size-code encoding check, the handler records zero participation when in a header, opens a zero-mode range group, advances `TPC`, and returns. The handler's placement, binding, and allocation checks are skipped. A binding that no PE uses therefore cannot fault on those rules, although the earlier steps 1 and 2 still apply.

Design point: `B.SUBVIEW` and `B.ASSEMBLE` check the GPR selector and size code before reading any GPR. For `B.SUBVIEW`, the ASL comment states that reserved selectors or codes leave carriers and range state unchanged. In a zero-mode range group they record nothing and read no GPR.

<!-- PTO-READER-BLOCK: block-model-dispatch-commands-boundaries role=boundaries -->
## Architectural boundaries

`BSTART`, `BSTOP`, `FRET.RA`, and `FRET.STK` set `TPC` themselves, so this function does not advance it after them. It also does not advance `TPC` after a `B.HINT` trace form; the commit or the begin transition inside that handler sets it.

A `B.HINT` trace form first commits any active bundle at the hint address. If that commit selected another address, the hint returns without starting a bundle. Otherwise it clears header state and begins a new standard fallthrough bundle.

Operation-level validation and commit are not performed here. `BSTOP` delegates to `CompleteBundleAt`, and `BSTART` delegates to the start owner.

<!-- PTO-READER-BLOCK: block-model-dispatch-commands-example role=example-usage -->
## Non-normative reading example

This example illustrates the current ASL owner and does not replace the normative operation.

Suppose a bundle header contains a 4-byte `B.IOT` at address `0x2010` with `PEMode` `000` and a legal size code. `PEMaskOfPEMode` returns `0000`. The handler sets `_BundleZeroParticipationSeen`, opens a zero-mode range group, and writes `TPC` as `0x2014`. No Tile binding is added.

If the same `B.IOT` had `PEMode` `111`, mask `1111`, and appeared after `BSTOP` had closed the bundle, the placement check would raise `Fault_BundleControl`, and `TPC` would stay at `0x2010`.

<!-- PTO-READER-BLOCK: block-model-dispatch-commands-related role=related-owners-navigation -->
## Related owners

- [Top-level dispatch](top-level.md) decodes the form, checks operands, and calls this unit.
- [Command decode](decode.md) defines operand decoding and the supported-handler rules.
- [Command data attributes](command-data-attributes.md) latches `B.DATR`.
- [Bundle start dispatch](start.md) handles `BSTART` forms.
- [Commit validation](../commit/validation.md) owns `CompleteBundleAt`.
- [B.IOT](../../operands/B.IOT.md) is the instruction page for the Tile binding command.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/block/model/dispatch/commands.asl -->
```asl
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
```
<!-- GENERATED-ASL-END: unit -->
