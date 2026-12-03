// PTO-UNIT: {"id":"PTO-SCALAR-MODEL-DISPATCH-AGU","surface":"scalar","classification":["model","dispatch","agu"],"depends_on":["PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-AGU-ADDRESSING","PTO-SCALAR-C-LDI","PTO-SCALAR-C-LWI","PTO-SCALAR-C-SDI","PTO-SCALAR-C-SWI","PTO-SCALAR-HL-LB-PCR","PTO-SCALAR-HL-LB-PO","PTO-SCALAR-HL-LB-PR","PTO-SCALAR-HL-LBI-PO","PTO-SCALAR-HL-LBI-PR","PTO-SCALAR-HL-LBI","PTO-SCALAR-HL-LBIP","PTO-SCALAR-HL-LBP","PTO-SCALAR-HL-LBU-PCR","PTO-SCALAR-HL-LBU-PO","PTO-SCALAR-HL-LBU-PR","PTO-SCALAR-HL-LBUI-PO","PTO-SCALAR-HL-LBUI-PR","PTO-SCALAR-HL-LBUI","PTO-SCALAR-HL-LBUIP","PTO-SCALAR-HL-LBUP","PTO-SCALAR-HL-LD-PCR","PTO-SCALAR-HL-LD-PO","PTO-SCALAR-HL-LD-PR","PTO-SCALAR-HL-LDI-PO","PTO-SCALAR-HL-LDI-PR","PTO-SCALAR-HL-LDI-U","PTO-SCALAR-HL-LDI-UPO","PTO-SCALAR-HL-LDI-UPR","PTO-SCALAR-HL-LDI","PTO-SCALAR-HL-LDIP-U","PTO-SCALAR-HL-LDIP","PTO-SCALAR-HL-LDP","PTO-SCALAR-HL-LH-PCR","PTO-SCALAR-HL-LH-PO","PTO-SCALAR-HL-LH-PR","PTO-SCALAR-HL-LHI-PO","PTO-SCALAR-HL-LHI-PR","PTO-SCALAR-HL-LHI-U","PTO-SCALAR-HL-LHI-UPO","PTO-SCALAR-HL-LHI-UPR","PTO-SCALAR-HL-LHI","PTO-SCALAR-HL-LHIP-U","PTO-SCALAR-HL-LHIP","PTO-SCALAR-HL-LHP","PTO-SCALAR-HL-LHU-PCR","PTO-SCALAR-HL-LHU-PO","PTO-SCALAR-HL-LHU-PR","PTO-SCALAR-HL-LHUI-PO","PTO-SCALAR-HL-LHUI-PR","PTO-SCALAR-HL-LHUI-U","PTO-SCALAR-HL-LHUI-UPO","PTO-SCALAR-HL-LHUI-UPR","PTO-SCALAR-HL-LHUI","PTO-SCALAR-HL-LHUIP-U","PTO-SCALAR-HL-LHUIP","PTO-SCALAR-HL-LHUP","PTO-SCALAR-HL-LW-PCR","PTO-SCALAR-HL-LW-PO","PTO-SCALAR-HL-LW-PR","PTO-SCALAR-HL-LWI-PO","PTO-SCALAR-HL-LWI-PR","PTO-SCALAR-HL-LWI-U","PTO-SCALAR-HL-LWI-UPO","PTO-SCALAR-HL-LWI-UPR","PTO-SCALAR-HL-LWI","PTO-SCALAR-HL-LWIP-U","PTO-SCALAR-HL-LWIP","PTO-SCALAR-HL-LWP","PTO-SCALAR-HL-LWU-PCR","PTO-SCALAR-HL-LWU-PO","PTO-SCALAR-HL-LWU-PR","PTO-SCALAR-HL-LWUI-PO","PTO-SCALAR-HL-LWUI-PR","PTO-SCALAR-HL-LWUI-U","PTO-SCALAR-HL-LWUI-UPO","PTO-SCALAR-HL-LWUI-UPR","PTO-SCALAR-HL-LWUI","PTO-SCALAR-HL-LWUIP-U","PTO-SCALAR-HL-LWUIP","PTO-SCALAR-HL-LWUP","PTO-SCALAR-HL-PRF-A","PTO-SCALAR-HL-PRF","PTO-SCALAR-HL-PRFI-U","PTO-SCALAR-HL-PRFI-UA","PTO-SCALAR-HL-SB-PCR","PTO-SCALAR-HL-SB-PO","PTO-SCALAR-HL-SB-PR","PTO-SCALAR-HL-SBI-PO","PTO-SCALAR-HL-SBI-PR","PTO-SCALAR-HL-SBI","PTO-SCALAR-HL-SBIP","PTO-SCALAR-HL-SBP","PTO-SCALAR-HL-SD-PCR","PTO-SCALAR-HL-SD-PO","PTO-SCALAR-HL-SD-PR","PTO-SCALAR-HL-SD-UPO","PTO-SCALAR-HL-SD-UPR","PTO-SCALAR-HL-SDI-PO","PTO-SCALAR-HL-SDI-PR","PTO-SCALAR-HL-SDI-U","PTO-SCALAR-HL-SDI-UPO","PTO-SCALAR-HL-SDI-UPR","PTO-SCALAR-HL-SDI","PTO-SCALAR-HL-SDIP-U","PTO-SCALAR-HL-SDIP","PTO-SCALAR-HL-SDP-U","PTO-SCALAR-HL-SDP","PTO-SCALAR-HL-SH-PCR","PTO-SCALAR-HL-SH-PO","PTO-SCALAR-HL-SH-PR","PTO-SCALAR-HL-SH-UPO","PTO-SCALAR-HL-SH-UPR","PTO-SCALAR-HL-SHI-PO","PTO-SCALAR-HL-SHI-PR","PTO-SCALAR-HL-SHI-U","PTO-SCALAR-HL-SHI-UPO","PTO-SCALAR-HL-SHI-UPR","PTO-SCALAR-HL-SHI","PTO-SCALAR-HL-SHIP-U","PTO-SCALAR-HL-SHIP","PTO-SCALAR-HL-SHP-U","PTO-SCALAR-HL-SHP","PTO-SCALAR-HL-SW-PCR","PTO-SCALAR-HL-SW-PO","PTO-SCALAR-HL-SW-PR","PTO-SCALAR-HL-SW-UPO","PTO-SCALAR-HL-SW-UPR","PTO-SCALAR-HL-SWI-PO","PTO-SCALAR-HL-SWI-PR","PTO-SCALAR-HL-SWI-U","PTO-SCALAR-HL-SWI-UPO","PTO-SCALAR-HL-SWI-UPR","PTO-SCALAR-HL-SWI","PTO-SCALAR-HL-SWIP-U","PTO-SCALAR-HL-SWIP","PTO-SCALAR-HL-SWP-U","PTO-SCALAR-HL-SWP","PTO-SCALAR-LB-PCR","PTO-SCALAR-LB","PTO-SCALAR-LBI","PTO-SCALAR-LBU-PCR","PTO-SCALAR-LBU","PTO-SCALAR-LBUI","PTO-SCALAR-LD-PCR","PTO-SCALAR-LD","PTO-SCALAR-LDI-U","PTO-SCALAR-LDI","PTO-SCALAR-LH-PCR","PTO-SCALAR-LH","PTO-SCALAR-LHI-U","PTO-SCALAR-LHI","PTO-SCALAR-LHU-PCR","PTO-SCALAR-LHU","PTO-SCALAR-LHUI-U","PTO-SCALAR-LHUI","PTO-SCALAR-LW-PCR","PTO-SCALAR-LW","PTO-SCALAR-LWI-U","PTO-SCALAR-LWI","PTO-SCALAR-LWU-PCR","PTO-SCALAR-LWU","PTO-SCALAR-LWUI-U","PTO-SCALAR-LWUI","PTO-SCALAR-PRF","PTO-SCALAR-PRFI-U","PTO-SCALAR-SB-PCR","PTO-SCALAR-SB","PTO-SCALAR-SBI","PTO-SCALAR-SD-PCR","PTO-SCALAR-SD-U","PTO-SCALAR-SD","PTO-SCALAR-SDI-U","PTO-SCALAR-SDI","PTO-SCALAR-SH-PCR","PTO-SCALAR-SH-U","PTO-SCALAR-SH","PTO-SCALAR-SHI-U","PTO-SCALAR-SHI","PTO-SCALAR-SW-PCR","PTO-SCALAR-SW-U","PTO-SCALAR-SW","PTO-SCALAR-SWI-U","PTO-SCALAR-SWI"]}
pure func ScalarDecodedAGUImmediate(
    instruction: bits(48), form: integer {0..PTO_SCALAR_FORM_COUNT-1}) => Word
begin
    if ScalarOperandPresent(form, ScalarField_simm5) then
        return ScalarDecodedWord(instruction, form, ScalarField_simm5);
    elsif ScalarOperandPresent(form, ScalarField_simm12) then
        return ScalarDecodedWord(instruction, form, ScalarField_simm12);
    elsif ScalarOperandPresent(form, ScalarField_simm17) then
        return ScalarDecodedWord(instruction, form, ScalarField_simm17);
    elsif ScalarOperandPresent(form, ScalarField_simm22) then
        return ScalarDecodedWord(instruction, form, ScalarField_simm22);
    else
        return ScalarDecodedWord(instruction, form, ScalarField_simm);
    end;
end;

readonly func ScalarDecodedAGUBase(
    instruction: bits(48), form: integer {0..PTO_SCALAR_FORM_COUNT-1},
    action: ScalarAGUAction, address_kind: ScalarAGUAddressKind) => Word
begin
    if address_kind == ScalarAGU_PCRelative then
        var aligned_tpc = ReadTPC();
        aligned_tpc[1:0] = Zeros{2};
        return aligned_tpc;
    elsif address_kind == ScalarAGU_Compressed then
        return ReadDecodedReg5(instruction, form, ScalarField_SrcL);
    elsif (action == ScalarAGU_Store || action == ScalarAGU_StorePair) &&
          address_kind == ScalarAGU_Immediate then
        return ReadDecodedReg5(instruction, form, ScalarField_SrcR);
    else
        return ReadDecodedReg5(instruction, form, ScalarField_SrcL);
    end;
end;

readonly func ScalarDecodedAGUOffset(
    instruction: bits(48), form: integer {0..PTO_SCALAR_FORM_COUNT-1},
    address_kind: ScalarAGUAddressKind) => Word
begin
    let scale = ScalarAGUOffsetScaleOfForm(form);
    if address_kind == ScalarAGU_Register then
        let unshifted = ModifyScalarOperand(
            ReadDecodedReg5(instruction, form, ScalarField_SrcR),
            ScalarDecodedAddressRightModifier(instruction, form), FALSE);
        let shift_amount = if ScalarOperandPresent(form, ScalarField_shamt) then
            ScalarDecodedUInt6(instruction, form, ScalarField_shamt)
            else scale;
        return LSL(unshifted, shift_amount);
    else
        return LSL(ScalarDecodedAGUImmediate(instruction, form), scale);
    end;
end;

func ExecuteDecodedAGUForm(instruction: bits(48),
                           form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    case ScalarOperationOfForm(form) of
        when ScalarOperation_LD =>
            ExecuteLD(instruction, form);
        when ScalarOperation_LBU =>
            ExecuteLBU(instruction, form);
        when ScalarOperation_HL_LDP =>
            ExecuteHLLDP(instruction, form);
        when ScalarOperation_HL_SHIP =>
            ExecuteHLSHIP(instruction, form);
        when ScalarOperation_HL_SW_UPO =>
            ExecuteHLSWUPO(instruction, form);
        when ScalarOperation_C_SWI =>
            ExecuteCSWI(instruction, form);
        when ScalarOperation_PRF =>
            ExecutePRF(instruction, form);
        when ScalarOperation_HL_PRFI_UA =>
            ExecuteHLPRFIUA(instruction, form);
        when ScalarOperation_C_LDI =>
            ExecuteCLDI(instruction, form);
        when ScalarOperation_C_LWI =>
            ExecuteCLWI(instruction, form);
        when ScalarOperation_C_SDI =>
            ExecuteCSDI(instruction, form);
        when ScalarOperation_HL_LB_PCR =>
            ExecuteHLLBPCR(instruction, form);
        when ScalarOperation_HL_LB_PO =>
            ExecuteHLLBPO(instruction, form);
        when ScalarOperation_HL_LB_PR =>
            ExecuteHLLBPR(instruction, form);
        when ScalarOperation_HL_LBI_PO =>
            ExecuteHLLBIPO(instruction, form);
        when ScalarOperation_HL_LBI_PR =>
            ExecuteHLLBIPR(instruction, form);
        when ScalarOperation_HL_LBI =>
            ExecuteHLLBI(instruction, form);
        when ScalarOperation_HL_LBIP =>
            ExecuteHLLBIP(instruction, form);
        when ScalarOperation_HL_LBP =>
            ExecuteHLLBP(instruction, form);
        when ScalarOperation_HL_LBU_PCR =>
            ExecuteHLLBUPCR(instruction, form);
        when ScalarOperation_HL_LBU_PO =>
            ExecuteHLLBUPO(instruction, form);
        when ScalarOperation_HL_LBU_PR =>
            ExecuteHLLBUPR(instruction, form);
        when ScalarOperation_HL_LBUI_PO =>
            ExecuteHLLBUIPO(instruction, form);
        when ScalarOperation_HL_LBUI_PR =>
            ExecuteHLLBUIPR(instruction, form);
        when ScalarOperation_HL_LBUI =>
            ExecuteHLLBUI(instruction, form);
        when ScalarOperation_HL_LBUIP =>
            ExecuteHLLBUIP(instruction, form);
        when ScalarOperation_HL_LBUP =>
            ExecuteHLLBUP(instruction, form);
        when ScalarOperation_HL_LD_PCR =>
            ExecuteHLLDPCR(instruction, form);
        when ScalarOperation_HL_LD_PO =>
            ExecuteHLLDPO(instruction, form);
        when ScalarOperation_HL_LD_PR =>
            ExecuteHLLDPR(instruction, form);
        when ScalarOperation_HL_LDI_PO =>
            ExecuteHLLDIPO(instruction, form);
        when ScalarOperation_HL_LDI_PR =>
            ExecuteHLLDIPR(instruction, form);
        when ScalarOperation_HL_LDI_U =>
            ExecuteHLLDIU(instruction, form);
        when ScalarOperation_HL_LDI_UPO =>
            ExecuteHLLDIUPO(instruction, form);
        when ScalarOperation_HL_LDI_UPR =>
            ExecuteHLLDIUPR(instruction, form);
        when ScalarOperation_HL_LDI =>
            ExecuteHLLDI(instruction, form);
        when ScalarOperation_HL_LDIP_U =>
            ExecuteHLLDIPU(instruction, form);
        when ScalarOperation_HL_LDIP =>
            ExecuteHLLDIP(instruction, form);
        when ScalarOperation_HL_LH_PCR =>
            ExecuteHLLHPCR(instruction, form);
        when ScalarOperation_HL_LH_PO =>
            ExecuteHLLHPO(instruction, form);
        when ScalarOperation_HL_LH_PR =>
            ExecuteHLLHPR(instruction, form);
        when ScalarOperation_HL_LHI_PO =>
            ExecuteHLLHIPO(instruction, form);
        when ScalarOperation_HL_LHI_PR =>
            ExecuteHLLHIPR(instruction, form);
        when ScalarOperation_HL_LHI_U =>
            ExecuteHLLHIU(instruction, form);
        when ScalarOperation_HL_LHI_UPO =>
            ExecuteHLLHIUPO(instruction, form);
        when ScalarOperation_HL_LHI_UPR =>
            ExecuteHLLHIUPR(instruction, form);
        when ScalarOperation_HL_LHI =>
            ExecuteHLLHI(instruction, form);
        when ScalarOperation_HL_LHIP_U =>
            ExecuteHLLHIPU(instruction, form);
        when ScalarOperation_HL_LHIP =>
            ExecuteHLLHIP(instruction, form);
        when ScalarOperation_HL_LHP =>
            ExecuteHLLHP(instruction, form);
        when ScalarOperation_HL_LHU_PCR =>
            ExecuteHLLHUPCR(instruction, form);
        when ScalarOperation_HL_LHU_PO =>
            ExecuteHLLHUPO(instruction, form);
        when ScalarOperation_HL_LHU_PR =>
            ExecuteHLLHUPR(instruction, form);
        when ScalarOperation_HL_LHUI_PO =>
            ExecuteHLLHUIPO(instruction, form);
        when ScalarOperation_HL_LHUI_PR =>
            ExecuteHLLHUIPR(instruction, form);
        when ScalarOperation_HL_LHUI_U =>
            ExecuteHLLHUIU(instruction, form);
        when ScalarOperation_HL_LHUI_UPO =>
            ExecuteHLLHUIUPO(instruction, form);
        when ScalarOperation_HL_LHUI_UPR =>
            ExecuteHLLHUIUPR(instruction, form);
        when ScalarOperation_HL_LHUI =>
            ExecuteHLLHUI(instruction, form);
        when ScalarOperation_HL_LHUIP_U =>
            ExecuteHLLHUIPU(instruction, form);
        when ScalarOperation_HL_LHUIP =>
            ExecuteHLLHUIP(instruction, form);
        when ScalarOperation_HL_LHUP =>
            ExecuteHLLHUP(instruction, form);
        when ScalarOperation_HL_LW_PCR =>
            ExecuteHLLWPCR(instruction, form);
        when ScalarOperation_HL_LW_PO =>
            ExecuteHLLWPO(instruction, form);
        when ScalarOperation_HL_LW_PR =>
            ExecuteHLLWPR(instruction, form);
        when ScalarOperation_HL_LWI_PO =>
            ExecuteHLLWIPO(instruction, form);
        when ScalarOperation_HL_LWI_PR =>
            ExecuteHLLWIPR(instruction, form);
        when ScalarOperation_HL_LWI_U =>
            ExecuteHLLWIU(instruction, form);
        when ScalarOperation_HL_LWI_UPO =>
            ExecuteHLLWIUPO(instruction, form);
        when ScalarOperation_HL_LWI_UPR =>
            ExecuteHLLWIUPR(instruction, form);
        when ScalarOperation_HL_LWI =>
            ExecuteHLLWI(instruction, form);
        when ScalarOperation_HL_LWIP_U =>
            ExecuteHLLWIPU(instruction, form);
        when ScalarOperation_HL_LWIP =>
            ExecuteHLLWIP(instruction, form);
        when ScalarOperation_HL_LWP =>
            ExecuteHLLWP(instruction, form);
        when ScalarOperation_HL_LWU_PCR =>
            ExecuteHLLWUPCR(instruction, form);
        when ScalarOperation_HL_LWU_PO =>
            ExecuteHLLWUPO(instruction, form);
        when ScalarOperation_HL_LWU_PR =>
            ExecuteHLLWUPR(instruction, form);
        when ScalarOperation_HL_LWUI_PO =>
            ExecuteHLLWUIPO(instruction, form);
        when ScalarOperation_HL_LWUI_PR =>
            ExecuteHLLWUIPR(instruction, form);
        when ScalarOperation_HL_LWUI_U =>
            ExecuteHLLWUIU(instruction, form);
        when ScalarOperation_HL_LWUI_UPO =>
            ExecuteHLLWUIUPO(instruction, form);
        when ScalarOperation_HL_LWUI_UPR =>
            ExecuteHLLWUIUPR(instruction, form);
        when ScalarOperation_HL_LWUI =>
            ExecuteHLLWUI(instruction, form);
        when ScalarOperation_HL_LWUIP_U =>
            ExecuteHLLWUIPU(instruction, form);
        when ScalarOperation_HL_LWUIP =>
            ExecuteHLLWUIP(instruction, form);
        when ScalarOperation_HL_LWUP =>
            ExecuteHLLWUP(instruction, form);
        when ScalarOperation_HL_PRF_A =>
            ExecuteHLPRFA(instruction, form);
        when ScalarOperation_HL_PRF =>
            ExecuteHLPRF(instruction, form);
        when ScalarOperation_HL_PRFI_U =>
            ExecuteHLPRFIU(instruction, form);
        when ScalarOperation_HL_SB_PCR =>
            ExecuteHLSBPCR(instruction, form);
        when ScalarOperation_HL_SB_PO =>
            ExecuteHLSBPO(instruction, form);
        when ScalarOperation_HL_SB_PR =>
            ExecuteHLSBPR(instruction, form);
        when ScalarOperation_HL_SBI_PO =>
            ExecuteHLSBIPO(instruction, form);
        when ScalarOperation_HL_SBI_PR =>
            ExecuteHLSBIPR(instruction, form);
        when ScalarOperation_HL_SBI =>
            ExecuteHLSBI(instruction, form);
        when ScalarOperation_HL_SBIP =>
            ExecuteHLSBIP(instruction, form);
        when ScalarOperation_HL_SBP =>
            ExecuteHLSBP(instruction, form);
        when ScalarOperation_HL_SD_PCR =>
            ExecuteHLSDPCR(instruction, form);
        when ScalarOperation_HL_SD_PO =>
            ExecuteHLSDPO(instruction, form);
        when ScalarOperation_HL_SD_PR =>
            ExecuteHLSDPR(instruction, form);
        when ScalarOperation_HL_SD_UPO =>
            ExecuteHLSDUPO(instruction, form);
        when ScalarOperation_HL_SD_UPR =>
            ExecuteHLSDUPR(instruction, form);
        when ScalarOperation_HL_SDI_PO =>
            ExecuteHLSDIPO(instruction, form);
        when ScalarOperation_HL_SDI_PR =>
            ExecuteHLSDIPR(instruction, form);
        when ScalarOperation_HL_SDI_U =>
            ExecuteHLSDIU(instruction, form);
        when ScalarOperation_HL_SDI_UPO =>
            ExecuteHLSDIUPO(instruction, form);
        when ScalarOperation_HL_SDI_UPR =>
            ExecuteHLSDIUPR(instruction, form);
        when ScalarOperation_HL_SDI =>
            ExecuteHLSDI(instruction, form);
        when ScalarOperation_HL_SDIP_U =>
            ExecuteHLSDIPU(instruction, form);
        when ScalarOperation_HL_SDIP =>
            ExecuteHLSDIP(instruction, form);
        when ScalarOperation_HL_SDP_U =>
            ExecuteHLSDPU(instruction, form);
        when ScalarOperation_HL_SDP =>
            ExecuteHLSDP(instruction, form);
        when ScalarOperation_HL_SH_PCR =>
            ExecuteHLSHPCR(instruction, form);
        when ScalarOperation_HL_SH_PO =>
            ExecuteHLSHPO(instruction, form);
        when ScalarOperation_HL_SH_PR =>
            ExecuteHLSHPR(instruction, form);
        when ScalarOperation_HL_SH_UPO =>
            ExecuteHLSHUPO(instruction, form);
        when ScalarOperation_HL_SH_UPR =>
            ExecuteHLSHUPR(instruction, form);
        when ScalarOperation_HL_SHI_PO =>
            ExecuteHLSHIPO(instruction, form);
        when ScalarOperation_HL_SHI_PR =>
            ExecuteHLSHIPR(instruction, form);
        when ScalarOperation_HL_SHI_U =>
            ExecuteHLSHIU(instruction, form);
        when ScalarOperation_HL_SHI_UPO =>
            ExecuteHLSHIUPO(instruction, form);
        when ScalarOperation_HL_SHI_UPR =>
            ExecuteHLSHIUPR(instruction, form);
        when ScalarOperation_HL_SHI =>
            ExecuteHLSHI(instruction, form);
        when ScalarOperation_HL_SHIP_U =>
            ExecuteHLSHIPU(instruction, form);
        when ScalarOperation_HL_SHP_U =>
            ExecuteHLSHPU(instruction, form);
        when ScalarOperation_HL_SHP =>
            ExecuteHLSHP(instruction, form);
        when ScalarOperation_HL_SW_PCR =>
            ExecuteHLSWPCR(instruction, form);
        when ScalarOperation_HL_SW_PO =>
            ExecuteHLSWPO(instruction, form);
        when ScalarOperation_HL_SW_PR =>
            ExecuteHLSWPR(instruction, form);
        when ScalarOperation_HL_SW_UPR =>
            ExecuteHLSWUPR(instruction, form);
        when ScalarOperation_HL_SWI_PO =>
            ExecuteHLSWIPO(instruction, form);
        when ScalarOperation_HL_SWI_PR =>
            ExecuteHLSWIPR(instruction, form);
        when ScalarOperation_HL_SWI_U =>
            ExecuteHLSWIU(instruction, form);
        when ScalarOperation_HL_SWI_UPO =>
            ExecuteHLSWIUPO(instruction, form);
        when ScalarOperation_HL_SWI_UPR =>
            ExecuteHLSWIUPR(instruction, form);
        when ScalarOperation_HL_SWI =>
            ExecuteHLSWI(instruction, form);
        when ScalarOperation_HL_SWIP_U =>
            ExecuteHLSWIPU(instruction, form);
        when ScalarOperation_HL_SWIP =>
            ExecuteHLSWIP(instruction, form);
        when ScalarOperation_HL_SWP_U =>
            ExecuteHLSWPU(instruction, form);
        when ScalarOperation_HL_SWP =>
            ExecuteHLSWP(instruction, form);
        when ScalarOperation_LB_PCR =>
            ExecuteLBPCR(instruction, form);
        when ScalarOperation_LB =>
            ExecuteLB(instruction, form);
        when ScalarOperation_LBI =>
            ExecuteLBI(instruction, form);
        when ScalarOperation_LBU_PCR =>
            ExecuteLBUPCR(instruction, form);
        when ScalarOperation_LBUI =>
            ExecuteLBUI(instruction, form);
        when ScalarOperation_LD_PCR =>
            ExecuteLDPCR(instruction, form);
        when ScalarOperation_LDI_U =>
            ExecuteLDIU(instruction, form);
        when ScalarOperation_LDI =>
            ExecuteLDI(instruction, form);
        when ScalarOperation_LH_PCR =>
            ExecuteLHPCR(instruction, form);
        when ScalarOperation_LH =>
            ExecuteLH(instruction, form);
        when ScalarOperation_LHI_U =>
            ExecuteLHIU(instruction, form);
        when ScalarOperation_LHI =>
            ExecuteLHI(instruction, form);
        when ScalarOperation_LHU_PCR =>
            ExecuteLHUPCR(instruction, form);
        when ScalarOperation_LHU =>
            ExecuteLHU(instruction, form);
        when ScalarOperation_LHUI_U =>
            ExecuteLHUIU(instruction, form);
        when ScalarOperation_LHUI =>
            ExecuteLHUI(instruction, form);
        when ScalarOperation_LW_PCR =>
            ExecuteLWPCR(instruction, form);
        when ScalarOperation_LW =>
            ExecuteLW(instruction, form);
        when ScalarOperation_LWI_U =>
            ExecuteLWIU(instruction, form);
        when ScalarOperation_LWI =>
            ExecuteLWI(instruction, form);
        when ScalarOperation_LWU_PCR =>
            ExecuteLWUPCR(instruction, form);
        when ScalarOperation_LWU =>
            ExecuteLWU(instruction, form);
        when ScalarOperation_LWUI_U =>
            ExecuteLWUIU(instruction, form);
        when ScalarOperation_LWUI =>
            ExecuteLWUI(instruction, form);
        when ScalarOperation_PRFI_U =>
            ExecutePRFIU(instruction, form);
        when ScalarOperation_SB_PCR =>
            ExecuteSBPCR(instruction, form);
        when ScalarOperation_SB =>
            ExecuteSB(instruction, form);
        when ScalarOperation_SBI =>
            ExecuteSBI(instruction, form);
        when ScalarOperation_SD_PCR =>
            ExecuteSDPCR(instruction, form);
        when ScalarOperation_SD_U =>
            ExecuteSDU(instruction, form);
        when ScalarOperation_SD =>
            ExecuteSD(instruction, form);
        when ScalarOperation_SDI_U =>
            ExecuteSDIU(instruction, form);
        when ScalarOperation_SDI =>
            ExecuteSDI(instruction, form);
        when ScalarOperation_SH_PCR =>
            ExecuteSHPCR(instruction, form);
        when ScalarOperation_SH_U =>
            ExecuteSHU(instruction, form);
        when ScalarOperation_SH =>
            ExecuteSH(instruction, form);
        when ScalarOperation_SHI_U =>
            ExecuteSHIU(instruction, form);
        when ScalarOperation_SHI =>
            ExecuteSHI(instruction, form);
        when ScalarOperation_SW_PCR =>
            ExecuteSWPCR(instruction, form);
        when ScalarOperation_SW_U =>
            ExecuteSWU(instruction, form);
        when ScalarOperation_SW =>
            ExecuteSW(instruction, form);
        when ScalarOperation_SWI_U =>
            ExecuteSWIU(instruction, form);
        when ScalarOperation_SWI =>
            ExecuteSWI(instruction, form);
        otherwise => unreachable;
    end;
end;
