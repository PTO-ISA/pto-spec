// PTO-UNIT: {"id":"PTO-SCALAR-MODEL-DISPATCH-AMO","surface":"scalar","classification":["model","dispatch","amo"],"depends_on":["PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-AMO-SEMANTICS","PTO-SCALAR-CASB","PTO-SCALAR-CASD","PTO-SCALAR-CASH","PTO-SCALAR-CASW","PTO-SCALAR-DMA","PTO-SCALAR-HL-CASB","PTO-SCALAR-HL-CASD","PTO-SCALAR-HL-CASH","PTO-SCALAR-HL-CASW","PTO-SCALAR-LD-ADD","PTO-SCALAR-LD-AND","PTO-SCALAR-LD-OR","PTO-SCALAR-LD-SMAX","PTO-SCALAR-LD-SMIN","PTO-SCALAR-LD-UMAX","PTO-SCALAR-LD-UMIN","PTO-SCALAR-LD-XOR","PTO-SCALAR-LR-B","PTO-SCALAR-LR-D","PTO-SCALAR-LR-H","PTO-SCALAR-LR-W","PTO-SCALAR-LW-ADD","PTO-SCALAR-LW-AND","PTO-SCALAR-LW-OR","PTO-SCALAR-LW-SMAX","PTO-SCALAR-LW-SMIN","PTO-SCALAR-LW-UMAX","PTO-SCALAR-LW-UMIN","PTO-SCALAR-LW-XOR","PTO-SCALAR-SC-B","PTO-SCALAR-SC-D","PTO-SCALAR-SC-H","PTO-SCALAR-SC-W","PTO-SCALAR-SD-ADD","PTO-SCALAR-SD-AND","PTO-SCALAR-SD-OR","PTO-SCALAR-SD-SMAX","PTO-SCALAR-SD-SMIN","PTO-SCALAR-SD-UMAX","PTO-SCALAR-SD-UMIN","PTO-SCALAR-SD-XOR","PTO-SCALAR-SW-ADD","PTO-SCALAR-SW-AND","PTO-SCALAR-SW-OR","PTO-SCALAR-SW-SMAX","PTO-SCALAR-SW-SMIN","PTO-SCALAR-SW-UMAX","PTO-SCALAR-SW-UMIN","PTO-SCALAR-SW-XOR","PTO-SCALAR-SWAPB","PTO-SCALAR-SWAPD","PTO-SCALAR-SWAPH","PTO-SCALAR-SWAPW","PTO-SCALAR-SW-SUB","PTO-SCALAR-SD-SUB","PTO-SCALAR-SB-ADD","PTO-SCALAR-SB-SUB","PTO-SCALAR-SH-ADD","PTO-SCALAR-SH-SUB"]}

func ExecuteDecodedAMOForm(instruction: bits(48),
                           form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let operation = ScalarOperationOfForm(form);
    case operation of
        when ScalarOperation_DMA =>
            ExecuteDMA(instruction, form);
        when ScalarOperation_LR_B =>
            ExecuteLRB(instruction, form);
        when ScalarOperation_LR_H =>
            ExecuteLRH(instruction, form);
        when ScalarOperation_LR_W =>
            ExecuteLRW(instruction, form);
        when ScalarOperation_LR_D =>
            ExecuteLRD(instruction, form);
        when ScalarOperation_SC_B =>
            ExecuteSCB(instruction, form);
        when ScalarOperation_SC_H =>
            ExecuteSCH(instruction, form);
        when ScalarOperation_SC_W =>
            ExecuteSCW(instruction, form);
        when ScalarOperation_SC_D =>
            ExecuteSCD(instruction, form);
        when ScalarOperation_SWAPB =>
            ExecuteSWAPB(instruction, form);
        when ScalarOperation_SWAPH =>
            ExecuteSWAPH(instruction, form);
        when ScalarOperation_SWAPW =>
            ExecuteSWAPW(instruction, form);
        when ScalarOperation_SWAPD =>
            ExecuteSWAPD(instruction, form);
        when ScalarOperation_CASB =>
            ExecuteCASB(instruction, form);
        when ScalarOperation_HL_CASB =>
            ExecuteHLCASB(instruction, form);
        when ScalarOperation_CASH =>
            ExecuteCASH(instruction, form);
        when ScalarOperation_HL_CASH =>
            ExecuteHLCASH(instruction, form);
        when ScalarOperation_CASW =>
            ExecuteCASW(instruction, form);
        when ScalarOperation_HL_CASW =>
            ExecuteHLCASW(instruction, form);
        when ScalarOperation_CASD =>
            ExecuteCASD(instruction, form);
        when ScalarOperation_HL_CASD =>
            ExecuteHLCASD(instruction, form);
        when ScalarOperation_LW_ADD =>
            ExecuteLWADD(instruction, form);
        when ScalarOperation_LW_AND =>
            ExecuteLWAND(instruction, form);
        when ScalarOperation_LW_OR =>
            ExecuteLWOR(instruction, form);
        when ScalarOperation_LW_XOR =>
            ExecuteLWXOR(instruction, form);
        when ScalarOperation_LW_SMIN =>
            ExecuteLWSMIN(instruction, form);
        when ScalarOperation_LW_SMAX =>
            ExecuteLWSMAX(instruction, form);
        when ScalarOperation_LW_UMIN =>
            ExecuteLWUMIN(instruction, form);
        when ScalarOperation_LW_UMAX =>
            ExecuteLWUMAX(instruction, form);
        when ScalarOperation_LD_ADD =>
            ExecuteLDADD(instruction, form);
        when ScalarOperation_LD_AND =>
            ExecuteLDAND(instruction, form);
        when ScalarOperation_LD_OR =>
            ExecuteLDOR(instruction, form);
        when ScalarOperation_LD_XOR =>
            ExecuteLDXOR(instruction, form);
        when ScalarOperation_LD_SMIN =>
            ExecuteLDSMIN(instruction, form);
        when ScalarOperation_LD_SMAX =>
            ExecuteLDSMAX(instruction, form);
        when ScalarOperation_LD_UMIN =>
            ExecuteLDUMIN(instruction, form);
        when ScalarOperation_LD_UMAX =>
            ExecuteLDUMAX(instruction, form);
        when ScalarOperation_SB_ADD =>
            ExecuteSBADD(instruction, form);
        when ScalarOperation_SB_SUB =>
            ExecuteSBSUB(instruction, form);
        when ScalarOperation_SH_ADD =>
            ExecuteSHADD(instruction, form);
        when ScalarOperation_SH_SUB =>
            ExecuteSHSUB(instruction, form);
        when ScalarOperation_SW_ADD =>
            ExecuteSWADD(instruction, form);
        when ScalarOperation_SW_SUB =>
            ExecuteSWSUB(instruction, form);
        when ScalarOperation_SW_AND =>
            ExecuteSWAND(instruction, form);
        when ScalarOperation_SW_OR =>
            ExecuteSWOR(instruction, form);
        when ScalarOperation_SW_XOR =>
            ExecuteSWXOR(instruction, form);
        when ScalarOperation_SW_SMIN =>
            ExecuteSWSMIN(instruction, form);
        when ScalarOperation_SW_SMAX =>
            ExecuteSWSMAX(instruction, form);
        when ScalarOperation_SW_UMIN =>
            ExecuteSWUMIN(instruction, form);
        when ScalarOperation_SW_UMAX =>
            ExecuteSWUMAX(instruction, form);
        when ScalarOperation_SD_ADD =>
            ExecuteSDADD(instruction, form);
        when ScalarOperation_SD_SUB =>
            ExecuteSDSUB(instruction, form);
        when ScalarOperation_SD_AND =>
            ExecuteSDAND(instruction, form);
        when ScalarOperation_SD_OR =>
            ExecuteSDOR(instruction, form);
        when ScalarOperation_SD_XOR =>
            ExecuteSDXOR(instruction, form);
        when ScalarOperation_SD_SMIN =>
            ExecuteSDSMIN(instruction, form);
        when ScalarOperation_SD_SMAX =>
            ExecuteSDSMAX(instruction, form);
        when ScalarOperation_SD_UMIN =>
            ExecuteSDUMIN(instruction, form);
        when ScalarOperation_SD_UMAX =>
            ExecuteSDUMAX(instruction, form);
        otherwise => unreachable;
    end;
end;
