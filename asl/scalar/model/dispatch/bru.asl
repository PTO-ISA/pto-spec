// PTO-UNIT: {"id":"PTO-SCALAR-MODEL-DISPATCH-BRU","surface":"scalar","classification":["model","dispatch","bru"],"depends_on":["PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-BRU-SEMANTICS","PTO-SCALAR-ADDTPC","PTO-SCALAR-C-CMP-EQI","PTO-SCALAR-C-CMP-NEI","PTO-SCALAR-C-SETC-EQ","PTO-SCALAR-C-SETC-NE","PTO-SCALAR-CMP-AND","PTO-SCALAR-CMP-ANDI","PTO-SCALAR-CMP-EQ","PTO-SCALAR-CMP-EQI","PTO-SCALAR-CMP-GE","PTO-SCALAR-CMP-GEI","PTO-SCALAR-CMP-GEU","PTO-SCALAR-CMP-GEUI","PTO-SCALAR-CMP-LT","PTO-SCALAR-CMP-LTI","PTO-SCALAR-CMP-LTU","PTO-SCALAR-CMP-LTUI","PTO-SCALAR-CMP-NE","PTO-SCALAR-CMP-NEI","PTO-SCALAR-CMP-OR","PTO-SCALAR-CMP-ORI","PTO-SCALAR-HL-ADDTPC","PTO-SCALAR-HL-CMP-ANDI","PTO-SCALAR-HL-CMP-EQI","PTO-SCALAR-HL-CMP-GEI","PTO-SCALAR-HL-CMP-GEUI","PTO-SCALAR-HL-CMP-LTI","PTO-SCALAR-HL-CMP-LTUI","PTO-SCALAR-HL-CMP-NEI","PTO-SCALAR-HL-CMP-ORI","PTO-SCALAR-HL-SETC-ANDI","PTO-SCALAR-HL-SETC-EQI","PTO-SCALAR-HL-SETC-GEI","PTO-SCALAR-HL-SETC-GEUI","PTO-SCALAR-HL-SETC-LTI","PTO-SCALAR-HL-SETC-LTUI","PTO-SCALAR-HL-SETC-NEI","PTO-SCALAR-HL-SETC-ORI","PTO-SCALAR-HL-SETRET","PTO-SCALAR-J","PTO-SCALAR-JR","PTO-SCALAR-SETC-AND","PTO-SCALAR-SETC-ANDI","PTO-SCALAR-SETC-EQ","PTO-SCALAR-SETC-EQI","PTO-SCALAR-SETC-GE","PTO-SCALAR-SETC-GEI","PTO-SCALAR-SETC-GEU","PTO-SCALAR-SETC-GEUI","PTO-SCALAR-SETC-LT","PTO-SCALAR-SETC-LTI","PTO-SCALAR-SETC-LTU","PTO-SCALAR-SETC-LTUI","PTO-SCALAR-SETC-NE","PTO-SCALAR-SETC-NEI","PTO-SCALAR-SETC-OR","PTO-SCALAR-SETC-ORI","PTO-SCALAR-SETRET"]}

func ExecuteDecodedBRUForm(instruction: bits(48),
                           form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let operation = ScalarOperationOfForm(form);
    case operation of
        when ScalarOperation_CMP_EQ =>
            ExecuteCMPEQ(instruction, form);
        when ScalarOperation_CMP_NE =>
            ExecuteCMPNE(instruction, form);
        when ScalarOperation_CMP_LT =>
            ExecuteCMPLT(instruction, form);
        when ScalarOperation_CMP_GE =>
            ExecuteCMPGE(instruction, form);
        when ScalarOperation_CMP_LTU =>
            ExecuteCMPLTU(instruction, form);
        when ScalarOperation_CMP_GEU =>
            ExecuteCMPGEU(instruction, form);
        when ScalarOperation_CMP_EQI =>
            ExecuteCMPEQI(instruction, form);
        when ScalarOperation_CMP_NEI =>
            ExecuteCMPNEI(instruction, form);
        when ScalarOperation_CMP_LTI =>
            ExecuteCMPLTI(instruction, form);
        when ScalarOperation_CMP_GEI =>
            ExecuteCMPGEI(instruction, form);
        when ScalarOperation_CMP_LTUI =>
            ExecuteCMPLTUI(instruction, form);
        when ScalarOperation_CMP_GEUI =>
            ExecuteCMPGEUI(instruction, form);
        when ScalarOperation_HL_CMP_EQI =>
            ExecuteHLCMPEQI(instruction, form);
        when ScalarOperation_HL_CMP_NEI =>
            ExecuteHLCMPNEI(instruction, form);
        when ScalarOperation_HL_CMP_LTI =>
            ExecuteHLCMPLTI(instruction, form);
        when ScalarOperation_HL_CMP_GEI =>
            ExecuteHLCMPGEI(instruction, form);
        when ScalarOperation_HL_CMP_LTUI =>
            ExecuteHLCMPLTUI(instruction, form);
        when ScalarOperation_HL_CMP_GEUI =>
            ExecuteHLCMPGEUI(instruction, form);
        when ScalarOperation_CMP_AND =>
            ExecuteCMPAND(instruction, form);
        when ScalarOperation_CMP_OR =>
            ExecuteCMPOR(instruction, form);
        when ScalarOperation_CMP_ANDI =>
            ExecuteCMPANDI(instruction, form);
        when ScalarOperation_CMP_ORI =>
            ExecuteCMPORI(instruction, form);
        when ScalarOperation_HL_CMP_ANDI =>
            ExecuteHLCMPANDI(instruction, form);
        when ScalarOperation_HL_CMP_ORI =>
            ExecuteHLCMPORI(instruction, form);
        when ScalarOperation_C_CMP_EQI =>
            ExecuteCCMPEQI(instruction, form);
        when ScalarOperation_C_CMP_NEI =>
            ExecuteCCMPNEI(instruction, form);
        when ScalarOperation_SETC_EQ =>
            ExecuteSETCEQ(instruction, form);
        when ScalarOperation_SETC_NE =>
            ExecuteSETCNE(instruction, form);
        when ScalarOperation_SETC_LT =>
            ExecuteSETCLT(instruction, form);
        when ScalarOperation_SETC_GE =>
            ExecuteSETCGE(instruction, form);
        when ScalarOperation_SETC_LTU =>
            ExecuteSETCLTU(instruction, form);
        when ScalarOperation_SETC_GEU =>
            ExecuteSETCGEU(instruction, form);
        when ScalarOperation_SETC_EQI =>
            ExecuteSETCEQI(instruction, form);
        when ScalarOperation_SETC_NEI =>
            ExecuteSETCNEI(instruction, form);
        when ScalarOperation_SETC_LTI =>
            ExecuteSETCLTI(instruction, form);
        when ScalarOperation_SETC_GEI =>
            ExecuteSETCGEI(instruction, form);
        when ScalarOperation_SETC_LTUI =>
            ExecuteSETCLTUI(instruction, form);
        when ScalarOperation_SETC_GEUI =>
            ExecuteSETCGEUI(instruction, form);
        when ScalarOperation_HL_SETC_EQI =>
            ExecuteHLSETCEQI(instruction, form);
        when ScalarOperation_HL_SETC_NEI =>
            ExecuteHLSETCNEI(instruction, form);
        when ScalarOperation_HL_SETC_LTI =>
            ExecuteHLSETCLTI(instruction, form);
        when ScalarOperation_HL_SETC_GEI =>
            ExecuteHLSETCGEI(instruction, form);
        when ScalarOperation_HL_SETC_LTUI =>
            ExecuteHLSETCLTUI(instruction, form);
        when ScalarOperation_HL_SETC_GEUI =>
            ExecuteHLSETCGEUI(instruction, form);
        when ScalarOperation_SETC_AND =>
            ExecuteSETCAND(instruction, form);
        when ScalarOperation_SETC_OR =>
            ExecuteSETCOR(instruction, form);
        when ScalarOperation_SETC_ANDI =>
            ExecuteSETCANDI(instruction, form);
        when ScalarOperation_SETC_ORI =>
            ExecuteSETCORI(instruction, form);
        when ScalarOperation_HL_SETC_ANDI =>
            ExecuteHLSETCANDI(instruction, form);
        when ScalarOperation_HL_SETC_ORI =>
            ExecuteHLSETCORI(instruction, form);
        when ScalarOperation_C_SETC_EQ =>
            ExecuteCSETCEQ(instruction, form);
        when ScalarOperation_C_SETC_NE =>
            ExecuteCSETCNE(instruction, form);
        when ScalarOperation_J =>
            ExecuteJ(instruction, form);
        when ScalarOperation_JR =>
            ExecuteJR(instruction, form);
        when ScalarOperation_ADDTPC =>
            ExecuteADDTPC(instruction, form);
        when ScalarOperation_HL_ADDTPC =>
            ExecuteHLADDTPC(instruction, form);
        when ScalarOperation_SETRET =>
            ExecuteSETRET(instruction, form);
        when ScalarOperation_HL_SETRET =>
            ExecuteHLSETRET(instruction, form);
        otherwise => unreachable;
    end;
end;
