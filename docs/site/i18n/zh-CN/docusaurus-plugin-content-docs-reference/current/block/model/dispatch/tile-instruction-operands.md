<!-- GENERATED FROM: asl/block/model/dispatch/tile-instruction-operands.asl -->
# Tile Instruction Operands

**Normative ASL source:** `asl/block/model/dispatch/tile-instruction-operands.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-BLOCK-MODEL-DISPATCH-TILE-INSTRUCTION-OPERANDS}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: block-model-dispatch-tile-instruction-operands-purpose role=purpose-scope -->
## 用途与范围

本单元把已校验的指令束转换为 Tile 指令处理器所需的扁平操作数记录。指令束把操作数分散在若干头部命令中：Tile 绑定（`B.IOT`）、标量绑定（`B.IOR`）、维度（`B.DIM`）和数据属性（`B.DATR`）。`BundleTileInstructionOperands` 把它们汇集为一个 `TileInstructionOperands` 值。

目标解析之后，Tile 执行所有者的通用路径会调用它；CUBE 矩阵所有者中的 TMATMUL 处理器以及矩阵后处理所有者也会调用它。

<!-- PTO-READER-BLOCK: block-model-dispatch-tile-instruction-operands-concepts role=concepts-state -->
## 概念与可见状态

- 目标按绑定顺序填入 `destination0` 到 `destination2`。
- 源按绑定顺序填入 `source0` 到 `source8`，每个绑定内部 `source0` 先于 `source1`。
- B.IOR 槽位是第一个标量绑定的三个源选择子之一，即 `RegSrc0` 到 `RegSrc2`。
- 记录从 `DefaultTileInstructionOperands` 开始，因此本单元未设置的字段保持默认值。

本单元读取绑定、维度、数据属性、执行掩码、定点属性以及 `B.IOR` 指定的 GPR。它不写入架构状态，只有出现第四个目标时会引发 `Fault_TileLegality`。

<!-- PTO-READER-BLOCK: block-model-dispatch-tile-instruction-operands-rules role=rules-interactions -->
## 规则与交互

本单元按以下步骤填充记录。

1. Tile 源按跨越所有绑定的连续序号编号。当执行掩码是谓词 Tile 时，序号等于掩码 `predicate_source_ordinal` 的源被跳过。因此该掩码不是算术操作数。
2. 对于 `TGPR2T`，`source0` 到 `source3` 被两个标量绑定中的四个 GPR 选择子覆盖。
3. 标量输入按固定顺序取自 B.IOR 槽位：`address`，然后 `scalar0`，然后 `diagonal`，然后 `flag0`。`BundleOperationGPRInputSlot` 为操作中存在的每个字段分配下一个空闲槽位。`diagonal` 按有符号值读取，只有寄存器等于 1 时 `flag0` 才为真。
4. 对于带定点属性的矩阵操作，当其模式使用标量时，后量化参数和 leaky-ReLU 参数从槽位 0 起依次占用后续槽位。
5. 维度在符合各字段范围时成为 `natural0`、`natural1`、`positive0` 到 `positive2`、`byte_count` 和 `sort_width`。
6. `selected_byte` 来自填充字段，`comparison` 来自比较模式，`numeric_control` 来自舍入模式和饱和位。

设计要点：ASL 注释指出，可选标量字段按一种架构顺序紧密打包到 `RegSrc0` 到 `RegSrc2`。只有 `scalar0` 的操作从槽位 0 读取它；同时有 `address` 和 `scalar0` 的操作从槽位 0 和 1 读取它们。不会为缺失的字段留出空槽位。

设计要点：没有标量绑定时，`TLOAD` 和 `TSTORE` 仍会获得行步长。它是 `TileDenseRowBytes` 给出的紧密字节间距，使用解析后的物理列数和操作数据类型。因此省略该绑定表示“紧密排列的行”，而不是步长为零。对于其他带 `address` 的操作，省略的 `scalar0` 取维度 2。

设计要点：原始寄存器值的范围检查更早进行，即在指令束提交预检期间。ASL 注释说明，有符号的 `diagonal` 与布尔的 `flag0` 只有在预检证明其在范围内之后才会被转换。

<!-- PTO-READER-BLOCK: block-model-dispatch-tile-instruction-operands-boundaries role=boundaries -->
## 架构边界

本单元不校验指令束形状，不分配目标，也不执行操作。封闭 schema 和 GPR 值检查先于它进行。操作具有哪些操作数字段由 Tile 模型中的 `TileOperandPresent` 定义。`TCI` 的 `CUBE` 形式在 Tile 执行所有者中单独读取其步长值，因此这里不为它设置 `flag0`。

<!-- PTO-READER-BLOCK: block-model-dispatch-tile-instruction-operands-example role=example-usage -->
## 非规范阅读示例

本示例只用于演示当前 ASL 所有者，不替代规范操作。

某 `TLOAD` 指令束有一个带目标的 `B.IOT`，以及一个 `RegSrc0` 为 GPR 5、`RegSrc1` 为 GPR 6 的 `B.IOR`。`TLOAD` 具有 `address` 和 `scalar0`，因此 `address` 通过槽位 0 从 GPR 5 读取，`scalar0` 通过槽位 1 从 GPR 6 读取。如果同一指令束没有 `B.IOR`，`address` 保持默认值零，`scalar0` 为紧密行间距。对于 64 个物理列的 FP16，这是 128 字节。

<!-- PTO-READER-BLOCK: block-model-dispatch-tile-instruction-operands-related role=related-owners-navigation -->
## 相关所有者

- [Tile execution](tile-execution.md) 在通用路径上调用本单元。
- [Scalar schema](scalar-schema.md) 定义槽位顺序与 GPR 值合法性。
- [Execution-mask schema](execution-mask-schema.md) 定义谓词源序号。
- [Tile model types](../../../tile/model/state/types.md) 定义默认操作数记录。
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/block/model/dispatch/tile-instruction-operands.asl -->
```asl
// PTO-UNIT: {"id":"PTO-BLOCK-MODEL-DISPATCH-TILE-INSTRUCTION-OPERANDS","surface":"block","classification":["model","dispatch","tile-instruction-operands"],"depends_on":["PTO-BLOCK-MODEL-DISPATCH-COMMAND-DATA-ATTRIBUTES","PTO-BLOCK-MODEL-DISPATCH-EXECUTION-MASK-SCHEMA","PTO-BLOCK-MODEL-DISPATCH-SCALAR-SCHEMA","PTO-BLOCK-MODEL-OPERANDS-SUBVIEW-DESCRIPTOR","PTO-TILE-MODEL-DEFINEDNESS-ELEMENTS","PTO-TILE-MODEL-EXECUTION-UNARY","PTO-TILE-MODEL-LEGALITY-MEMORY-SCHEMA","PTO-TILE-MODEL-MEMORY-LOAD-STORE"]}
func BundleTileInstructionOperands(
    operation: integer {0..PTO_TILE_OPERATION_COUNT-1})
    => TileInstructionOperands
begin
    var operands = DefaultTileInstructionOperands();
    var destination_count: integer = 0;
    var source_count: integer = 0;
    var tile_source_ordinal: integer {0..31} = 0;
    for binding = 0 to PTO_BUNDLE_TILE_BINDING_COUNT - 1 do
        if _BundleTileBindings[[binding]].valid then
            if _BundleTileBindings[[binding]].destination_valid then
                if destination_count == 0 then
                    operands.destination0 =
                        _BundleTileBindings[[binding]].destination;
                elsif destination_count == 1 then
                    operands.destination1 =
                        _BundleTileBindings[[binding]].destination;
                elsif destination_count == 2 then
                    operands.destination2 =
                        _BundleTileBindings[[binding]].destination;
                else
                    SetFault(Fault_TileLegality, ReadTPC());
                    return operands;
                end;
                destination_count = destination_count + 1;
            end;
            if _BundleTileBindings[[binding]].source0_valid then
                if !_BundleExecutionMask.valid ||
                   _BundleExecutionMask.carrier != BundleExecutionMask_PredicateTile ||
                   tile_source_ordinal !=
                       _BundleExecutionMask.predicate_source_ordinal then
                    case source_count of
                        when 0 => operands.source0 = BundleTileSourceIndex(binding as BundleTileBindingIndex, FALSE);
                        when 1 => operands.source1 = BundleTileSourceIndex(binding as BundleTileBindingIndex, FALSE);
                        when 2 => operands.source2 = BundleTileSourceIndex(binding as BundleTileBindingIndex, FALSE);
                        when 3 => operands.source3 = BundleTileSourceIndex(binding as BundleTileBindingIndex, FALSE);
                        when 4 => operands.source4 = BundleTileSourceIndex(binding as BundleTileBindingIndex, FALSE);
                        when 5 => operands.source5 = BundleTileSourceIndex(binding as BundleTileBindingIndex, FALSE);
                        when 6 => operands.source6 = BundleTileSourceIndex(binding as BundleTileBindingIndex, FALSE);
                        when 7 => operands.source7 = BundleTileSourceIndex(binding as BundleTileBindingIndex, FALSE);
                        when 8 => operands.source8 = BundleTileSourceIndex(binding as BundleTileBindingIndex, FALSE);
                        otherwise => unreachable;
                    end;
                    source_count = source_count + 1;
                end;
                tile_source_ordinal = (tile_source_ordinal + 1) as integer {0..31};
            end;
            if _BundleTileBindings[[binding]].source1_valid then
                if !_BundleExecutionMask.valid ||
                   _BundleExecutionMask.carrier != BundleExecutionMask_PredicateTile ||
                   tile_source_ordinal !=
                       _BundleExecutionMask.predicate_source_ordinal then
                    case source_count of
                        when 0 => operands.source0 = BundleTileSourceIndex(binding as BundleTileBindingIndex, TRUE);
                        when 1 => operands.source1 = BundleTileSourceIndex(binding as BundleTileBindingIndex, TRUE);
                        when 2 => operands.source2 = BundleTileSourceIndex(binding as BundleTileBindingIndex, TRUE);
                        when 3 => operands.source3 = BundleTileSourceIndex(binding as BundleTileBindingIndex, TRUE);
                        when 4 => operands.source4 = BundleTileSourceIndex(binding as BundleTileBindingIndex, TRUE);
                        when 5 => operands.source5 = BundleTileSourceIndex(binding as BundleTileBindingIndex, TRUE);
                        when 6 => operands.source6 = BundleTileSourceIndex(binding as BundleTileBindingIndex, TRUE);
                        when 7 => operands.source7 = BundleTileSourceIndex(binding as BundleTileBindingIndex, TRUE);
                        when 8 => operands.source8 = BundleTileSourceIndex(binding as BundleTileBindingIndex, TRUE);
                        otherwise => unreachable;
                    end;
                    source_count = source_count + 1;
                end;
                tile_source_ordinal = (tile_source_ordinal + 1) as integer {0..31};
            end;
        end;
    end;
    if TileOperationOfIndex(operation) == TileOperation_TGPR2T then
        operands.source0 = _BundleScalarBindings[[0]].source0 as TileIndex;
        operands.source1 = _BundleScalarBindings[[0]].source1 as TileIndex;
        operands.source2 = _BundleScalarBindings[[0]].source2 as TileIndex;
        operands.source3 = _BundleScalarBindings[[1]].source0 as TileIndex;
    end;
    // B.IOR inputs are resolved in one architectural order so that optional
    // fields pack densely into RegSrc0..RegSrc2.  TLOAD/TSTORE retain their
    // omission-only dense-row stride default.
    if TileOperandPresent(operation, TileOperand_address) then
        if _BundleScalarBindings[[0]].valid then
            operands.address = ReadReg5(
                BundleOperationGPRInputSelector(
                    BundleOperationGPRInputSlot(
                        operation, TileOperand_address) as integer {0..2}));
        end;
    end;
    if TileOperandPresent(operation, TileOperand_scalar0) then
        if _BundleScalarBindings[[0]].valid then
            operands.scalar0 = ReadReg5(
                BundleOperationGPRInputSelector(
                    BundleOperationGPRInputSlot(
                        operation, TileOperand_scalar0) as integer {0..2}));
        elsif TileOperationOfIndex(operation) == TileOperation_TLOAD ||
              TileOperationOfIndex(operation) == TileOperation_TSTORE then
            // Regular TLSU omission derives a byte pitch from the resolved
            // physical column count and transfer data type. TPREFETCH retains
            // its separately owned logical-element stride contract.
            let is_tstore = TileOperationOfIndex(operation) ==
                TileOperation_TSTORE;
            let columns = if is_tstore &&
                CurrentBundleTileLayout() == TileLayout_RowMajor &&
                _Tiles[[operands.source0]].layout == TileLayout_RowMajor then
                    BundleEffectiveTStoreColumns()
                else BundleDestinationPhysicalColumns(
                    is_tstore, operands.source0);
            operands.scalar0 = TileDenseRowBytes(
                columns,
                TileDataTypeFromEncoding(
                    CurrentBundleTileOperationDataTypeCode()
                        as TileDataTypeEncoding));
        elsif TileOperandPresent(operation, TileOperand_address) then
            operands.scalar0 = _BundleDimensions[[2]];
        end;
    end;
    if TileOperandPresent(operation, TileOperand_diagonal) then
        if _BundleScalarBindings[[0]].valid then
            let raw = ReadReg5(
                BundleOperationGPRInputSelector(
                    BundleOperationGPRInputSlot(
                        operation, TileOperand_diagonal) as integer {0..2}));
            // Raw conversion is performed only after the complete-bundle
            // preflight has proved the signed value lies in the ASL domain.
            operands.diagonal = SInt(raw) as integer {-65535..65535};
        end;
    end;
    if TileOperandPresent(operation, TileOperand_flag0) && !(TileOperationOfIndex(operation) == TileOperation_TCI && (CurrentBundleTileLayout() == TileLayout_CUBE_M16 || CurrentBundleTileLayout() == TileLayout_CUBE_M32)) then
        if _BundleScalarBindings[[0]].valid then
            let raw = ReadReg5(
                BundleOperationGPRInputSelector(
                    BundleOperationGPRInputSlot(
                        operation, TileOperand_flag0) as integer {0..2}));
            // Raw booleans accept exactly zero and one; legality is checked
            // before this constrained assignment during bundle commit.
            operands.flag0 = UInt(raw) == 1;
        end;
    end;
    // Matrix post-processing scalar descriptors consume the next dense B.IOR
    // slots after any mathematical scalar controls.  Matrix operations do not
    // currently have no mathematical scalar controls, so these are
    // RegSrc0/RegSrc1.
    if _BundleOperation.valid &&
       _BundleOperation.operation_class == BundleOperation_TileMatrix &&
       _BundleFixedPointAttributes.valid &&
       _BundleScalarBindings[[0]].valid then
        var post_slot: integer {0..2} = 0;
        if BundleFPATRModeUsesScalarParameter(
               _BundleFixedPointAttributes.pre_quant_mode) then
            operands.post_quant_param = ReadReg5(
                BundleOperationGPRInputSelector(post_slot));
            post_slot = (post_slot + 1) as integer {0..2};
        end;
        if BundleFPATRReluModeUsesScalarParameter(
               _BundleFixedPointAttributes.relu_mode) then
            operands.post_lrelu_param = ReadReg5(
                BundleOperationGPRInputSelector(post_slot));
        end;
    end;
    let dimension0 = UInt(_BundleDimensions[[0]]);
    let dimension1 = UInt(_BundleDimensions[[1]]);
    let dimension2 = UInt(_BundleDimensions[[2]]);
    if dimension0 <= 65535 then
        operands.natural0 = dimension0 as integer {0..65535};
        if dimension0 != 0 then
            operands.positive0 = dimension0 as integer {1..65535};
        end;
    end;
    if dimension1 <= 65535 then
        operands.natural1 = dimension1 as integer {0..65535};
        if dimension1 != 0 then
            operands.positive1 = dimension1 as integer {1..65535};
        end;
    end;
    if dimension2 >= 1 && dimension2 <= 65535 then
        operands.positive2 = dimension2 as integer {1..65535};
    end;
    if dimension0 <= 262144 then
        operands.byte_count = dimension0 as integer {0..262144};
    end;
    if dimension0 >= 1 && dimension0 <= 64 then
        operands.sort_width = dimension0 as integer {1..64};
    end;
    operands.selected_byte = UInt(_BundleDataAttributes.pad_value)
        as integer {0..3};
    case UInt(_BundleDataAttributes.comparison_mode) of
        when 0 => operands.comparison = TileComparison_EQ;
        when 1 => operands.comparison = TileComparison_NE;
        when 2 => operands.comparison = TileComparison_LT;
        when 3 => operands.comparison = TileComparison_GT;
        when 4 => operands.comparison = TileComparison_LE;
        when 5 => operands.comparison = TileComparison_GE;
        otherwise => operands.comparison = TileComparison_EQ;
    end;
    // Generic boolean operands are operation controls, not aliases of the
    // numeric saturation bit. Numeric consumers receive the separate typed
    // control below; other bundle operations retain their operation default.
    operands.numeric_control = DecodeBundleRoundingSelection(
        _BundleDataAttributes.rounding_mode);
    operands.numeric_control.saturating = _BundleDataAttributes.saturating;
    return operands;
end;

readonly func BundleEffectiveTStoreColumns() => integer {0..65535}
begin
    let columns = UInt(_BundleDimensions[[2]]);
    if columns > 65535 then return 0; end;
    return columns as integer {0..65535};
end;

func ExecuteBundleNormalLocalTSTORE(operands: TileInstructionOperands)
    => boolean
begin
    let source = operands.source0;
    var tile = _Tiles[[source]];
    let valid_rows = UInt(_BundleDimensions[[1]]);
    let valid_columns = UInt(_BundleDimensions[[0]]);
    let (type_valid, data_type) = ResolveBundleEffectiveDataType();
    if !type_valid ||
       !TileOperandsLegal_TSTORE(operands.address, operands.scalar0, source) ||
       CurrentBundleTileLayout() != TileLayout_RowMajor ||
       tile.layout != TileLayout_RowMajor || tile.data_type != data_type ||
       valid_rows == 0 || valid_rows > tile.valid_rows ||
       valid_columns == 0 || valid_columns > tile.valid_columns ||
       valid_columns > BundleEffectiveTStoreColumns() then
        SetFault(Fault_TileLegality, ReadTPC());
        return FALSE;
    end;
    for row = 0 to valid_rows - 1 looplimit 65536 do
        for column = 0 to valid_columns - 1 looplimit 65536 do
            let r = row as integer {0..65535};
            let c = column as integer {0..65535};
            let element = TileLogicalLinearIndex(tile, r, c);
            if !TileElementDefined(source, r, c) ||
               !TileNumericEncodingValid(data_type,
                   TileReadLogicalElement(tile, element)) then
                SetFault(Fault_TileLegality, ReadTPC());
                return FALSE;
            end;
        end;
    end;
    tile.valid_rows = valid_rows as integer {1..65535};
    tile.valid_columns = valid_columns as integer {1..65535};
    TSTOREFromValue(operands.address, operands.scalar0, source, tile);
    return _LastFault == Fault_None;
end;
```
<!-- GENERATED-ASL-END: unit -->
