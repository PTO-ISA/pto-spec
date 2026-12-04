// PTO-UNIT: {"id":"PTO-SCALAR-MODEL-DISPATCH-SYS","surface":"scalar","classification":["model","dispatch","sys"],"depends_on":["PTO-ARCH-STATE-CORE-SYNCHRONIZATION","PTO-SCALAR-ACRC","PTO-SCALAR-ACRE","PTO-SCALAR-ASSERT","PTO-SCALAR-BC-IALL","PTO-SCALAR-BC-IVA","PTO-SCALAR-BSE","PTO-SCALAR-BWE","PTO-SCALAR-BWI","PTO-SCALAR-BWT","PTO-SCALAR-C-EBREAK","PTO-SCALAR-C-SSRGET","PTO-SCALAR-DC-CISW","PTO-SCALAR-DC-CIVA","PTO-SCALAR-DC-CSW","PTO-SCALAR-DC-CVA","PTO-SCALAR-DC-IALL","PTO-SCALAR-DC-ISW","PTO-SCALAR-DC-IVA","PTO-SCALAR-DC-ZVA","PTO-SCALAR-EBREAK","PTO-SCALAR-FENCE-D","PTO-SCALAR-FENCE-I","PTO-SCALAR-HL-SSRGET","PTO-SCALAR-HL-SSRSET","PTO-SCALAR-IC-IALL","PTO-SCALAR-IC-IVA","PTO-SCALAR-LSRGET","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-SYS-REGISTERS","PTO-SCALAR-SETC-TGT","PTO-SCALAR-SSRGET","PTO-SCALAR-SSRSET","PTO-SCALAR-SSRSWAP","PTO-SCALAR-SYNC-CORE","PTO-SCALAR-TLB-IA","PTO-SCALAR-TLB-IALL","PTO-SCALAR-TLB-IAV","PTO-SCALAR-TLB-IV","PTO-ARCH-STATE-MESSAGE-BUFFER","PTO-ARCH-STATE-HSCB-DISPATCH","PTO-ARCH-STATE-MESSAGE-BUFFER-SEND"]}
func ExecuteDecodedSYSForm(instruction: bits(48),
                           form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let operation = ScalarOperationOfForm(form);
    case operation of
        when ScalarOperation_ACRC =>
            ExecuteACRC(instruction, form);
        when ScalarOperation_ACRE =>
            ExecuteACRE(instruction, form);
        when ScalarOperation_ASSERT =>
            ExecuteASSERT(instruction, form);
        when ScalarOperation_BC_IALL =>
            ExecuteBCIALL(instruction, form);
        when ScalarOperation_BC_IVA =>
            ExecuteBCIVA(instruction, form);
        when ScalarOperation_BSE =>
            ExecuteBSE(instruction, form);
        when ScalarOperation_BWE =>
            ExecuteBWE(instruction, form);
        when ScalarOperation_BWI =>
            ExecuteBWI(instruction, form);
        when ScalarOperation_BWT =>
            ExecuteBWT(instruction, form);
        when ScalarOperation_C_EBREAK =>
            ExecuteCEBREAK(instruction, form);
        when ScalarOperation_C_SSRGET =>
            ExecuteCSSRGET(instruction, form);
        when ScalarOperation_DC_CISW =>
            ExecuteDCCISW(instruction, form);
        when ScalarOperation_DC_CIVA =>
            ExecuteDCCIVA(instruction, form);
        when ScalarOperation_DC_CSW =>
            ExecuteDCCSW(instruction, form);
        when ScalarOperation_DC_CVA =>
            ExecuteDCCVA(instruction, form);
        when ScalarOperation_DC_IALL =>
            ExecuteDCIALL(instruction, form);
        when ScalarOperation_DC_ISW =>
            ExecuteDCISW(instruction, form);
        when ScalarOperation_DC_IVA =>
            ExecuteDCIVA(instruction, form);
        when ScalarOperation_DC_ZVA =>
            ExecuteDCZVA(instruction, form);
        when ScalarOperation_EBREAK =>
            ExecuteEBREAK(instruction, form);
        when ScalarOperation_FENCE_D =>
            ExecuteFENCED(instruction, form);
        when ScalarOperation_FENCE_I =>
            ExecuteFENCEI(instruction, form);
        when ScalarOperation_HL_SSRGET =>
            ExecuteHLSSRGET(instruction, form);
        when ScalarOperation_HL_SSRSET =>
            ExecuteHLSSRSET(instruction, form);
        when ScalarOperation_IC_IALL =>
            ExecuteICIALL(instruction, form);
        when ScalarOperation_IC_IVA =>
            ExecuteICIVA(instruction, form);
        when ScalarOperation_LSRGET =>
            ExecuteLSRGET(instruction, form);
        when ScalarOperation_SETC_TGT =>
            ExecuteSETCTGT(instruction, form);
        when ScalarOperation_SSRGET =>
            ExecuteSSRGET(instruction, form);
        when ScalarOperation_SSRSET =>
            ExecuteSSRSET(instruction, form);
        when ScalarOperation_SSRSWAP =>
            ExecuteSSRSWAP(instruction, form);
        when ScalarOperation_SYNC_CORE =>
            ExecuteSyncCore();
        when ScalarOperation_TLB_IA =>
            ExecuteTLBIA(instruction, form);
        when ScalarOperation_TLB_IALL =>
            ExecuteTLBIALL(instruction, form);
        when ScalarOperation_TLB_IAV =>
            ExecuteTLBIAV(instruction, form);
        when ScalarOperation_TLB_IV =>
            ExecuteTLBIV(instruction, form);
        otherwise => unreachable;
    end;
end;
