// PTO-INSTRUCTION: {"assembly":["B.IOS S<SharedTileID>.reuse, mask=<PE_MASK> | B.IOS mask=<PE_MASK>, ->S<SharedTileID><SizeCode>","B.IOS S<SharedTileID>, mask=<PE_MASK>"],"block":[],"catalog_indices":[52,104],"catalog_records":[{"asm":"B.IOS S<SharedTileID>.reuse, mask=<PE_MASK> | B.IOS mask=<PE_MASK>, ->S<SharedTileID><SizeCode>","constraints":[{"field":"SizeCode","operator":"one-of","values":[0,1,2,3,4,5,6,7,8,9,10,11,12]},{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]}],"encoding":[{"index":0,"mask":"0xfc0871ff","match":"0x00001013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SharedTileID","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"SizeCode","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":4}],"signedness":"encoding-defined","width":4},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3}],"form_id":"b_ios_32_4ba5ef98fdaa","length_bits":32,"mnemonic":"B.IOS","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleSharedIO","semantic_summary":"Binds one ordered absolute Core-private Shared register S0..S63 as a source or destination with a common four-PE participation mode decoded to a fixed mask.","status":"accepted"},{"asm":"B.IOS S<SharedTileID>, mask=<PE_MASK>","constraints":[{"field":"PEMode","operator":"one-of","values":[0,1,2,3,4,5,6,7]}],"encoding":[{"index":0,"mask":"0xfc0ff1ff","match":"0x04001013","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"SharedTileID","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":6}],"signedness":"encoding-defined","width":6},{"name":"PEMode","pieces":[{"instruction_lsb":9,"value_lsb":0,"width":3}],"signedness":"encoding-defined","width":3}],"form_id":"b_ios_32_last_src","length_bits":32,"mnemonic":"B.IOS","semantic_family":"CMD","semantic_group":"Bundle Input & Output","semantic_handler":"BindBundleSharedIO","semantic_summary":"Binds one absolute Core-wide Shared source as its last payload use while retaining its Sx identity and descriptor.","status":"accepted"}],"classification":["operands"],"contract":{"block_composition":["Header command after BSTART and before the first body instruction. A block may contain zero to four effective B.IOS instructions, ordered according to the selected operation schema."],"canonical_assembly":["B.IOS S<SharedTileID>.reuse, mask=<PE_MASK> | B.IOS mask=<PE_MASK>, ->S<SharedTileID><SizeCode>","B.IOS S<SharedTileID>, mask=<PE_MASK>"],"defaults":["S0 is an ordinary absolute Shared-register name. SizeCode=0 selects the source form; SizeCode=1..12 selects a destination capacity of 128 B, 256 B, 512 B, 1 KiB, 2 KiB, 4 KiB, 8 KiB, 16 KiB, 32 KiB, 64 KiB, 128 KiB, or 256 KiB for the complete Core-wide Shared object. Codes 13..15 are reserved.","PEMode is a three-bit encoding expanded by the common profile decoder to the fixed four-PE semantic mask: 000 none, 001 PE0, 010 PE1, 011 PE2, 100 PE3, 101 PE0+PE1, 110 PE0+PE1+PE2, and 111 all four PEs.","PEMode=000 decodes to no participating PE and is a strict no-op before placement, duplicate, schema, allocation, descriptor, memory, and downstream fault checks.","Every pre-change B.IOS word has bit 26 zero and retains its source payload; canonical assembly prints .reuse for that state. An ordinary source without .reuse has bit 26 one and declares Core-wide last-use."],"encoding_class":"standalone-encoded","examples":["B.IOS S1, mask=0011","B.IOS mask=1111, ->S63<0001>","B.IOS S7.reuse, mask=1111","B.IOS S7, mask=1111"],"exceptions":["Reserved instruction bits, SizeCode 13..15, and malformed field combinations raise Fault_IllegalInstruction before architectural effects.","A participating B.IOS outside an active header, a duplicate SharedTileID, or a fifth effective binding raises Illegal Block Exception before changing the stream.","A mismatched effective decoded PE mask, incompatible destination descriptor, mask expansion, or operation-schema role mismatch raises Fault_TileLegality before Shared state changes.","PEMode=000 is a strict no-op and cannot raise a downstream schema, duplicate, allocation, descriptor, or memory fault.","A source resolving to a consumed Shared payload raises Fault_TileLegality before payload access. A B.ASSEMBLE continuation reused destination encoded as last-use raises Fault_TileLegality before effects."],"field_contracts":{},"field_zero_meanings":{"SharedTileID":"Encoded zero names S0; it does not mean absence.","SizeCode":"Encoded zero selects a Shared source and never allocates.","PEMode":"Encoded zero decodes to mask 0000 and makes B.IOS a strict no-op."},"legality":["All SharedTileID codes 0..63 are assigned absolute Core-private Shared-register names S0..S63.","SizeCode code 0 is the source role; destination codes 1..12 encode 128 B, 256 B, 512 B, 1 KiB, 2 KiB, 4 KiB, 8 KiB, 16 KiB, 32 KiB, 64 KiB, 128 KiB, and 256 KiB for the complete Core-wide Shared object. Codes 13..15 are reserved.","The three-bit PEMode field accepts all eight encodings and the common profile decoder expands them exactly to the fixed four-PE semantic mask table. PEMode=000 is the strict no-effect source-bearing encoding.","A participating B.IOS is legal only after BSTART and before the block body. At most four effective Shared bindings are accepted in encoded order.","Two effective bindings in one block may not name the same Sx. The selected operation schema determines each ordered Shared operand role and must agree with SizeCode source/destination encoding.","Bit 26 is assigned only for an ordinary source with SizeCode=0: zero retains its payload and one denotes last-use. A destination with bit 26 one is reserved; bit 27 remains reserved. A source-form B.ASSEMBLE continuation reclassified as a reused destination must encode bit 26 zero."],"memory_effects":["none"],"operands":[{"field":"SharedTileID","role":"absolute Core-private Shared register S0 through S63, visible to all four PEs of that core"},{"field":"SizeCode","role":"role and capacity: 0 source; 1..12 destination with 128 B..256 KiB for the complete Core-wide Shared object"},{"field":"PEMode","role":"three-bit encoded participation mode expanded by the common decoder to a four-PE semantic mask"},{"field":"SharedTileID.reuse","role":"explicit suffix retains the Core-wide source payload; omission marks its complete generation last-use"}],"ordering":["Effective B.IOS bindings form one encoded-order stream of at most four operands. The selected operation consumes the stream in schema order.","The architecture imposes no ordering between conflicting PE accesses to Shared payload offsets; software avoids conflicts or establishes separate synchronization.","After successful non-squashed completion, an ordinary last-use source returns its complete Core-wide payload capacity while preserving Sx identity and descriptor. Fault, retry, squash, and zero participation preserve payload lifetime."],"standalone_opcode":true,"state_effects":["The common PE-mode decoder expands PEMode once to the semantic four-PE mask used by every effective Shared binding.","A zero decoded mask is a strict no-op. An ordinary Shared source with .reuse leaves payload capacity intact; an ordinary last-use source consumes complete Core-wide payload capacity at successful non-squashed block completion while retaining Sx identity and descriptor.","A successful singleton destination publishes the complete Shared parent; a multi-PE destination uses B.ASSEMBLE with explicit non-overlapping ranges and atomic LAST publication."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-BLOCK-MODEL-DISPATCH-DECODE","PTO-BLOCK-MODEL-OPERANDS-SHARED-BINDINGS","PTO-BLOCK-MODEL-OPERANDS-RANGE-MODIFIERS"],"id":"PTO-BLOCK-B-IOS","mnemonic":"B.IOS","summary":"Binds absolute Core-wide Shared sources with last-use or reuse lifetime and compatible destinations in one ordered four-PE stream.","surface":"block"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-B-IOS-SHARED-STATE-001
// ndf: kind=contract level=L1 layer=block status=accepted
// B.IOS MUST bind the six-bit absolute SharedTileID namespace S0..S63 and MUST
// reject nonzero reserved bit 27 before effects. Bit 26 MUST encode reuse for
// an ordinary SizeCode=0 source when zero and last-use when one; bit 26 one
// with a destination SizeCode MUST be reserved. Existing words have bit 26
// zero and retain their source payload. A bare source in newly assembled text
// MUST denote last-use, while explicit .reuse MUST retain the source payload.
// SizeCode MUST denote one
// complete Core-wide Shared allocation in the independent 256 KiB Shared pool;
// decoded PEMode MUST NOT multiply that capacity. PEMode=000 MUST be a strict
// no-op. PEMode selects participating issuer or consumer PEs and MUST NOT
// imply payload quarters or offsets. One issuer publishes a complete parent;
// multi-PE destinations require B.ASSEMBLE. Pending sources MUST wait without
// payload access or binding consumption.
// On a continuation B.ASSEMBLE, the final source-form B.IOS with SizeCode=0
// is contextually reclassified as the one reused Shared destination. It
// consumes one of the four physical Shared-binding slots but is absent from
// the ordinary Shared source stream, so the continuation limit is three
// ordinary Shared bindings plus that reused destination. Outside that exact
// contiguous group, SizeCode=0 remains an ordinary source. INIT and
// non-assemble forms retain the four-binding limit.
// A source-form continuation B.ASSEMBLE binder reclassified as a reused
// destination MUST encode bit 26 zero; last-use is illegal before effects.
// A successful, non-squashed ordinary last-use occurrence MUST capture its
// resolved Sx generation and declared PE mask. Each successful participant
// MUST return immediately; only the final declared successful completion
// consumes the payload exactly once, returns its capacity to the Shared pool,
// and retains the Sx identity and descriptor. A subsequent source of that
// consumed generation MUST raise
// Fault_TileLegality before payload access. Reuse, fault, retry, squash,
// zero participation, and an undefined source with no live payload MUST NOT
// consume Shared capacity.
// NDF-END: PTO-B-IOS-SHARED-STATE-001
readonly func BIOSEncodingMatches(operation: CommandOperation) => boolean
begin
    return operation == CommandOperation_b_ios_32_4ba5ef98fdaa ||
           operation == CommandOperation_b_ios_32_last_src;
end;
pure func BIOSSharedSourceReuse(
    operation: CommandOperation) => boolean
begin
    return operation != CommandOperation_b_ios_32_last_src;
end;

pure func BIOSSharedIsSource(
    size_code: integer {0..12}) => boolean
begin
    return size_code == 0;
end;

pure func BIOSSharedCapacity(
    size_code: integer {1..12}) => integer
begin
    return TileSizeCodeBytes(size_code);
end;

pure func BIOSCoreCapacity(
    size_code: integer {1..12}, pe_mask: bits(4)) => integer
begin
    return BIOSSharedCapacity(size_code);
end;

readonly func BIOSHandler() => CommandSemanticHandler
begin
    return CommandHandler_BindBundleSharedIO;
end;

// The return value identifies the zero-participation path, which retires
// directly in the command dispatcher.
func ExecuteBIOS(instruction: bits(64),
                 form: integer {0..PTO_COMMAND_FORM_COUNT-1}) => boolean
begin
    // DOC-BEGIN: decode
    let id = DecodeCommandOperandRaw(
        instruction, form, CommandField_SharedTileID)[5:0] as SharedTileID;
    let size = if CommandOperandPresent(form, CommandField_SizeCode) then
        CommandDecodedSmall(instruction, form, CommandField_SizeCode) as integer {0..12}
    else 0;
    if !TileSizeCodeIsLegal(size) && size != 0 then
        SetFault(Fault_IllegalInstruction, ReadTPC());
        return FALSE;
    end;
    let source = size == 0;
    let mask = PEMaskOfPEMode(DecodeCommandOperandRaw(
        instruction, form, CommandField_PEMode)[2:0]);
    let reuse = BIOSSharedSourceReuse(CommandOperationOfForm(form));
    // DOC-END: decode

    // DOC-BEGIN: operation
    if mask == Zeros{4} then
        if _BundleActive && !_BundleBodyActive then
            _BundleZeroParticipationSeen = TRUE;
            OpenBundleRangeSharedGroup(TRUE, source, !source);
        end;
        return TRUE;
    end;
    if !_BundleActive || _BundleBodyActive then
        SetFault(Fault_BundleControl, ReadTPC());
        return FALSE;
    end;

    BindBundleSharedIOWithReuse(id, size, mask, reuse);
    if _LastFault != Fault_None then return FALSE; end;
    OpenBundleRangeSharedGroup(FALSE, source, !source);
    return FALSE;
    // DOC-END: operation
end;
