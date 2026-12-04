// PTO-UNIT: {"id":"PTO-SCALAR-MODEL-DISPATCH-FSU","surface":"scalar","classification":["model","dispatch","fsu"],"depends_on":["PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-FSU-SCALAR-FP","PTO-SCALAR-FABS","PTO-SCALAR-FADD","PTO-SCALAR-FCVT","PTO-SCALAR-FCVTA","PTO-SCALAR-FCVTM","PTO-SCALAR-FCVTN","PTO-SCALAR-FCVTP","PTO-SCALAR-FCVTZ","PTO-SCALAR-FDIV","PTO-SCALAR-FEQ","PTO-SCALAR-FEQS","PTO-SCALAR-FEXP","PTO-SCALAR-FGE","PTO-SCALAR-FGES","PTO-SCALAR-FLT","PTO-SCALAR-FLTS","PTO-SCALAR-FMADD","PTO-SCALAR-FMAX","PTO-SCALAR-FMIN","PTO-SCALAR-FMSUB","PTO-SCALAR-FMUL","PTO-SCALAR-FNE","PTO-SCALAR-FNES","PTO-SCALAR-FNMADD","PTO-SCALAR-FNMSUB","PTO-SCALAR-FRECIP","PTO-SCALAR-FSQRT","PTO-SCALAR-FSUB","PTO-SCALAR-SCVTF","PTO-SCALAR-UCVTF"]}

func ExecuteDecodedFSUForm(instruction: bits(48),
                           form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let operation = ScalarOperationOfForm(form);
    case operation of
        when ScalarOperation_FABS =>
            ExecuteFABS(instruction, form);
        when ScalarOperation_FADD =>
            ExecuteFADD(instruction, form);
        when ScalarOperation_FCVT =>
            ExecuteFCVT(instruction, form);
        when ScalarOperation_FCVTA =>
            ExecuteFCVTA(instruction, form);
        when ScalarOperation_FCVTM =>
            ExecuteFCVTM(instruction, form);
        when ScalarOperation_FCVTN =>
            ExecuteFCVTN(instruction, form);
        when ScalarOperation_FCVTP =>
            ExecuteFCVTP(instruction, form);
        when ScalarOperation_FCVTZ =>
            ExecuteFCVTZ(instruction, form);
        when ScalarOperation_FDIV =>
            ExecuteFDIV(instruction, form);
        when ScalarOperation_FEQ =>
            ExecuteFEQ(instruction, form);
        when ScalarOperation_FEQS =>
            ExecuteFEQS(instruction, form);
        when ScalarOperation_FEXP =>
            ExecuteFEXP(instruction, form);
        when ScalarOperation_FGE =>
            ExecuteFGE(instruction, form);
        when ScalarOperation_FGES =>
            ExecuteFGES(instruction, form);
        when ScalarOperation_FLT =>
            ExecuteFLT(instruction, form);
        when ScalarOperation_FLTS =>
            ExecuteFLTS(instruction, form);
        when ScalarOperation_FMADD =>
            ExecuteFMADD(instruction, form);
        when ScalarOperation_FMAX =>
            ExecuteFMAX(instruction, form);
        when ScalarOperation_FMIN =>
            ExecuteFMIN(instruction, form);
        when ScalarOperation_FMSUB =>
            ExecuteFMSUB(instruction, form);
        when ScalarOperation_FMUL =>
            ExecuteFMUL(instruction, form);
        when ScalarOperation_FNE =>
            ExecuteFNE(instruction, form);
        when ScalarOperation_FNES =>
            ExecuteFNES(instruction, form);
        when ScalarOperation_FNMADD =>
            ExecuteFNMADD(instruction, form);
        when ScalarOperation_FNMSUB =>
            ExecuteFNMSUB(instruction, form);
        when ScalarOperation_FRECIP =>
            ExecuteFRECIP(instruction, form);
        when ScalarOperation_FSQRT =>
            ExecuteFSQRT(instruction, form);
        when ScalarOperation_FSUB =>
            ExecuteFSUB(instruction, form);
        when ScalarOperation_SCVTF =>
            ExecuteSCVTF(instruction, form);
        when ScalarOperation_UCVTF =>
            ExecuteUCVTF(instruction, form);
        otherwise => unreachable;
    end;
end;
