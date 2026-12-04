// PTO-INSTRUCTION: {"assembly":["TSTORE <bundle operands>"],"block":["Local: BSTART.TSTORE DataType; optional B.DATR Layout; optional B.DIM; optional B.IOR; one source B.IOT; BSTOP","Shared: BSTART.TSTORE DataType; optional B.DATR/B.DIM/B.IOR; one source B.IOS with any nonzero consumer PE_MASK; optional B.SUBVIEW; BSTOP"],"catalog_indices":[73],"catalog_records":[{"arguments":[{"operand":"address"},{"operand":"scalar0"},{"operand":"source0"}],"command_mnemonic":"BSTART.TSTORE","contract_status":"reviewed-complete","datr_contract":{"allowed_nonzero_fields":["PadValueOrByteId","Layout","DataType","Canonicalize","CMode"],"pad_union":"pad-value"},"disposition":"accepted-direct-operation","effect_contract":"TSTORE","family":"TLSU","fault_contract":"ExecuteTileInstruction","function":1,"legality_handler":"TileOperandsLegal_TSTORE","name":"TSTORE","operands":[{"field":"address","role":"base-address"},{"field":"scalar0","role":"row-stride-bytes"},{"field":"source0","role":"source"}],"restart_contract":"CompleteBundleAtWithAcceptedApplicabilityRules","semantic_handler":"TSTORE","state_effects":["operand:address:base-address","operand:scalar0:row-stride-bytes","operand:source0:source"]}],"classification":["memory-and-data-movement","regular"],"contract":{"block":["Local: BSTART.TSTORE DataType; optional B.DATR Layout; optional B.DIM; optional B.IOR; one source B.IOT; BSTOP","Shared: BSTART.TSTORE DataType; optional B.DATR/B.DIM/B.IOR; one source B.IOS with a nonzero consumer PE_MASK; optional B.SUBVIEW; BSTOP"],"block_composition":["The Local form uses TLSU Function 1, exactly one terminating source B.IOT, at most one B.IOR, and no B.IOS.","The Shared form uses canonical TLSU Function 1, exactly one source B.IOS, at most one B.IOR, no B.IOT, and any nonzero consumer PE_MASK; optional B.SUBVIEW supplies the only partial-source range.","The Local CUBE form uses Function 1, explicit B.DATR M322ND, M162ND, or N82ND with DTYPE_NONE, positive effective LB0/LB1 and effective LB2=1 for Normal CUBE, and one persistent source B.IOT."],"canonical_assembly":["TSTORE <bundle operands>"],"defaults":["DataType is explicit in BSTART.TSTORE. Omitted B.DATR selects ordinary NORM layout. Ordinary and Shared forms require PadValue zero; Local CUBE codes 24 through 26 require DTYPE_NONE, accept all four PadValue encodings, and ignore physical padding while storing only valid elements.","Omitted LB0, LB1, and LB2 each have effective value one. The resolved dimensions are checked against the source descriptor; omission does not inherit its shape.","An unallocated, pending, or incomplete Shared source remains waiting and produces no GM, binding-consumption, or descriptor effect.","Omitted B.IOR supplies base zero. Ordinary forms use resolved Col and CUBE forms use LB0 valid columns to derive dense byte row stride as ceil(columns * element_bits / 8). An encoded zero selector is present and supplies the real zero GPR value, so an explicitly encoded zero stride aliases rows."],"encoding_class":"selector-encoded-block-operation","examples":["BSTART.TSTORE U8; B.DIM LB0, 64; B.DIM LB1, 8; B.DIM LB2, 64; B.IOR a0, a1; B.IOT T1, mask=1111, last; BSTOP","BSTART.TSTORE FP16; B.IOS S7, mask=0011; B.SUBVIEW 0, a0, 0, 7; BSTOP"],"exceptions":["A malformed binding stream, missing dimensions, unsupported DataType, non-row-major source, undefined Local source element, invalid source encoding, or mismatched source geometry raises Fault_TileLegality before effects. An unpublished or not-whole-ready Shared source waits without fault or effect.","For Normal TSTORE, a memory translation, permission, or alignment fault stops the request at the first fault; prior GM writes and memory events may remain visible. Atomic Function 1 TSTORE preflights the complete selected-PE footprint and produces no Atomic effects on a failed preflight."],"field_contracts":{"DataType":{"ref":"PTO-FIELD-BLOCK-DATATYPE"}},"field_zero_meanings":{"B.IOR.RegSrc0":"An encoded zero GPR supplies base address zero; omission also defaults the base to zero but remains a distinct schema state.","B.IOR.RegSrc1":"An encoded zero GPR supplies row stride zero; omission defaults the stride to the dense byte row width derived from resolved Col and DataType.","B.IOS.PE_MASK":"0000 is a strict no-op before schema, descriptor, GPR, memory, fault, or source-consumption effects."},"legality":["TSTORE is selected by TLSU Function 1 and has no standalone opcode.","DataType accepts 0..14, 16..20, and 24..28; all other codes are reserved before effects.","The completed block has exactly one source domain. Function 1 accepts one Local B.IOT or one Shared B.IOS; Shared source access requires whole-parent readiness and publication.","Shared PE_MASK selects participating consumer PEs and never infers quarter selection. B.SUBVIEW is the explicit source range mechanism.","ValidCol and ValidRow are nonzero, ValidCol does not exceed physical Col, and the resolved valid rectangle fits the persistent source descriptor.","The ND2M32 and M322ND Local conversion forms admit FP64, S64, and U64 using the #371 double-CELL mapping. ND2N8 TLOAD also admits U64.","Normal Local NORM stores the top-left ValidRow by ValidCol rectangle of a matching RowMajor source. Effective Col bounds ValidCol and derives the omitted dense GM byte stride independently of source physical pitch.","Atomic Local NORM uses effective Col=1 when LB2 is omitted and requires explicit LB2 matching a multi-column source. Atomic CUBE uses explicit positive LB0/LB1 and absent LB2 under PTO-TSTORE-STRIDED-ATOMIC-RED-001."],"memory_effects":["Normal TSTORE writes every selected element in ValidRow x ValidCol at base + row * row_stride_bytes + column * element_size. Packed four-bit columns add floor(column / 2) to each byte-strided row base and select low/high by column parity.","Normal TSTORE accesses the selected-PE footprint element by element until the first fault; stores and memory events completed before that fault may remain visible. Atomic Function 1 TSTORE performs one intrinsic Atomic read-modify-write per active occurrence after complete per-PE preflight; occurrences after the first effect drain exactly once despite squash or abort."],"operands":[{"field":"source0","role":"Local Tile or absolute Shared S0..S63 source"},{"field":"address","role":"per-PE private-GPR GM base address"},{"field":"scalar0","role":"per-PE private-GPR byte row stride"}],"ordering":["Normal TSTORE snapshots the source payload, resolves the complete schema and dimensions, validates the source descriptor or temporary descriptor, then accesses each selected GM element until the first fault.","After successful Normal TSTORE completion, store beats have no architecture-defined relative order. Atomic Function 1 TSTORE uses GM atomic serialization for each exact target; no fixed order is imposed across distinct targets or PEs."],"standalone_opcode":false,"state_effects":["Reads one Local or published, whole-parent-ready Shared source without modifying its payload, descriptor, producer mask, readiness, or lifetime.","Normal TSTORE consumes the source binding through ordinary successful block completion. Atomic TSTORE delays captured source last-use until its active occurrences and the existing required-participant generation are complete.","A Shared source that is pending or incomplete causes no payload read and no GM effect."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-TILE-MODEL-MEMORY-LOAD-STORE","PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT","PTO-TILE-MODEL-MEMORY-ATOMIC-TSTORE"],"engine":"TLSU","id":"PTO-TILE-TSTORE","mnemonic":"TSTORE","summary":"Store one ordinary Local or Shared rectangle, or explicitly convert persistent Local CUBE storage into one GM rectangle.","surface":"tile"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
// NDF-BEGIN: PTO-TSTORE-MEMORY-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// Normal TSTORE MUST use B.IOR RegSrc1 as a byte row stride, MUST snapshot and
// preserve its Local or Shared source, MUST stop at the first memory fault,
// and MUST distinguish an omitted dense byte stride from an explicitly encoded
// zero stride. Stores completed before that fault MAY remain visible in GM and
// in the memory-event stream. Function 1 Shared access accepts any nonzero
// participating PE mask, and mask zero MUST have no architectural effect.
// Normal Local NORM MUST use effective LB0 and LB1 to select the top-left
// ValidRow by ValidCol rectangle of a RowMajor source with matching DataType.
// The rectangle MUST fit the source valid dimensions and its ValidCol MUST
// be no greater than effective LB2/Col, which determines the omitted dense
// GM byte stride independently of the Local source's physical pitch. Every
// selected source element MUST be defined and encoding-valid before any GM
// effect.
// Atomic Function 1 TSTORE uses the separate per-PE admission, preflight and
// irrevocable-drain contract in PTO-TSTORE-STRIDED-ATOMIC-RED-001.
// NDF-END: PTO-TSTORE-MEMORY-001
// NDF-BEGIN: PTO-TSTORE-CUBE-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// Normal CUBE TSTORE MUST require an exact persistent Matrix descriptor
// selected by M322ND, M162ND, or N82ND, MUST require positive effective
// LB0/LB1 and effective LB2=1, MUST stop at the first fault while storing its
// valid LB1 by LB0 GM elements, and MUST not modify source or
// padding. Atomic CUBE TSTORE uses PTO-TSTORE-STRIDED-ATOMIC-RED-001.
// NDF-END: PTO-TSTORE-CUBE-001
// NDF-BEGIN: PTO-TSTORE-STRIDED-ATOMIC-RED-001
// ndf: kind=contract level=L1 layer=tile status=accepted
// TLSU Function 1 TSTORE with B.DATR Canonicalize=1 MUST perform no-return,
// no-index per-element GM reductions: CMode 0..7 selects ADD, MIN, MAX, AND,
// OR, XOR, INC, DEC. Virtual aliases TSTORE.ATOMIC_ADD/MIN/MAX/AND/OR/XOR/INC/DEC
// MUST lower to this same BSTART.TSTORE plus B.DATR Canonicalize=1 and the
// corresponding CMode; they MUST NOT add a TileOp or TLSU Function.
// Canonicalize=0,CMode=0 remains Normal TSTORE. Codes
// 6/7 MUST reject at B.DATR except in the active atomic TSTORE context.
// Local B.IOT and whole-parent-published Shared B.IOS sources MUST use the
// existing source schema, PE-private base/byte stride, valid rectangle and
// Word-width AGU, including explicit zero and overlapping strides. Local
// NORM MUST use effective LB2 as physical Col, including Col=1 on omission.
// A multi-column Local NORM source MUST supply its physical Col explicitly.
// Local CUBE MUST use M322ND or M162ND, DTYPE_NONE, explicit LB0/LB1, absent LB2;
// CUBE_N8 MUST NOT be admitted. No IndexTile, return, new Function, implicit
// PE partition, fence, publication or source write is introduced.
// Dtype legality and numeric updates MUST use GMReductionOperationDataTypeLegal
// and GMReductionResult. Every active occurrence, including translated exact
// aliases, MUST contribute once in implementation-defined serialization order;
// mixed-size partial overlap remains fail-closed. Inactive/padded coordinates
// MUST NOT probe or update. PE_MASK=0 MUST retain strict no-effect precedence.
// Participating atomic TSTORE with B.CATR.atom=1 MUST fault TileLegality before
// effects; omitted B.CATR or atom=0 MUST retain intrinsic atomicity (A1).
// Before the first effect, a PE MUST snapshot its source and active set and
// preflight every read/write target, translation, permission and alignment.
// Admission MUST freeze operator, dtype, geometry, generation, source values,
// active coordinates, AGU results, validated targets and access context (B1).
// Old GM values MUST be sampled at each RMW, not at admission. Failed preflight
// MUST have zero atomic effects for that PE and MAY revalidate after recovery.
// An admitted request MAY cancel before its first effect; after any effect it
// MUST drain remaining occurrences exactly once despite squash/abort (B2).
// Repeated service MUST NOT repeat committed occurrences; new dynamic requests
// at the same PC MUST remain distinct. No Core4 rollback is introduced.
// If any Atomic TSTORE occurrence remains undrained, its real block-completion
// attempt MUST remain pending without a fault, header clear, or continuation
// advance. A later completion attempt MUST resume that same captured request
// occurrence and MUST NOT reissue committed effects. After the last occurrence
// drains, the existing block commit and post-commit trap path MUST run once.
// Normal TSTORE keeps its existing posted-completion behavior.
// Source capture/admission MUST NOT complete last-use. Existing .reuse and
// required-participant/generation completion MUST govern consumption (C1).
// Existing aq/rl/aqrl/far/trap completion paths remain applicable. Numeric ADD
// MUST follow PTO-GM-FLOATING-ADD-NUMERIC-001 for indexed and strided forms.
// NDF-END: PTO-TSTORE-STRIDED-ATOMIC-RED-001
readonly func TSTOREOperation() => TileOperation
begin
    return TileOperation_TSTORE;
end;
pure func TSTOREDataTypeLegal(code: bits(5)) => boolean
begin
    if !TileDataTypeEncodingValid(code as TileDataTypeEncoding) then
        return FALSE;
    end;
    let data_type = TileDataTypeFromEncoding(code as TileDataTypeEncoding);
    return TileRegularTLSUDataTypeSupported(data_type);
end;

readonly func TSTOREHandler() => TileSemanticHandler
begin
    return TileHandler_TSTORE;
end;

readonly func TSTOREGMAddress(
    base_address: Word,
    row: integer {0..65535},
    column: integer {0..65535},
    row_stride_bytes: Word,
    data_type: TileDataType) => Word
begin
    return TileElementAddress(
        base_address, row, column, row_stride_bytes, data_type);
end;

readonly func TSTOREDenseStride(
    columns: integer {0..65535}, data_type: TileDataType) => Word
begin
    return TileDenseRowBytes(columns, data_type);
end;

pure func TSTORESharedMaskLegal(
    function: integer {0..31}, pe_mask: bits(4)) => boolean
begin
    return SharedStorePEMaskLegal(function, pe_mask);
end;

pure func TSTOREZeroMaskNoEffect(
    pe_mask: bits(4)) => boolean
begin
    return pe_mask == Zeros{4};
end;

pure func TSTORECubeDimensionsLegal(
    lb0: integer {0..65535}, lb1: integer {0..65535},
    lb2: integer {0..65535}) => boolean
begin
    return lb0 != 0 && lb1 != 0 && lb2 == 1;
end;

func ExecuteTileStoreSnapshotProgress(tile: TileInfo, base_address: Word,
    row_stride_bytes: Word, request_pc: Word, memory_order: MemoryOrder,
    start_element: integer {0..32768},
    beat_budget: integer {0..32768},
    tracked: boolean, core: PTOModelCoreIdentity, pe: MemoryAgentId,
    obligation_slot: GMObligationIndex) => TileStoreProgressResult
begin
    BeginMemoryReplay(request_pc, MemoryShareability_IntraCore,
        MemoryRequestClass_Tile);
    var committed_beats : integer {0..32768} = 0;
    var next_element = start_element;
    var progress_budget_reached = FALSE;
    var logical_element : integer {0..32768} = 0;
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            if logical_element >= start_element &&
               !progress_budget_reached &&
               BundleExecutionMaskActiveAt(tile.layout,
                   row as integer {0..65535},
                   column as integer {0..65535}) then
                if beat_budget != 0 && committed_beats >= beat_budget then
                    progress_budget_reached = TRUE;
                else
                    let element = TileLogicalLinearIndex(tile,
                        row as integer {0..65535},
                        column as integer {0..65535});
                    let address = TileElementAddress(base_address,
                        row as integer {0..65535},
                        column as integer {0..65535}, row_stride_bytes,
                        tile.data_type);
                    let probe = ProbeTileMemoryAccess(address,
                        tile.data_type, TRUE);
                    if RaiseDataAccessFault(probe, address) then
                        FlushMemoryReplay();
                        return TileStoreProgress_Faulted;
                    end;
                    let translated = probe.translated_address;
                    let stored_value = StoreTileMemoryElement(address,
                        translated, tile.data_type,
                        TileMemoryStridedByteHighNibble(
                            column as integer {0..65535}, tile.data_type),
                        TileReadLogicalElement(tile, element));
                    RecordTileStoreEvent(translated,
                        TileMemoryElementBytes(tile.data_type), stored_value,
                        memory_order);
                    CommitMemoryReplayEffect();
                    next_element = (logical_element + 1)
                        as integer {0..32768};
                    committed_beats = (committed_beats + 1)
                        as integer {0..32768};
                    if tracked then
                        _GMObligations[[core]][[pe]][[obligation_slot]]
                            .progress_element = next_element;
                        MarkGMObligationIrrevocable(core, pe,
                            obligation_slot);
                    end;
                    if beat_budget != 0 &&
                       committed_beats >= beat_budget then
                        progress_budget_reached = TRUE;
                    end;
                end;
            end;
            logical_element = (logical_element + 1)
                as integer {0..32768};
        end;
    end;
    CompleteMemoryReplay();
    return if progress_budget_reached && next_element < logical_element then
        TileStoreProgress_Pending else TileStoreProgress_Completed;
end;

func ExecuteTileStoreSnapshot(tile: TileInfo, base_address: Word,
    row_stride_bytes: Word, request_pc: Word, memory_order: MemoryOrder,
    tracked: boolean, core: PTOModelCoreIdentity, pe: MemoryAgentId,
    obligation_slot: GMObligationIndex) => boolean
begin
    let result = ExecuteTileStoreSnapshotProgress(tile, base_address,
        row_stride_bytes, request_pc, memory_order, 0, 0, tracked, core, pe,
        obligation_slot);
    return result == TileStoreProgress_Completed;
end;

func TSTORE(base_address: Word, row_stride_bytes: Word, source: TileIndex)
begin
    // DOC-BEGIN: decode
    let tile = _Tiles[[source]];
    var source_contents_defined = tile.contents_defined;
    if _BundleExecutionMask.valid then
        source_contents_defined =
            TileElementwiseSourceContentsDefined(source);
    end;
    assert tile.allocated && source_contents_defined;
    // DOC-END: decode

    // DOC-BEGIN: operation
    TSTOREFromValue(base_address, row_stride_bytes, source, tile);
    // DOC-END: operation
end;
func TSTOREFromValue(base_address: Word, row_stride_bytes: Word, source: TileIndex,
    tile: TileInfo)
begin
    if TileLayoutIsCube(tile.layout) then
        assert TileCubeDescriptorLegal(tile);
    end;
    let request_pc = ReadBPC();
    let order = CurrentBundleMemoryOrder();
    let tracked = _CurrentMemoryOrigin == MemoryEventOrigin_Kernel &&
        _KernelInvocationActiveByCore[[_CurrentModelCore]] &&
        _CurrentKernelInvocation != 0 &&
        TileStoreHasActiveElements(tile, _BundleExecutionMask);
    if !tracked then
        let completed = ExecuteTileStoreSnapshot(tile,
            base_address, row_stride_bytes,
            request_pc, order, FALSE, _CurrentModelCore,
            _CurrentMemoryAgent, 0 as GMObligationIndex);
        return;
    end;
    let core = _CurrentModelCore;
    let pe = _CurrentMemoryAgent;
    let slot = RegisterKernelGMObligation(GMRequest_Tile,
        _BundleStartEncodedInstruction, request_pc, _BundleOperation,
        _BundleArgument, _BundleTileBindings, _BundleScalarBindings,
        _BundleSharedBindings, _BundleDimensions, source,
        TileStoreSourceGeneration(source), tile, _BundleExecutionMask,
        base_address, row_stride_bytes, order, TRUE, FALSE, FALSE,
        FALSE, TRUE);
    if VerificationGMProgressIsDeferred() &&
       TileStoreFootprintIsValidated(tile, base_address, row_stride_bytes,
           _BundleExecutionMask) then
        ResolveGMObligationFaultRisk(core, pe, slot);
        MarkGMObligationCapturedTStoreProgress(core, pe, slot);
        return;
    end;
    let obligation = _GMObligations[[core]][[pe]][[slot]];
    IssueGMObligation(core, pe, slot);
    if ExecuteTileStoreSnapshot(tile, base_address, row_stride_bytes,
            request_pc, order, TRUE, core, pe, slot) then
        CompleteGMObligationForIdentity(core, pe, slot,
            obligation.invocation, obligation.identity);
    else
        FaultGMObligation(core, pe, slot);
    end;
end;

func TSTOREShared(base_addresses: CorePEWords,
                  row_stride_bytes: CorePEWords,
                  shared_tile_id: SharedTileID,
                  tile: TileInfo,
                  pe_mask: bits(4))
begin
    if pe_mask == Zeros{4} then return; end;
    assert tile.allocated;
    // PE_MASK selects consumer PEs. The first fault stops the request and
    // stores completed before it remain visible.
    var first_pe : integer {0..3} = 0;
    var last_pe : integer {0..3} = 3;
    if _CurrentPEContextValid then
        first_pe = _CurrentMemoryAgent as integer {0..3};
        last_pe = first_pe;
    end;
    for pe = first_pe to last_pe do
        let agent = pe as MemoryAgentId;
        if pe_mask[PTOPEMaskBitOfPEIdentity(agent)] == '1' then
            for row = 0 to tile.valid_rows - 1 looplimit 65536 do
                for column = 0 to tile.valid_columns - 1 looplimit 65536 do
                    let element = TileLogicalLinearIndex(tile,
                        row as integer {0..65535},
                        column as integer {0..65535});
                    let address = TileElementAddress(
                        base_addresses[[agent]], row as integer {0..65535},
                        column as integer {0..65535},
                        row_stride_bytes[[agent]], tile.data_type);
                    let probe = ProbeTileMemoryAccess(address,
                        tile.data_type, TRUE);
                    if RaiseDataAccessFault(probe, address) then return; end;
                    let translated = probe.translated_address;
                    let stored_value = StoreTileMemoryElement(
                        address, translated, tile.data_type,
                        TileMemoryStridedByteHighNibble(
                            column as integer {0..65535}, tile.data_type),
                        TileReadLogicalElement(tile, element));
                    RecordTileStoreEventForAgent(agent, translated,
                        TileMemoryElementBytes(tile.data_type), stored_value,
                        CurrentBundleMemoryOrder());
                end;
            end;
        end;
    end;
end;

func TSTORESharedPerPE(base_addresses: CorePEWords,
                       row_stride_bytes: CorePEWords,
                       per_pe_tiles: CorePETileInfos,
                       pe_mask: bits(4))
begin
    if pe_mask == Zeros{4} then return; end;
    var first_pe : integer {0..3} = 0;
    var last_pe : integer {0..3} = 3;
    if _CurrentPEContextValid then
        first_pe = _CurrentMemoryAgent as integer {0..3};
        last_pe = first_pe;
    end;
    for pe = first_pe to last_pe do
        let agent = pe as MemoryAgentId;
        if pe_mask[PTOPEMaskBitOfPEIdentity(agent)] == '1' then
            let tile = per_pe_tiles[[agent]];
            assert tile.allocated && tile.contents_defined;
            for row = 0 to tile.valid_rows - 1 looplimit 65536 do
                for column = 0 to tile.valid_columns - 1 looplimit 65536 do
                    let address = TileElementAddress(
                        base_addresses[[agent]], row as integer {0..65535},
                        column as integer {0..65535},
                        row_stride_bytes[[agent]], tile.data_type);
                    let probe = ProbeTileMemoryAccess(address,
                        tile.data_type, TRUE);
                    if RaiseDataAccessFault(probe, address) then return; end;
                    let translated = probe.translated_address;
                    let stored_value = StoreTileMemoryElement(
                        address, translated, tile.data_type,
                        TileMemoryStridedByteHighNibble(
                            column as integer {0..65535}, tile.data_type),
                        TileReadLogicalElement(tile,
                            TileLogicalLinearIndex(tile,
                                row as integer {0..65535},
                                column as integer {0..65535})));
                    RecordTileStoreEventForAgent(agent, translated,
                        TileMemoryElementBytes(tile.data_type), stored_value,
                        CurrentBundleMemoryOrder());
                end;
            end;
        end;
    end;
end;

func TSTOREAtomic(base_address: Word, row_stride_bytes: Word,
    source: TileIndex, source_generation: Word, tile: TileInfo) => boolean
begin
    let core = _CurrentModelCore;
    let pe = _CurrentMemoryAgent;
    let request_pc = ReadBPC();
    let order = CurrentBundleMemoryOrder();
    let existing = FindCurrentAtomicTStoreOccurrence();
    var slot: GMObligationIndex = 0;
    if existing >= 0 &&
       _GMObligations[[core]][[pe]][[existing as GMObligationIndex]]
           .captured_atomic_tstore then
        slot = existing as GMObligationIndex;
        if _GMObligations[[core]][[pe]][[slot]].state ==
           GMObligation_Cancelled then
            return TRUE;
        end;
        if _GMObligations[[core]][[pe]][[slot]].state ==
           GMObligation_Completed then
            return TRUE;
        end;
        if _GMObligations[[core]][[pe]][[slot]].state ==
           GMObligation_Validated then
            IssueGMObligation(core, pe, slot);
        end;
    else
        var active_elements = Zeros{PTO_MODEL_TILE_ELEMENTS};
        var translated_targets: TilePayload = EmptyTilePayload();
        var target_count: integer {0..PTO_MODEL_TILE_ELEMENTS} = 0;
        let (preflighted, selected_elements, selected_targets, selected_count) =
            PreflightAtomicTStore(tile, base_address, row_stride_bytes,
                _BundleExecutionMask);
        if !preflighted then
            return FALSE;
        end;
        active_elements = selected_elements;
        translated_targets = selected_targets;
        target_count = selected_count;
        let source_shared = BundleSharedBindingPhysicalCount() != 0;
        var source_payload_epoch = LocalTilePayloadGeneration(pe, source);
        if source_shared then
            let shared_record = SharedTileRecord(
                _BundleSharedBindings[[0]].shared_tile_id);
            source_payload_epoch = shared_record.payload_generation;
        end;
        var source_lifetime_ordinal: integer = 0;
        if !_KernelInvocationActiveByCore[[core]] ||
           _CurrentKernelInvocation == 0 ||
           _CurrentMemoryOrigin != MemoryEventOrigin_Kernel then
            if target_count != 0 then
                ExecuteAtomicTStoreDirect(tile, base_address,
                    row_stride_bytes, _BundleExecutionMask,
                    _BundleDataAttributes, order, active_elements,
                    translated_targets);
            end;
            return TRUE;
        end;
        let (source_capture_ready, captured_source_lifetime) =
            CaptureAtomicTStoreSourceLifetime(source_shared, source,
                source_payload_epoch);
        if !source_capture_ready then return FALSE; end;
        source_lifetime_ordinal = captured_source_lifetime;
        if existing >= 0 then
            slot = existing as GMObligationIndex;
        else
            slot = RegisterKernelGMObligation(GMRequest_Atomic,
                _BundleStartEncodedInstruction, request_pc, _BundleOperation,
                _BundleArgument, _BundleTileBindings, _BundleScalarBindings,
                _BundleSharedBindings, _BundleDimensions, source,
                source_generation, tile, _BundleExecutionMask, base_address,
                row_stride_bytes, order, TRUE, FALSE, FALSE, FALSE, TRUE);
            IssueGMObligation(core, pe, slot);
        end;
        _GMObligations[[core]][[pe]][[slot]].captured_atomic_tstore = TRUE;
        _GMObligations[[core]][[pe]][[slot]].descriptor = _BundleOperation;
        _GMObligations[[core]][[pe]][[slot]].bundle_argument = _BundleArgument;
        _GMObligations[[core]][[pe]][[slot]].bundle_tile_bindings =
            _BundleTileBindings;
        _GMObligations[[core]][[pe]][[slot]].bundle_scalar_bindings =
            _BundleScalarBindings;
        _GMObligations[[core]][[pe]][[slot]].bundle_shared_bindings =
            _BundleSharedBindings;
        _GMObligations[[core]][[pe]][[slot]].bundle_dimensions =
            _BundleDimensions;
        _GMObligations[[core]][[pe]][[slot]].source_tile = source;
        _GMObligations[[core]][[pe]][[slot]].source_generation =
            source_generation;
        _GMObligations[[core]][[pe]][[slot]].source_snapshot = tile;
        _GMObligations[[core]][[pe]][[slot]].atomic_tstore_source_shared =
            source_shared;
        _GMObligations[[core]][[pe]][[slot]].atomic_tstore_source_pe =
            if source_shared then 0 as MemoryAgentId else pe;
        _GMObligations[[core]][[pe]][[slot]]
            .atomic_tstore_source_payload_epoch = source_payload_epoch;
        _GMObligations[[core]][[pe]][[slot]]
            .atomic_tstore_source_lifetime_ordinal =
                source_lifetime_ordinal;
        _GMObligations[[core]][[pe]][[slot]].base_address = base_address;
        _GMObligations[[core]][[pe]][[slot]].row_stride_bytes =
            row_stride_bytes;
        _GMObligations[[core]][[pe]][[slot]].execution_mask =
            _BundleExecutionMask;
        _GMObligations[[core]][[pe]][[slot]].memory_order = order;
        _GMObligations[[core]][[pe]][[slot]]
            .atomic_tstore_data_attributes = _BundleDataAttributes;
        _GMObligations[[core]][[pe]][[slot]]
            .atomic_tstore_active_elements = active_elements;
        _GMObligations[[core]][[pe]][[slot]]
            .atomic_tstore_committed_elements =
                Zeros{PTO_MODEL_TILE_ELEMENTS};
        _GMObligations[[core]][[pe]][[slot]]
            .atomic_tstore_translated_targets = translated_targets;
        _GMObligations[[core]][[pe]][[slot]]
            .atomic_tstore_target_count =
                target_count as integer {0..32768};
        _GMObligations[[core]][[pe]][[slot]]
            .atomic_tstore_committed_count = 0;
        _GMObligations[[core]][[pe]][[slot]]
            .atomic_tstore_finalization_pending = TRUE;
        ResolveGMObligationFaultRisk(core, pe, slot);
        IssueGMObligation(core, pe, slot);
    end;
    if _GMObligations[[core]][[pe]][[slot]]
           .atomic_tstore_target_count == 0 then
        let obligation = _GMObligations[[core]][[pe]][[slot]];
        CompleteGMObligationForIdentity(core, pe, slot,
            obligation.invocation, obligation.identity);
        return TRUE;
    end;
    if VerificationGMProgressIsDeferred() then return TRUE; end;
    let result = ExecuteAtomicTStoreSnapshotProgress(core, pe, slot,
        _VerificationGMProgressBeatBudget);
    let obligation = _GMObligations[[core]][[pe]][[slot]];
    if result == TileStoreProgress_Completed then
        CompleteGMObligationForIdentity(core, pe, slot,
            obligation.invocation, obligation.identity);
    end;
    return TRUE;
end;
