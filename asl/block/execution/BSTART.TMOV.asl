// PTO-INSTRUCTION: {"assembly":["BSTART.TMOV DataType"],"block":[],"catalog_indices":[47],"catalog_records":[{"asm":"BSTART.TMOV DataType","constraints":[{"field":"DataType","operator":"one-of","values":[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,24,25,26,27,28,31]}],"encoding":[{"index":0,"mask":"0x07ffffff","match":"0x00211181","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"DataType","pieces":[{"instruction_lsb":27,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5}],"form_id":"bstart_tmov_32_211446509efb","length_bits":32,"mnemonic":"BSTART.TMOV","semantic_family":"CMD","semantic_group":"Bundle Split","semantic_handler":"ExecuteBundleStart","semantic_summary":"Closes the current bundle, initializes the next bundle descriptor, and selects its transfer and execution kind.","status":"accepted"}],"classification":["execution"],"contract":{"block_composition":["Local copy: BSTART.TMOV DataType; optional B.DATR Layout; optional B.DIM shape; one terminating B.IOT binds one Local source and one newly allocated Local destination with one common PE_MASK; BSTOP commits.","Canonical Shared TMOV: Function 2 uses one Local source B.IOT and one Shared destination B.IOS, or one Shared source B.IOS and one Local destination B.IOT; B.SUBVIEW and B.ASSEMBLE provide the explicit source/destination ranges.","Function 13 GMOV remains the distinct peer-Local operation."],"canonical_assembly":["BSTART.TMOV DataType"],"defaults":["Concrete DataType codes explicitly select the transfer carrier interpretation. DTYPE_NONE infers the type from the bound source descriptor; failure to resolve a concrete source type rejects before destination effects. Optional B.DATR omission retains NORM layout.","Omitted LB0, LB1, and LB2 each have effective value one; omission does not inherit the source descriptor shape. An unallocated, pending, or incomplete Shared source remains waiting without destination effects or binding consumption. For reverse ND2M32/ND2M16, effective LB2=1 derives physical columns whether omitted or explicit; other accepted values equal the derived count and presence is ignored.","PE_MASK=0000 is a strict no-op before source reads, destination allocation, publication checks, faults, or binding consumption."],"encoding_class":"standalone-encoded","examples":["BSTART.TMOV U8; B.IOT T#1, mask=1111, ->U<1>, last; BSTOP","BSTART.TMOV U8; B.IOT T#1, mask=0001, last; B.IOS mask=0001, ->S7<9>; BSTOP","BSTART.TMOV U8; B.IOS S7, mask=0011; B.SUBVIEW 0, a0, 0, 7; B.IOT mask=0011, ->T<7>, last; BSTOP"],"exceptions":["Reserved DataType, unsupported Layout, malformed or unterminated binding schema, role/size/mask mismatch, incompatible descriptor, incomplete B.ASSEMBLE.LAST, allocation failure, or shape mismatch rejects before destination effects.","An unready or unpublished Shared source waits without destination effects or binding consumption; no undefined Shared payload is consumed."],"field_contracts":{},"field_zero_meanings":{"DataType":"Encoded zero selects FP64."},"legality":["DataType accepts 27 concrete TileDataType codes and code 31 DTYPE_NONE for source-descriptor inference; codes 22..23 and 29..30 are reserved.","Function 2 accepts Local-to-Local and canonical Local/Shared or Shared/Local TMOV schemas. With DTYPE_NONE, Layout M322ND/M162ND converts a compatible Local CUBE_M32/M16 source into RowMajor ND Shared storage while preserving its backing type. A Shared destination with multiple participating PEs requires B.ASSEMBLE; a single-PE no-assemble writer transfers the complete parent. With DTYPE_NONE, Layout ND2M32/ND2M16 converts one published RowMajor ND Shared source to one exact-capacity Local CUBE_M32/M16 destination per participating PE, preserving raw valid values and source backing type under the reverse conversion contract.","B.SUBVIEW is the explicit source-range modifier. B.ASSEMBLE is available for Shared destinations in the forward conversion and is forbidden in the reverse ND2M32/ND2M16 form. Shared sources require hardware-maintained whole-parent readiness and publication. Each Shared generation uses one normalized mode: NORM, M322ND, or M162ND.","Function 13 GMOV remains accepted and unchanged. Other Shared movement function encodings are reserved and raise Fault_IllegalInstruction. Function-2 M322ND/M162ND adds no independent Shared movement selector.","For Local-to-Local TMOV, source and destination descriptors agree on capacity, Layout, physical Col, and completed valid shape. A concrete non-packed DataType may differ from the source backing type only at the same element width, and the destination preserves the source backing DataType."],"memory_effects":["none"],"operands":[{"field":"DataType","role":"concrete transfer carrier interpretation or DTYPE_NONE source-descriptor inference"},{"field":"B.DATR.Layout","role":"Local or Shared Tile layout selection"},{"field":"B.DIM.LB0/LB1/LB2","role":"ValidCol, ValidRow, and physical Col"},{"field":"B.IOT","role":"Local source and/or renamed Local destination"},{"field":"B.IOS","role":"absolute Shared source or atomic Shared destination"}],"ordering":["Complete role, mask, size, descriptor, shape, data-type, layout, readiness, and allocation preflight precedes every payload, publication, or destination effect.","A singleton Local-to-Shared writer publishes the complete parent atomically. A multi-PE writer publishes only through complete B.ASSEMBLE.LAST; a Shared source read is read-only."],"standalone_opcode":true,"state_effects":["Function 2 Local-to-Local copies Local payload and definedness into one renamed Local destination while preserving the Local source.","A canonical Shared destination performs one whole-parent publication for a single-PE writer or an atomic B.ASSEMBLE generation at LAST. Shared source operations never modify Shared state. Reverse ND2M32/ND2M16 creates an independently committed Local CUBE destination for each participating PE and does not create a Shared generation.","Shared source operations wait/no-op before payload access when whole-parent readiness or publication is absent."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-COMMIT-VALIDATION"],"id":"PTO-BLOCK-BSTART-TMOV","mnemonic":"BSTART.TMOV","summary":"Closes the current bundle, initializes the next bundle descriptor, and selects its transfer and execution kind.","surface":"block"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-BSTART-TMOV-SHARED-001
// ndf: kind=contract level=L1 layer=block status=accepted
// Canonical Function 2 Local-to-Shared MUST let one participating issuer
// atomically publish the complete Shared parent, while a multi-PE producer
// MUST use B.ASSEMBLE with explicit ranges and atomic LAST publication.
// With B.DATR.DataType=DTYPE_NONE, Layout=M322ND or M162ND MUST select a
// Function-2 Local CUBE_M32 or CUBE_M16 source and normalize its raw logical
// elements into a RowMajor ND Shared fragment. The source backing type MUST
// be retained; BSTART DataType is only a carrier-compatible interpretation.
// An assembled source capacity MUST equal B.ASSEMBLE WriterSizeCode, its
// physical Columns MUST match the ND parent, and its explicit destination
// range MUST fit the parent. A singleton without B.ASSEMBLE MUST transfer the
// complete parent. One Shared generation MUST use one NORM, M322ND, or M162ND
// mode, and publication MUST retain the existing atomic generation rules.
// Shared-to-Local MUST wait without consuming bindings until the complete
// parent is whole-ready and published. B.SUBVIEW is the only partial-source
// range mechanism. PE_MASK zero MUST have no effect.
// Conversely, Function-2 TMOV with DTYPE_NONE and Layout ND2M32/ND2M16 MAY
// bind exactly one published RowMajor ND Shared source and one newly allocated
// Local destination, with equal nonzero PE masks, no Local mathematical source,
// no additional Shared binding, and no B.ASSEMBLE. The selected Layout fixes
// the Local CUBE_M32/M16 descriptor. The source is either the entire parent or
// an explicit source0 B.SUBVIEW of exactly 32/16 complete physical ND rows,
// beginning at a physical row boundary and retaining the parent's physical
// column count. Without B.SUBVIEW, the whole parent MUST already have that
// physical row extent. Each participating PE uses its own encoded subview
// offset and receives a separate Local destination; PE_MASK MUST NOT infer a
// source offset or partition. LB0/LB1 MUST equal the fragment's valid
// columns/rows. For these selectors only, effective LB2=1 means derive the
// exact physical columns from destination capacity/layout/source backing type;
// omitted and explicit one are equivalent, and every other accepted LB2 value
// MUST equal that derived column count. No LB2 presence test is permitted.
// DATR DataType MUST be DTYPE_NONE and every other DATR control MUST be zero.
// The source backing type and valid raw logical values MUST be preserved.
// Unpublished or incomplete Shared input waits without Local effects or
// binding consumption. Preflight precedes destination effects; a fault rolls
// back the current PE attempt and MUST NOT mutate or prematurely consume the
// Shared source. Exact mapping, validity and padding are owned by
// PTO-TMOV-SHARED-ND-TO-CUBE-001.
// NDF-END: PTO-BSTART-TMOV-SHARED-001

// NDF-BEGIN: PTO-ISA-LEGACY-SHARED-MOVEMENT-001
// ndf: kind=contract level=L1 layer=block status=accepted
// Former independent Shared movement function encodings are reserved.
// Canonical TMOV/TSTORE with B.SUBVIEW or B.ASSEMBLE carry all accepted
// Shared movement, range, readiness, and publication semantics; Function 13
// GMOV remains unchanged. Function-2 TMOV with M322ND or M162ND carries Local
// CUBE-to-Shared-ND movement without restoring an independent Shared opcode.
// NDF-END: PTO-ISA-LEGACY-SHARED-MOVEMENT-001
readonly func BSTARTTMOVEncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_bstart_tmov_32_211446509efb);
end;
// BSTART.TMOV accepts DTYPE_NONE (encoded 31). When neither B.DATR nor BSTART
// contributes a concrete type, Local/Shared TMOV inherits the bound source
// descriptor type. DTYPE_NONE is never installed in a tile descriptor.
readonly func BSTARTTMOVHandler() => CommandSemanticHandler
begin
    return CommandHandler_ExecuteBundleStart;
end;

readonly func BSTARTTMOVStartedTileOperation()
    => TileOperation
begin
    return TileOperation_TMOV;
end;

pure func BSTARTTMOVStartsTileBundle()
    => boolean
begin
    return TRUE;
end;

func ExecuteBSTARTTMOV(
    rules: NumericApplicabilityRuleSet, instruction: bits(64),
    length_bits: integer {16,32,48,64}, descriptor: BundleOperationDescriptor)
    => CommandExecutionStatus
begin
    // DOC-BEGIN: decode
    // Shared decode binds the TLSU TMOV descriptor; the bundle kind is TileElement.
    let kind = BundleKind_TileElement;
    let bytes = length_bits DIV 8;
    // DOC-END: decode

    // DOC-BEGIN: operation
    let start = ReadTPC();
    let next = start + (Zeros{PTO_XLEN} + bytes);
    return OpenBundleAfterPredecessor(rules, instruction, descriptor,
        kind, BundleTransfer_Fallthrough, start, next, next, next);
    // DOC-END: operation
end;
