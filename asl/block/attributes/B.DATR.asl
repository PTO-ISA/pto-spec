// PTO-INSTRUCTION: {"assembly":["B.DATR {layout, datatype, padvalue_or_byteid, cmode, rmode, sat, canonicalize, predinv, zero}"],"block":[],"catalog_indices":[1],"catalog_records":[{"asm":"B.DATR {layout, datatype, padvalue_or_byteid, cmode, rmode, sat, canonicalize, predinv, zero}","constraints":[{"field":"CMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]},{"field":"DataType","operator":"one-of","values":[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,24,25,26,27,28,31]},{"field":"Layout","operator":"one-of","values":[0,1,3,4,6,8,9,10,11,17,18,20,21,22,23,24,25,26,27,28,29,30,31]}],"encoding":[{"index":0,"mask":"0x000c107f","match":"0x00001023","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"CMode","pieces":[{"instruction_lsb":29,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"PadValueOrByteId","pieces":[{"instruction_lsb":27,"value_lsb":0,"width":2}],"signedness":"encoding-defined","width":2},{"name":"Sat","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"Canonicalize","pieces":[{"instruction_lsb":25,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"DataType","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"RMode","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3},{"name":"Layout","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"PredInv","pieces":[{"instruction_lsb":14,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"Zero","pieces":[{"instruction_lsb":13,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1}],"form_id":"b_datr_32_c161a042ff38","length_bits":32,"mnemonic":"B.DATR","semantic_family":"CMD","semantic_group":"Bundle Data Attribute","semantic_handler":"SetBundleDataAttributes","semantic_summary":"Latch per-block tile attributes and carrier-independent ExecutionMask controls PredInv and Zero.","status":"accepted"}],"classification":["attributes"],"contract":{"block_composition":["Optional header command after BSTART and before B.IOR, B.IOT, B.IOS, or the first body instruction; at most one B.DATR is permitted."],"canonical_assembly":["B.DATR {layout, datatype, padvalue_or_byteid, cmode, rmode, sat, canonicalize, predinv, zero}"],"defaults":["B.DATR is optional. When omitted, DataType inherits the typed BSTART DataType, PadValueOrByteId supplies Null padding to pad-valued operations, and Layout, CMode, RMode, Sat, Canonicalize, PredInv, and Zero retain their zero meanings. For direct Local tile operations, Layout 29 selects CUBE_M32 and Layout 31 selects CUBE_M16.","An explicit B.DATR encodes every field. Concrete DataType codes override the BSTART type; DTYPE_NONE preserves the BSTART type while latching the remaining controls. Encoded DataType zero selects FP64 and encoded PadValueOrByteId zero selects Zero padding or ByteId zero.","For matrix/CUBE schemas, omitted PadValueOrByteId selects CCTRL=00: final D output and no transparent-cache hint.","For an eligible Local CUBE_M16/CUBE_M32 operation with an explicit ExecutionMask, PredInv=0 selects normal mask polarity and Zero=0 selects MERGE for inactive destinations. Nonzero PredInv or Zero without an explicit eligible ExecutionMask is illegal.","For TROWEXPAND* with direct Local CUBE_M16 or CUBE_M32, RMode[2:0] defaults to zero and names BroadcastByteOffset; it is not numeric rounding in that operation context. Other operations retain their current RMode meaning."],"encoding_class":"standalone-encoded","examples":["B.DATR {NORM, FP32, Zero, None, RNE, 0, 0, 0, 0}","B.DATR {ND2M16, DTYPE_NONE, Null, None, Default, 0, 0, 0, 0}"],"exceptions":["A duplicate B.DATR or a B.DATR outside an active block header raises Illegal Block Exception before attribute state changes.","PredInv=1 or Zero=1 on a schema without an explicit eligible Local CUBE_M16/CUBE_M32 ExecutionMask raises Fault_TileLegality before effects.","CMode codes 6 and 7 pass raw command-form decoding but are accepted at execution only for an active BSTART.TSTORE TLSU Function 1 with Canonicalize=1; every other context raises Fault_IllegalInstruction before attributes latch."],"field_contracts":{"CMode":{"ref":"PTO-FIELD-BLOCK-CMODE"},"DataType":{"ref":"PTO-FIELD-BLOCK-DATATYPE"},"PadValueOrByteId":{"ref":"PTO-FIELD-BLOCK-PADVALUE-OR-BYTEID"}},"field_zero_meanings":{"CMode":"EQ","Canonicalize":"disabled","DataType":"FP64; code 31, not code zero, is DTYPE_NONE","Layout":"NORM","PadValueOrByteId":"Zero padding, ByteId zero, or matrix CCTRL=00 as selected by the operation schema","RMode":"Operation-defined default; row-expansion CUBE_M16/M32 uses zero BroadcastByteOffset, and other operations keep their existing zero meaning.","Sat":"disabled","PredInv":"Normal ExecutionMask polarity; zero means do not invert.","Zero":"MERGE inactive-destination policy; zero preserves the prior destination coordinate."},"legality":["B.DATR may appear at most once, after BSTART and before the block body.","DataType accepts the 27 concrete TileDataType codes plus code 31 DTYPE_NONE; codes 22, 23, and 29..30 are reserved and reject before effects.","Layout codes 0, 1, 3, 4, 6, 8, 9, 10, 11, 17, 18, 20, 21 through 29, and 30 through 31 are assigned. Codes 10 and 11 are weight-mode TLOAD-only layouts; codes 21 through 26 select ND2M32, ND2M16, ND2N8, M322ND, M162ND, and N82ND respectively; code 29 selects direct Local CUBE_M32 and code 31 selects direct Local CUBE_M16. Function-2 TMOV with DTYPE_NONE additionally accepts 21/22 for Shared ND-to-Local CUBE_M32/M16 and 24/25 for Local CUBE_M32/M16-to-Shared ND; 23/26 have no Shared form. GM TLOAD/TSTORE assignments remain unchanged.","CMode codes 0..5 select EQ, NE, LT, GT, LE, and GE; codes 6..7 are reserved except at the B.DATR command boundary of an active TLSU Function 1 TSTORE with Canonicalize=1, where they select ATOMIC_INC and ATOMIC_DEC.","All RMode codes 0..7 are assigned: operation default, RNE, RTZ, RTM, RTP, RNA, RTO, and RHB.","Canonicalize is legal only for TCVT and, for TLSU Function 1 TSTORE, selects Atomic reduction when enabled with CMode 0..7; other tile operations retain their existing Canonicalize applicability.","Matrix/CUBE schemas interpret PadValueOrByteId as CCTRL: bit 0 selects raw-partial D plus a cache-replacement hint, bit 1 is an ACC-only explicit-C cache-use or prefetch hint, and init=1 forms require bit 1 to be zero.","PredInv and Zero are legal only for eligible Local CUBE_M16/CUBE_M32 schemas that bind an explicit ExecutionMask; otherwise either nonzero control rejects before effects. Bit 12 remains fixed at one.","TROWEXPAND, TROWEXPANDADD, TROWEXPANDSUB, TROWEXPANDMUL, TROWEXPANDDIV, TROWEXPANDMAX, TROWEXPANDMIN, and TROWEXPANDEXPDIF interpret RMode[2:0] as BroadcastByteOffset only for CUBE_M16/CUBE_M32; RowMajor requires zero. Other operation-specific RMode rules are unchanged."],"memory_effects":["none"],"operands":[{"field":"Layout","role":"tile data layout, direct Local CUBE layout selector, or exact GM-to-CUBE/CUBE-to-GM conversion selector"},{"field":"DataType","role":"concrete Tile element type or DTYPE_NONE inheritance sentinel"},{"field":"PadValueOrByteId","role":"operation-selected padding value, byte identifier, or matrix CCTRL raw-partial/cache-hint control"},{"field":"CMode","role":"TCMP/TCMPS comparison relation 0..5, or Atomic TSTORE operation 0..7 only with Canonicalize=1"},{"field":"RMode","role":"operation-specific selector: numeric rounding where applicable; BroadcastByteOffset for TROWEXPAND* on CUBE_M16/CUBE_M32"},{"field":"Sat","role":"saturation enable"},{"field":"Canonicalize","role":"TCVT private-format canonicalization enable or Atomic TSTORE reduction-mode selector when CMode 0..7"},{"field":"PredInv","role":"ExecutionMask polarity control: zero preserves, one inverts the logical predicate"},{"field":"Zero","role":"inactive ExecutionMask destination policy: zero MERGE, one ZERO"}],"ordering":["none"],"standalone_opcode":true,"state_effects":["Latch the accepted bundle data attributes for the current block and mark B.DATR present without modifying tile or memory state."],"summary":"Latch per-block tile attributes and carrier-independent ExecutionMask controls PredInv and Zero."},"depends_on":["PTO-ARCH-DATA-TYPES-TILE-DATA-TYPES","PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-DISPATCH-DECODE","PTO-BLOCK-MODEL-STATE-CONTROL-STATE","PTO-BLOCK-MODEL-DISPATCH-DESCRIPTOR-LEGALITY"],"field_domains":[{"assigned":[{"meaning":"EQ","value":0},{"meaning":"NE","value":1},{"meaning":"LT","value":2},{"meaning":"GT","value":3},{"meaning":"LE","value":4},{"meaning":"GE","value":5}],"id":"PTO-FIELD-BLOCK-CMODE","rejection":"Codes 6 and 7 are reserved at B.DATR execution except for active TLSU Function 1 TSTORE with Canonicalize=1; all other operation and command contexts raise Fault_IllegalInstruction before attributes latch.","reserved":[6,7],"role":"Selects TCMP/TCMPS comparison relation or, only for Atomic TSTORE, a GM atomic reduction operator.","width":3,"zero_meaning":"Code zero selects equality comparison."},{"assigned":[{"meaning":"Zero-or-ByteId0","value":0},{"meaning":"Max-or-ByteId1","value":1},{"meaning":"Min-or-ByteId2","value":2},{"meaning":"Null-or-ByteId3","value":3}],"id":"PTO-FIELD-BLOCK-PADVALUE-OR-BYTEID","rejection":"All four encodings are assigned; the selected operation separately validates whether the field is PadValue, ByteId, or inapplicable.","reserved":[],"role":"Carries the operation-selected PadValue or ByteId union field.","width":2,"zero_meaning":"For PadValue operations code zero selects Zero; for ByteId operations it selects ByteId zero."}],"id":"PTO-BLOCK-B-DATR","mnemonic":"B.DATR","summary":"Latch per-block tile attributes and carrier-independent ExecutionMask controls PredInv and Zero.","surface":"block"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-B-DATR-FIELDS-001
// ndf: kind=contract level=L1 layer=block status=accepted
// B.DATR MUST distinguish omission from every encoded zero value and MUST accept
// exactly the assigned DataType, Layout, CMode, and RMode values at the raw
// command form. CMode 6/7 MUST pass raw form decoding, then MUST be accepted
// only at B.DATR execution for active TLSU Function 1 TSTORE with
// Canonicalize=1; every other context MUST raise Fault_IllegalInstruction
// before attributes latch. CMode 0..5 retain comparison semantics. Other
// nonzero field applicability MUST defer to the selected Tile operation schema.
// For TROWEXPAND*, CUBE_M16/CUBE_M32 interpret RMode[2:0] as the unsigned
// BroadcastByteOffset; this operation-specific use leaves all other RMode
// meanings unchanged. RowMajor TROWEXPAND* requires RMode zero.
// Bits [14:13] are PredInv and Zero respectively; bit 12 remains fixed at one.
// Both controls default to zero when B.DATR is omitted. A nonzero value MUST
// be rejected before effects unless the selected complete schema binds an
// explicit ExecutionMask for an eligible Local CUBE_M16/CUBE_M32 operation.
// PredInv inverts only the per-coordinate ExecutionMask; Zero selects inactive
// destination zeroing without changing source validation or operation results.
// NDF-END: PTO-B-DATR-FIELDS-001
// NDF-BEGIN: PTO-B-DATR-MATRIX-ACC-CONTROL-001
// ndf: kind=contract level=L1 layer=block status=accepted
// For matrix/CUBE operation schemas only, PadValueOrByteId MUST be interpreted
// as CCTRL[1:0]. CCTRL[0]=1 selects raw accumulator-type D output and MAY hint
// transparent-cache replacement with the identical D value. CCTRL[1]=1 MAY
// hint cache use or prefetch of explicit C. Omission is CCTRL=00. Init=1 forms
// require CCTRL[1]=0; non-matrix operations retain the PadValueOrByteId union.
// NDF-END: PTO-B-DATR-MATRIX-ACC-CONTROL-001
// NDF-BEGIN: PTO-CUBE-CELL-TRANSPORT-001
// ndf: kind=contract level=L1 layer=block status=accepted
// B.DATR Layout codes 21 through 26 MUST select ND2M32, ND2M16, ND2N8,
// M322ND, M162ND, and N82ND respectively. Layouts 21..23 remain GM-to-Local
// CUBE TLOAD conversions and 24..26 remain Local CUBE-to-GM TSTORE conversions.
// Function-2 TMOV with DTYPE_NONE and Layout 21 or 22 additionally converts a
// published RowMajor ND Shared source to a Local CUBE_M32/M16 destination;
// Layout 23 has no Shared form. Function-2 TMOV with DTYPE_NONE and Layout 24
// or 25 converts Local CUBE_M32/M16 raw elements to RowMajor ND Shared; Layout
// 26 has no Shared form. ND2M32 TLOAD and M322ND TSTORE admit FP64, S64, and
// U64 using the Local double-CELL mapping in PTO-CUBE-M32-B64-DOUBLE-CELL-001.
// ND2N8 TLOAD may also carry U64 into CUBE_N8. Other GM CUBE conversions
// exclude these b64 types. These selectors MUST NOT create distinct
// Tile instruction identities or alter Function-1 TSTORE GM behavior.
// NDF-END: PTO-CUBE-CELL-TRANSPORT-001
readonly func BDATREncodingMatches(operation: CommandOperation) => boolean
begin
    return (operation == CommandOperation_b_datr_32_c161a042ff38);
end;
// B.DATR fields retain their operation-selected meanings. Bits [14:13] encode
// carrier-independent ExecutionMask controls PredInv and Zero; bit 12 remains
// fixed. Omission supplies both as zero. Nonzero controls are legal only when
// an eligible Local CUBE_M16/CUBE_M32 complete operation schema binds an
// explicit ExecutionMask. For matrix/CUBE
// operation schemas, PadValueOrByteId is selected as CCTRL[1:0]: CCTRL[0]
// selects raw-partial D plus a cache-replacement hint and CCTRL[1] is an
// explicit-C cache-use/prefetch hint; omission selects 00. For TGPR2T,
// PadValueOrByteId is numeric U8 Zero/Max whole-tile padding, RMode[16:15]
// selects ByteOffset 0..3, and RMode[17] is reserved-zero. Null padding is
// rejected by TGPR2T before allocation or publication.
// DataType code 31 has the canonical spelling DTYPE_NONE. It is an encoded
// field sentinel, not a TileDataType. A concrete B.DATR type overrides the
// BSTART type; DTYPE_NONE preserves a concrete BSTART type and still latches
// the remaining B.DATR controls. If no concrete type can be resolved, complete
// bundle preflight raises Fault_TileLegality before allocation or effects.
readonly func BDATRHandler() => CommandSemanticHandler
begin
    return CommandHandler_SetBundleDataAttributes;
end;

pure func BDATRHeaderOnly()
    => boolean
begin
    return TRUE;
end;

pure func BDATRDuplicateRejects()
    => boolean
begin
    return TRUE;
end;

// Weight-mode TLOAD applicability is owned by the specialized schema.
pure func TileDataLayoutIsWeightTLOAD(data_layout: TileDataLayout) => boolean
begin
    return data_layout == TileDataLayout_OHWI2NK ||
           data_layout == TileDataLayout_OIHW2NK;
end;

pure func TLOADWeightDataAttributesLegal(
    data_layout: TileDataLayout, data_type: bits(5), pad: bits(2),
    cmode: bits(3), rmode: bits(3), sat: boolean, canonicalize: boolean)
    => boolean
begin
    return TileDataLayoutIsWeightTLOAD(data_layout) &&
           data_type == DTYPE_NONE && pad == Zeros{2} &&
           cmode == Zeros{3} && rmode == Zeros{3} && !sat &&
           !canonicalize;
end;

// PTO-BSTART-TIMG2COL applicability is owned by the operation schema, while
// this attribute owner supplies the closed layout set and field rule used by
// decode preflight.  No numerical encoding is allocated by this predicate.
pure func TileDataLayoutBSTARTTIMG2COLApplicable(
    data_layout: TileDataLayout) => boolean
begin
    case data_layout of
        when TileDataLayout_NORM,
             TileDataLayout_DN2ND,
             TileDataLayout_ND2M16,
             TileDataLayout_ND2M32,
             TileDataLayout_CUBE_M16,
             TileDataLayout_CUBE_M32 => return TRUE;
        otherwise => return FALSE;
    end;
end;

pure func TIMG2COLDataAttributeFieldsLegal(
    data_layout: TileDataLayout,
    data_type: bits(5), pad: bits(2), cmode: bits(3), rmode: bits(3),
    sat: boolean, canonicalize: boolean) => boolean
begin
    return TileDataLayoutBSTARTTIMG2COLApplicable(data_layout) &&
           data_type == DTYPE_NONE && pad == Zeros{2} &&
           cmode == Zeros{3} && rmode == Zeros{3} && !sat &&
           !canonicalize;
end;

func ExecuteBDATR(instruction: bits(64),
                  form: integer {0..PTO_COMMAND_FORM_COUNT-1})
begin
    let CMode: bits(3) = DecodeCommandOperandRaw(
        instruction, form, CommandField_CMode)[2:0];
    let PadValueOrByteId: bits(2) = DecodeCommandOperandRaw(
        instruction, form, CommandField_PadValueOrByteId)[1:0];
    let Sat: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_Sat)[0:0];
    let Canonicalize: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_Canonicalize)[0:0];
    let DataType: bits(5) = DecodeCommandOperandRaw(
        instruction, form, CommandField_DataType)[4:0];
    let RMode: bits(3) = DecodeCommandOperandRaw(
        instruction, form, CommandField_RMode)[2:0];
    let Layout: bits(5) = DecodeCommandOperandRaw(
        instruction, form, CommandField_Layout)[4:0];
    let PredInv: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_PredInv)[0:0];
    let Zero: bits(1) = DecodeCommandOperandRaw(
        instruction, form, CommandField_Zero)[0:0];

    // DOC-BEGIN: decode
    let type_code = DataType;
    let layout = Layout;
    let pad_or_id = PadValueOrByteId;
    let mode = CMode;
    let rounding = RMode;
    let sat = Sat == '1';
    let canonicalize = Canonicalize == '1';
    let invert = PredInv == '1';
    let zero = Zero == '1';
    // DOC-END: decode

    // DOC-BEGIN: operation
    let atomic_store = _BundleActive && !_BundleBodyActive &&
        _BundleOperation.valid &&
        _BundleOperation.operation_class == BundleOperation_TileMemory &&
        BundleTileDecodeFamily(_BundleOperation.operation_class) == TileDecode_TLSU &&
        _BundleOperation.selector_valid && _BundleOperation.selector[4:0] == '00001' &&
        canonicalize;
    if UInt(mode) > 5 && !atomic_store then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return;
    end;

    SetBundleDataAttributeState(type_code, layout, pad_or_id, mode, rounding,
        sat, canonicalize);
    if _LastFault == Fault_None then
        _BundleDataAttributes.execution_mask_invert = invert;
        _BundleDataAttributes.execution_mask_zero = zero;
        _BundleDataAttributesPresent = TRUE;
    end;
    // DOC-END: operation
end;
