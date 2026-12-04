// PTO-INSTRUCTION: {"assembly":["ssrswap SrcL, SSR_ID, ->{t, u, Rd}"],"block":[],"catalog_indices":[435],"catalog_records":[{"asm":"ssrswap SrcL, SSR_ID, ->{t, u, Rd}","constraints":[],"encoding":[{"index":0,"mask":"0x0000707f","match":"0x0000203b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SSR_ID","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":12}],"signedness":"encoding-defined","width":12},{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"ssrswap_32_a01c7e2c7c29","length_bits":32,"mnemonic":"SSRSWAP","semantic_family":"SYS","semantic_group":"SYS","semantic_handler":"ExecuteSystemRegisterSwap","semantic_summary":"SSRSWAP atomically swaps the complete encoded system-register address.","status":"accepted"}],"classification":["sys"],"contract":{"block_composition":["SSRSWAP executes as one scalar operation in the body of an active SYS block."],"canonical_assembly":["ssrswap SrcL, SSR_ID, ->{t, u, Rd}"],"defaults":["Every displayed operand is encoded explicitly. Encoded zero is an assigned value and never denotes omission."],"encoding_class":"standalone-encoded","examples":["ssrswap SrcL, SSR_ID, ->{t, u, Rd}"],"exceptions":["Invalid block placement raises Illegal Block Exception before encoded-field legality or effects.","A reserved encoding or rejected access raises Illegal Instruction before destination, queue, system-state, or TPC effects."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero names the architectural zero GPR.","SSR_ID":"Encoded zero selects value zero of the system-register identifier.","SrcL":"Encoded zero names the architectural zero GPR."},"legality":["Every fixed bit and explicit field constraint is checked before operation semantics.","The complete encoded address is checked against its RO, WO, RW, unknown-address, and current-ACR access rules before effects.","MSGB registers reject SSRSWAP before any read-side effect, even when their access class is RW."],"memory_effects":["none"],"operands":[{"field":"RegDst","role":"Reg5 destination: discard, R1..R23, push U, or push T"},{"field":"SSR_ID","role":"system-register identifier"},{"field":"SrcL","role":"Reg5 source: R0..R23, T#1..T#4, or U#1..U#4"}],"ordering":["Preflight read permission, write permission, and RW access class before reading SrcL or the old register value.","Snapshot SrcL, read the old value, write the new value, publish the old value, and then advance TPC."],"standalone_opcode":true,"state_effects":["Atomically exchange the selected RW system register with the snapshotted source and publish the old value through RegDst.","A rejected swap performs neither read-side effects nor register, destination, queue, or TPC effects."]},"depends_on":["PTO-SCALAR-MODEL-SYS-REGISTERS","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-SEMANTICS"],"id":"PTO-SCALAR-SSRSWAP","mnemonic":"SSRSWAP","summary":"SSRSWAP atomically swaps the complete encoded system-register address.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-SSRSWAP-ADR-CONTRACT-001
// ndf: kind=contract level=L1 layer=scalar status=accepted
// Decisions: ADR-0031.
// SSRSWAP MUST enforce its mnemonic-owned system or maintenance access
// domain before effects and MUST preserve destination, queue, and system state
// on rejection except for the ordinary instruction-attempt trap envelope.
// NDF-END: PTO-SSRSWAP-ADR-CONTRACT-001
readonly func SSRSWAPOperation()
    => ScalarOperation
begin
    return ScalarOperation_SSRSWAP;
end;
readonly func SSRSWAPHandler()
    => ScalarSemanticHandler
begin
    return ScalarHandler_ExecuteSystemRegisterSwap;
end;

pure func SSRSWAPRequiresSystemBlock()
    => boolean
begin
    return TRUE;
end;

pure func SSRSWAPSystemTransferKind()
    => bits(2)
begin
    return '10';
end;

pure func SSRSWAPSystemAddressWidth()
    => integer {5,12,24}
begin
    return 12;
end;

pure func SSRSWAPPushesTemporaryT()
    => boolean
begin
    return FALSE;
end;

func ExecuteSSRSWAP(instruction: bits(48),
                    form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let SSR_ID: bits(12) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SSR_ID)[11:0];
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];

    // DOC-BEGIN: decode
    let address = ZeroExtend{24}(SSR_ID);
    let n = UInt(SrcL);
    let d = UInt(RegDst);
    // DOC-END: decode

    // DOC-BEGIN: operation
    if !SystemRegisterSwapPermitted(address) then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return;
    end;

    let value = Reg5(n);
    let old = SwapSystemRegisterAddress(address, value);
    if _LastFault == Fault_None then
        Reg5(d) = old;
    end;
    // DOC-END: operation
end;
