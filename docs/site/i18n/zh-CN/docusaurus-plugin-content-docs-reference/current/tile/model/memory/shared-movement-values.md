<!-- GENERATED FROM: asl/tile/model/memory/shared-movement-values.asl -->
# Shared Movement Values

**Normative ASL source:** `asl/tile/model/memory/shared-movement-values.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT-VALUES}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-purpose role=purpose-scope -->
## 用途与范围

本单元从 Shared Tile、按 PE 的 Tile 快照或 GMOV 源快照构造分离的 Local 值。

<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-concepts role=concepts-state -->
## 概念与状态

`SharedTileElementRegion` 把元素映射到四个容量区域之一。Shared 到 Local 路径保留描述符形状，并把载荷值复制到调用者提供的输出目标。

<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-rules role=rules-interactions -->
## 规则与交互

`TMOVSharedToLocalToValue` 读取已发布的 Shared Tile。没有有效当前 PE 上下文时，按 PE 形式扫描掩码选中的四个 PE 快照。有有效当前 PE 上下文时，它把扫描范围缩小到当前 PE，并且仅在该 PE 的掩码位被设置时复制对应快照。在两种情况下，掩码 `1111` 都把结果内容和有效区域标记为已定义；`GMOVFromSourceTileToValue` 复制载荷和已定义状态。

<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-boundaries role=boundaries -->
## 架构边界

零 PE 掩码返回未改变的目的值。调用者在运行这些辅助函数前确认分配、发布、描述符匹配和合法源 generation。

<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-example role=example-usage -->
## 非规范阅读示例

没有当前 PE 上下文时，掩码 `1111` 合并全部四个匹配快照。当前 PE 上下文为 PE2 时，同一掩码只复制 PE2 快照，但仍把结果标记为已定义；当前上下文选择已经把执行范围缩小到该 PE。

<!-- PTO-READER-BLOCK: tile-model-memory-shared-movement-values-related role=related-owners-navigation -->
## 相关所有者

- [相关所有者](shared-movement-types.md) 定义按 PE 快照使用的容器类型。
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/tile/model/memory/shared-movement-values.asl -->
```asl
// PTO-UNIT: {"id":"PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT-VALUES","surface":"tile","classification":["model","memory","shared-movement-values"],"depends_on":["PTO-TILE-MODEL-MEMORY-SHARED-MOVEMENT-TYPES","PTO-TILE-MODEL-STATE-SHARED-REGISTERS","PTO-TILE-MODEL-STATE-TYPES","PTO-TILE-MODEL-LEGALITY-DTYPE-LAYOUT"]}
readonly func SharedTileElementRegion(tile: TileInfo,
                                  element: PackedTileElementIndex)
                                  => integer {0..3}
begin
    let bit_offset: integer = element * TileElementBits(tile.data_type);
    let byte_offset: integer = bit_offset DIVRM 8;
    assert byte_offset < tile.capacity_bytes;
    return ((byte_offset * 4) DIVRM tile.capacity_bytes)
        as integer {0..3};
end;

readonly func CopySharedTilePackedRowSlack(
    destination: TileInfo, source: TileInfo,
    source_offset: PackedTileElementIndex) => TileInfo
begin
    if !TilePackedRowsHavePhysicalSlack(destination) then
        return destination;
    end;
    var result = destination;
    for row = 0 to destination.rows - 1 looplimit 65536 do
        let index = TilePackedRowSlackIndex(destination,
            row as integer {0..65535});
        let source_index = (source_offset + index) as PackedTileElementIndex;
        result = TileInfoWithPackedRowSlack(result,
            row as integer {0..65535},
            TileReadLogicalElement(source, source_index),
            TileLogicalElementDefined(source, source_index));
    end;
    return result;
end;

readonly func SharedTileValidDefinedCount(tile: TileInfo)
    => integer {0..524288}
begin
    var count: integer {0..524288} = 0;
    for row = 0 to tile.valid_rows - 1 looplimit 65536 do
        for column = 0 to tile.valid_columns - 1 looplimit 65536 do
            let element = TileLogicalLinearIndex(tile,
                row as integer {0..65535}, column as integer {0..65535});
            if TileLogicalElementDefined(tile, element) then
                count = (count + 1) as integer {0..524288};
            end;
        end;
    end;
    return count;
end;
```
<!-- GENERATED-ASL-END: unit -->
