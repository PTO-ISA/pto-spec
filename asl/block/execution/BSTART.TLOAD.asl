// PTO-INSTRUCTION: {"assembly":["BSTART.TLOAD DataType"],"block":[],"catalog_indices":[40],"catalog_records":[{"asm":"BSTART.TLOAD DataType","constraints":[{"field":"DataType","operator":"one-of","values":[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,16,17,18,19,20,24,25,26,27,28]}],"encoding":[{"index":0,"mask":"0x07ffffff","match":"0x00011181","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"DataType","pieces":[{"instruction_lsb":27,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"bstart_tload_32_d0c18bb0ab15","length_bits":32,"mnemonic":"BSTART.TLOAD","semantic_family":"CMD","semantic_group":"Bundle Split","semantic_handler":"ExecuteBundleStart","semantic_summary":"Closes the current bundle, initializes the next bundle descriptor, and selects its transfer and execution kind.","status":"accepted"}],"classification":["execution"],"contract":{"block_composition":["Local destination: BSTART.TLOAD DataType; optional B.DATR Layout; B.DIM supplies ValidCol, ValidRow, and physical Col; optional B.IOR supplies per-PE base and byte row stride; exactly one terminating destination B.IOT allocates the Local result; BSTOP commits.","Shared destination: replace destination B.IOT with one destination B.IOS naming S0..S63, SizeCode, and PE_MASK. One participating issuer loads the complete parent; multiple issuers require B.ASSEMBLE with explicit writer ranges.","Local CUBE destination: encode B.DATR Layout ND2M32, ND2M16, or ND2N8 with DataType=DTYPE_NONE; require LB0=valid columns and LB1=valid rows, omit LB2, and use one terminating destination B.IOT.","Weight-mode Shared destination: explicit B.DATR OHWI2NK or OIHW2NK; LB0=ValidK, LB1=ValidN, LB2=TotalK; exactly one three-source B.IOR binds GMBase, ShapeGPR, StartGPR -> zero; singleton publication omits B.ASSEMBLE and multi-participant publication uses contiguous N-row B.ASSEMBLE ranges."],"canonical_assembly":["BSTART.TLOAD DataType"],"defaults":["DataType is explicit. Optional B.DATR omission retains the default NORM layout.","LB0/ValidCol and LB1/ValidRow default through the common destination-shape contract; omitted LB2/Col defaults to ValidCol. Rows are derived from TSize, Col, and DataType and must be at least ValidRow.","Omitted B.IOR supplies base zero. Ordinary forms use resolved Col and CUBE forms use LB0 valid columns to derive dense byte row stride as ceil(columns * element_bits / 8). An explicitly encoded zero selector reads the zero GPR value and therefore supplies a real zero base or zero stride.","Weight mode uses DTYPE_NONE and zero B.DATR controls; ShapeGPR packs Cin/Cout/KernelH/KernelW, StartGPR packs NStart/KStart, and the physical Shared descriptor is row-major [N][K] with K contiguous."],"encoding_class":"standalone-encoded","examples":["BSTART.TLOAD U8; B.DIM LB0, 64; B.DIM LB1, 8; B.DIM LB2, 64; B.IOR zero, a0; B.IOT mask=1111, ->T<1>; BSTOP","BSTART.TLOAD FP16; B.DIM LB0, 32; B.DIM LB1, 4; B.IOS mask=0001, ->S7<1>; BSTOP","BSTART.TLOAD FP16; B.DATR {ND2M16, DTYPE_NONE, Null, EQ, Default, 0, 0}; B.DIM LB0=K; B.DIM LB1=M; B.IOT mask=1111, <last>, ->M<1>; BSTOP","BSTART.TLOAD FP16; B.DATR {OHWI2NK, DTYPE_NONE, Zero, EQ, Default, 0, 0}; B.DIM LB0=ValidK; B.DIM LB1=ValidN; B.DIM LB2=TotalK; B.IOR GMBase, ShapeGPR, StartGPR, ->zero; B.IOS mask, ->S0<SizeCode>; BSTOP"],"exceptions":["Reserved DataType, unsupported Layout, invalid dimensions, capacity/shape overflow, inconsistent or illegal PE masks, malformed binding schema, allocation failure, or memory translation/permission/alignment fault rejects before destination publication.","The request stops at the first memory fault; completed reads may remain in a partially defined Local destination or Shared generation, which is not complete or whole-parent-ready."],"field_contracts":{"DataType":{"ref":"PTO-FIELD-BLOCK-DATATYPE"}},"field_zero_meanings":{"DataType":"Encoded zero selects FP64."},"legality":["DataType accepts 0..14, 16..20, and 24..28; all other codes are reserved before effects.","Exactly one destination domain is used: a terminating destination B.IOT for Local or one destination B.IOS for Shared. Source Tile bindings and mixed Local/Shared destinations are illegal.","ValidCol and ValidRow must be nonzero and no greater than derived physical Col and Rows; Col and Rows are powers of two under the common Tile descriptor contract.","PE_MASK=0000 is a strict no-op before GPR reads, allocation, memory access, faults, or descriptor changes.","CUBE conversion accepts only Layout codes 21 through 23, requires explicit DTYPE_NONE, explicit nonzero LB0/LB1, absent LB2, one Local destination B.IOT, a supported non-64-bit non-HiF4X2 dtype, and no B.IOS.","Weight mode accepts only OHWI2NK code 10 and OIHW2NK code 11, requires the exact fixed B.DATR fields, exactly one three-source B.IOR, equal participating-PE GMBase/ShapeGPR/StartGPR values, wide-checked Cin/Cout/kernel bounds, and aligned ValidK/KStart windows; codes 12 and 13 remain reserved for future KN forms."],"memory_effects":["For every selected PE and every element in ValidRow x ValidCol, read GM at base + row * row_stride_bytes + column * element_size, with packed four-bit columns adding floor(column / 2) to the byte-strided row base and selecting low/high by column parity.","All accesses participate in PTO-RC with the block's aq/rl attributes and report the first fault while retaining prior completed reads.","Weight mode maps OHWI/OIHW GM weights into canonical [kh][kw][c1][c0] order, defines Cin padding lanes as raw zero without GM access, and writes a row-major Shared [N][K] window without touching physical tails."],"operands":[{"field":"DataType","role":"destination element data type"},{"field":"B.IOR.RegSrc0","role":"per-PE private-GPR GM base address"},{"field":"B.IOR.RegSrc1","role":"ordinary per-PE private-GPR byte row stride; weight-mode ShapeGPR packing Cin, Cout, KernelH, and KernelW"},{"field":"B.DIM.LB0","role":"ordinary ValidCol or CUBE valid columns"},{"field":"B.DIM.LB1","role":"ordinary ValidRow or CUBE valid rows"},{"field":"B.DIM.LB2","role":"ordinary physical Col; forbidden for CUBE conversion"},{"field":"B.IOT/B.IOS","role":"Local or Shared destination, per-PE TSize, and participation mask"},{"field":"B.IOR.RegSrc2","role":"weight-mode StartGPR packing NStart and KStart"}],"ordering":["Resolve and validate the full schema, dimensions, masks, per-PE GPR inputs, and destination allocation before accessing each element until the first fault.","On success publish the complete destination atomically at block commit; on a fault retain only completed effects and do not advertise a partial destination as complete."],"standalone_opcode":true,"state_effects":["Allocates/renames one Local destination or reallocates the named Shared destination with Rows derived from SizeCode, Col, and DataType, then fills the valid region.","A singleton Shared issuer loads and publishes the complete logical parent. Multiple Shared issuers require B.ASSEMBLE with explicit ranges and atomic LAST publication.","A successful CUBE form installs a persistent Matrix-location descriptor with CELL geometry derived from Layout, BSTART DataType, LB1 valid rows, and LB0 valid columns; TSize remains capacity only.","A successful weight-mode Shared form atomically publishes the existing row-major NK descriptor; ordinary TLOAD and all non-weight layouts retain their existing behavior."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-COMMIT-VALIDATION"],"id":"PTO-BLOCK-BSTART-TLOAD","mnemonic":"BSTART.TLOAD","summary":"Closes the current bundle, initializes the next bundle descriptor, and selects its transfer and execution kind.","surface":"block"}
// NDF-BEGIN: PTO-BSTART-TLOAD-WEIGHT-NK-CONTRACT-001
// ndf: kind=contract level=L1 layer=block status=accepted
// An explicit B.DATR OHWI2NK or OIHW2NK selects the weight-mode TLOAD
// contract. LB0/LB1/LB2 retain the generic names ValidCol/ValidRow/TotalCol
// and form a row-major Shared [N][K] descriptor with K contiguous; ordinary
// TLOAD and the reserved KN layouts remain unchanged or illegal respectively.
// NDF-END: PTO-BSTART-TLOAD-WEIGHT-NK-CONTRACT-001
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-BSTART-TLOAD-MEMORY-001
// ndf: kind=contract level=L1 layer=block status=accepted
// TLOAD MUST retain B.IOR RegSrc0 as the per-PE GM base and RegSrc1 as the
// byte row stride, MUST stop at the first memory fault, and MAY retain reads
// completed before that fault in a partial Local destination or Shared
// generation. A partial result MUST NOT be advertised as complete or
// whole-parent-ready; multi-PE Shared producers MUST use B.ASSEMBLE with
// explicit ranges. Ordinary Shared TLOAD with omitted LB2 MUST use ValidCol
// as its physical Col and derive the omitted GM row stride from that Col.
// NDF-END: PTO-BSTART-TLOAD-MEMORY-001
// NDF-BEGIN: PTO-BSTART-TLOAD-CUBE-001
// ndf: kind=contract level=L1 layer=block status=accepted
// An explicit ND2M32, ND2M16, or ND2N8 B.DATR MUST select Local CUBE
// conversion, MUST use the explicit BSTART DataType as the transfer type,
// MUST require DTYPE_NONE in B.DATR.DataType, MUST interpret
// effective LB1/LB0 as valid rows/columns, and MUST reject B.IOS. Normal
// transport MUST require positive effective LB0/LB1 and effective LB2=1
// under PTO-BUNDLE-DIMENSION-DEFAULT-001.
// NDF-END: PTO-BSTART-TLOAD-CUBE-001
readonly func BSTARTTLOADEncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_bstart_tload_32_d0c18bb0ab15);
end;
readonly func BSTARTTLOADHandler() => CommandSemanticHandler
begin
    return CommandHandler_ExecuteBundleStart;
end;

readonly func BSTARTTLOADStartedTileOperation()
    => TileOperation
begin
    return TileOperation_TLOAD;
end;

pure func BSTARTTLOADStartsTileBundle()
    => boolean
begin
    return TRUE;
end;

pure func BSTARTTLOADCubeLayoutLegal(
    data_layout: bits(5)) => boolean
begin
    return TileDataLayoutConversionIsLoad(data_layout);
end;

func ExecuteBSTARTTLOAD(
    rules: NumericApplicabilityRuleSet, instruction: bits(64),
    length_bits: integer {16,32,48,64}, descriptor: BundleOperationDescriptor)
    => CommandExecutionStatus
begin
    // DOC-BEGIN: decode
    // Shared decode binds the fixed TLSU selector and DataType.
    let kind = BundleKind_TileMemory;
    let bytes = length_bits DIV 8;
    // DOC-END: decode

    // DOC-BEGIN: operation
    let start = ReadTPC();
    let next = start + (Zeros{PTO_XLEN} + bytes);
    return OpenBundleAfterPredecessor(rules, instruction, descriptor,
        kind, BundleTransfer_Fallthrough, start, next, next, next);
    // DOC-END: operation
end;
