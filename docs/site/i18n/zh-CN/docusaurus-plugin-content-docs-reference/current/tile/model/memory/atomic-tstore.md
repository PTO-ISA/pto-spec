<!-- GENERATED FROM: asl/tile/model/memory/atomic-tstore.asl -->
# Atomic Tstore

**Normative ASL source:** `asl/tile/model/memory/atomic-tstore.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-TILE-MODEL-MEMORY-ATOMIC-TSTORE}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-model-memory-atomic-tstore-purpose role=purpose-scope -->
## 用途与范围

本单元把带步长的原子 `TSTORE` 实现为经过预检的逐元素全局内存归约序列。

<!-- PTO-READER-BLOCK: tile-model-memory-atomic-tstore-concepts role=concepts-state -->
## 概念与状态

预检在任何原子效果发生前记录执行掩码选中的全部翻译目标。推进阶段随后使用捕获的 Tile 快照，并精确记录已提交的元素。

<!-- PTO-READER-BLOCK: tile-model-memory-atomic-tstore-rules role=rules-interactions -->
## 规则与交互

`ExecuteAtomicTStoreSnapshotProgress` 读取旧值、计算所选归约、存入新值、把义务标记为不可撤销，并记录一个原子事件。完成后，收尾逻辑更新 occurrence 和源生命周期状态。

<!-- PTO-READER-BLOCK: tile-model-memory-atomic-tstore-boundaries role=boundaries -->
## 架构边界

预检故障不会产生原子存储。一旦某元素提交，后续推进不能回滚它；重试会跳过已记录的提交元素并保持请求身份。

<!-- PTO-READER-BLOCK: tile-model-memory-atomic-tstore-example role=example-usage -->
## 非规范阅读示例

如果 beat 预算为一，一个两元素义务先提交第一个活动元素并返回 pending。下一次推进从已记录位置继续并完成第二个元素。

<!-- PTO-READER-BLOCK: tile-model-memory-atomic-tstore-related role=related-owners-navigation -->
## 相关所有者

- [相关所有者](load-store.md) 定义原子 `TSTORE` 复用的普通 Tile 存储寻址和推进约定。
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/tile/model/memory/atomic-tstore.asl -->
```asl
// PTO-UNIT: {"id":"PTO-TILE-MODEL-MEMORY-ATOMIC-TSTORE","surface":"tile","classification":["model","memory","atomic-tstore"],"depends_on":["PTO-ARCH-MEMORY-MODEL-ATOMIC-TSTORE-OBLIGATIONS","PTO-ARCH-MEMORY-MODEL-ATOMICITY","PTO-ARCH-MEMORY-MODEL-FAULT-PRECISION","PTO-ARCH-MEMORY-MODEL-GM-OBLIGATIONS","PTO-BLOCK-MODEL-OPERANDS-PORTABLE-CARRIERS","PTO-BLOCK-MODEL-STATE-ATOMIC-TSTORE-SOURCE-LIFETIME","PTO-BLOCK-MODEL-STATE-SOURCE-LIFETIME","PTO-TILE-MODEL-MEMORY-GM-ATOM-RED","PTO-TILE-MODEL-MEMORY-LOAD-STORE"]}
func PreflightAtomicTStore(tile: TileInfo, base_address: Word,
    row_stride_bytes: Word, execution_mask: BundleExecutionMaskBinding)
    => (boolean, bits(PTO_MODEL_TILE_ELEMENTS), TilePayload,
        integer {0..PTO_MODEL_TILE_ELEMENTS})
begin
    var selected_elements = Zeros{PTO_MODEL_TILE_ELEMENTS};
    var selected_targets: TilePayload = EmptyTilePayload();
    var selected_count: integer {0..PTO_MODEL_TILE_ELEMENTS} = 0;
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            let active = if execution_mask.valid then
                BundleExecutionMaskActiveAt(tile.layout,
                    row as integer {0..65535},
                    column as integer {0..65535})
                else TRUE;
            if active then
                let element = TileLogicalLinearIndex(tile,
                    row as integer {0..65535},
                    column as integer {0..65535});
                let address = TileElementAddress(base_address,
                    row as integer {0..65535},
                    column as integer {0..65535}, row_stride_bytes,
                    tile.data_type);
                let read_probe = ProbeTileMemoryAccess(address,
                    tile.data_type, FALSE);
                if RaiseDataAccessFault(read_probe, address) then
                    return (FALSE, selected_elements, selected_targets,
                        selected_count);
                end;
                let write_probe = ProbeTileMemoryAccess(address,
                    tile.data_type, TRUE);
                if RaiseDataAccessFault(write_probe, address) then
                    return (FALSE, selected_elements, selected_targets,
                        selected_count);
                end;
                if read_probe.translated_address !=
                   write_probe.translated_address then
                    SetFault(Fault_DataPage, address);
                    return (FALSE, selected_elements, selected_targets,
                        selected_count);
                end;
                selected_elements[element] = '1';
                selected_targets[[element]] = read_probe.translated_address;
                selected_count = (selected_count + 1)
                    as integer {0..PTO_MODEL_TILE_ELEMENTS};
            end;
        end;
    end;
    return (TRUE, selected_elements, selected_targets, selected_count);
end;

func ExecuteAtomicTStoreSnapshotProgress(core: PTOModelCoreIdentity,
    pe: MemoryAgentId, obligation_slot: GMObligationIndex,
    beat_budget: integer {0..32768}) => TileStoreProgressResult
begin
    let obligation = _GMObligations[[core]][[pe]][[obligation_slot]];
    let tile = obligation.source_snapshot;
    let data_type = tile.data_type;
    let operation = GMReductionOperationForTStoreMode(
        obligation.atomic_tstore_data_attributes.comparison_mode);
    let element_bytes = TileMemoryElementBytes(data_type);
    let start_element = obligation.progress_element;
    var committed_this_call: integer {0..32768} = 0;
    var budget_reached = FALSE;
    var logical_element: integer {0..32768} = 0;
    BeginMemoryReplay(obligation.instruction_pc,
        MemoryShareability_IntraCore, MemoryRequestClass_Tile);
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(tile,
                row as integer {0..65535},
                column as integer {0..65535});
            if logical_element >= start_element && !budget_reached &&
               obligation.atomic_tstore_active_elements[element] == '1' &&
               obligation.atomic_tstore_committed_elements[element] == '0' then
                if beat_budget != 0 && committed_this_call >= beat_budget then
                    budget_reached = TRUE;
                else
                    let original_address = TileElementAddress(
                        obligation.base_address,
                        row as integer {0..65535},
                        column as integer {0..65535},
                        obligation.row_stride_bytes, data_type);
                    let translated_address =
                        obligation.atomic_tstore_translated_targets[[element]];
                    let old_raw = LoadTranslatedUnsigned(translated_address,
                        element_bytes);
                    let old_value = DecodeTileMemoryElementRaw(old_raw,
                        data_type, FALSE);
                    let input_value = TileReadLogicalElement(tile, element);
                    let new_value = GMReductionResult(operation, data_type,
                        old_value, input_value);
                    let stored_value = StoreTileMemoryElement(
                        original_address, translated_address, data_type,
                        FALSE, new_value);
                    MarkGMObligationIrrevocable(core, pe, obligation_slot);
                    RecordTileAtomicEventForAgent(pe, translated_address,
                        element_bytes, old_raw,
                        NormalizeMemoryAccessValue(stored_value,
                            element_bytes),
                        obligation.memory_order, TRUE);
                    CommitMemoryReplayEffect();
                    _GMObligations[[core]][[pe]][[obligation_slot]]
                        .atomic_tstore_committed_elements[element] = '1';
                    _GMObligations[[core]][[pe]][[obligation_slot]]
                        .atomic_tstore_committed_count =
                        (_GMObligations[[core]][[pe]][[obligation_slot]]
                            .atomic_tstore_committed_count + 1)
                            as integer {0..32768};
                    _GMObligations[[core]][[pe]][[obligation_slot]]
                        .progress_element = (logical_element + 1)
                            as integer {0..32768};
                    committed_this_call = (committed_this_call + 1)
                        as integer {0..32768};
                    if beat_budget != 0 &&
                       committed_this_call >= beat_budget then
                        budget_reached = TRUE;
                    end;
                end;
            end;
            logical_element = (logical_element + 1)
                as integer {0..32768};
        end;
    end;
    CompleteMemoryReplay();
    return if _GMObligations[[core]][[pe]][[obligation_slot]]
        .atomic_tstore_committed_count <
        _GMObligations[[core]][[pe]][[obligation_slot]]
            .atomic_tstore_target_count then TileStoreProgress_Pending
        else TileStoreProgress_Completed;
end;

func ExecuteAtomicTStoreDirect(tile: TileInfo, base_address: Word,
    row_stride_bytes: Word, execution_mask: BundleExecutionMaskBinding,
    data_attributes: BundleDataAttributes, memory_order: MemoryOrder,
    active_elements: bits(PTO_MODEL_TILE_ELEMENTS),
    translated_targets: TilePayload)
begin
    let data_type = tile.data_type;
    let operation = GMReductionOperationForTStoreMode(
        data_attributes.comparison_mode);
    let element_bytes = TileMemoryElementBytes(data_type);
    BeginMemoryReplay(ReadBPC(), MemoryShareability_IntraCore,
        MemoryRequestClass_Tile);
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            if (!execution_mask.valid ||
                active_elements[TileLogicalLinearIndex(tile,
                    row as integer {0..65535},
                    column as integer {0..65535})] == '1') then
                let element = TileLogicalLinearIndex(tile,
                    row as integer {0..65535},
                    column as integer {0..65535});
                let original_address = TileElementAddress(
                    base_address, row as integer {0..65535},
                    column as integer {0..65535}, row_stride_bytes,
                    data_type);
                let translated_address = translated_targets[[element]];
                let old_raw = LoadTranslatedUnsigned(translated_address,
                    element_bytes);
                let old_value = DecodeTileMemoryElementRaw(old_raw,
                    data_type, FALSE);
                let input_value = TileReadLogicalElement(tile, element);
                let new_value = GMReductionResult(operation, data_type,
                    old_value, input_value);
                let stored_value = StoreTileMemoryElement(original_address,
                    translated_address, data_type, FALSE, new_value);
                RecordTileAtomicEvent(translated_address, element_bytes, old_raw,
                    NormalizeMemoryAccessValue(stored_value, element_bytes),
                    memory_order, TRUE);
                CommitMemoryReplayEffect();
            end;
        end;
    end;
    CompleteMemoryReplay();
end;

func FinalizeAtomicTStoreOccurrence(core: PTOModelCoreIdentity,
    pe: MemoryAgentId, obligation_slot: GMObligationIndex)
begin
    let obligation = _GMObligations[[core]][[pe]][[obligation_slot]];
    if !obligation.active || !obligation.captured_atomic_tstore ||
       obligation.state != GMObligation_Completed ||
       !obligation.atomic_tstore_finalization_pending then return; end;
    if obligation.atomic_tstore_source_lifetime_ordinal != 0 then
        CompleteBundleSourceLifetime(
            obligation.atomic_tstore_source_lifetime_ordinal);
    end;
    RetireAtomicTStoreConsumerDependencies(
        obligation.bundle_tile_bindings, obligation.instruction_pc,
        obligation.execution_domain_token, pe);
    _GMObligations[[core]][[pe]][[obligation_slot]]
        .atomic_tstore_finalization_pending = FALSE;
end;
```
<!-- GENERATED-ASL-END: unit -->
