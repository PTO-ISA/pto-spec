<!-- GENERATED FROM: asl/arch/data-types/system-registers.asl -->
# System Registers

**Normative ASL source:** `asl/arch/data-types/system-registers.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-ARCH-DATA-TYPES-SYSTEM-REGISTERS}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: arch-system-register-types-purpose-scope role=purpose-scope -->
## 目的与范围

本单元定义三个符号命名空间：用于基础系统寄存器的 `SystemRegister`、用于访问类别的 `SystemRegisterAccess`，以及用于缓存与 TLB 维护操作的 `MaintenanceOperation`。它不声明寄存器存储，也不声明读或写函数。

第 1 行记录还带有 `system-registers` 目录投影，它记录每个基础寄存器的规范地址、声明寄存器文件宽度，并把寄存器分组为行为类别。

设计要点：枚举成员用于命名寄存器。可执行的地址映射见[标量 SYS 寄存器传送](../../scalar/model/sys/registers.md)中的 `BaseSystemRegisterOfAddress`。

<!-- PTO-READER-BLOCK: arch-system-register-types-concepts-state role=concepts-state -->
## 概念与可见状态

- `SystemRegister` 为普通基础 SSR 命名。下方的枚举列出了完整成员，包括两个 Core PGAS 边界。
- `SystemRegisterAccess` 有 4 个成员：`SystemRegisterAccess_Unknown`、`SystemRegisterAccess_ReadOnly`、`SystemRegisterAccess_WriteOnly` 和 `SystemRegisterAccess_ReadWrite`。
- `MaintenanceOperation` 有 16 个成员：数据缓存、指令缓存、指令束缓存与 TLB 形式，其中包括 `Maintenance_DC_IALL`、`Maintenance_DC_ZVA`、`Maintenance_IC_IALL`、`Maintenance_IC_IVA`、`Maintenance_BC_IALL`、`Maintenance_BC_IVA` 和 `Maintenance_TLB_IALL`。
- 投影声明 `system_register_address_bits` 为 `24`、`system_register_file_index_bits` 为 `16`。它包含普通基础成员、`0x0830` 到 `0x084B` 的 MSGB 寄存器族，以及上下文寄存器族。

设计要点：`SystemRegisterAccess` 在三个真实类别之外还包含 `SystemRegisterAccess_Unknown`。因此解析器对“该地址不是寄存器”有一个独立答案，而 `asl/scalar/model/sys/registers.asl` 中的读路径在产生任何寄存器值之前，对 `SystemRegisterAccess_Unknown` 和 `SystemRegisterAccess_WriteOnly` 报告 `Fault_IllegalInstruction`。

<!-- PTO-READER-BLOCK: arch-system-register-types-rules-interactions role=rules-interactions -->
## 规则与交互

每个基础成员都在投影中出现，带有一个地址、一个访问类别和一个行为类别，而行为类别说明读返回什么、写做什么。

该投影区分保存值和报告值的寄存器：`THREAD_PTR`、`GLOBAL_PTR`、`CORE_STATE` 和 `CORE_FEATURE_ENABLE` 读取已保存值并接受写入；`CORE_ID`、`VENDOR`、`VERSION`、`CORE_FEATURE` 和 `TILE_CAPACITY` 属于 `fixed-value` 类并拒绝写入。`BLOCKNUM` 和 `BLOCKID` 报告当前 HSCB worker 的启动值；没有运行中的 HSCB worker 时报告基础值。`THREAD_ID` 属于 `executing-pe-index` 类；当前含义见 [标量 SYS 归属单元](../../scalar/model/sys/semantics.md)。

`SystemRegister_TIME` 与 `SystemRegister_CYCLE` 两者的读行为都是 `architectural-time`，记录在案的副作用是 `advances-on-every-execution-attempt`，写行为是 `reject-read-only`。在普通 `SystemRegister` 成员中，`CORE_STATE` 是写入时选择当前 ACR 的已存基础寄存器。MSGB 行为类还增加暂存、claim、ACK、release 和配置副作用；其含义由[消息缓冲状态](../state/message-buffer-state.md)和[消息缓冲操作](../state/message-buffer.md)拥有。

设计要点：`SystemRegister_TIME` 和 `SystemRegister_THREAD_ID` 在 `BaseSystemRegisterState` 中没有存储字段。标量 SYS 归属单元 根据架构时间和执行上下文派生读取结果；Core PGAS 边界来自独立的[平台配置](../system-registers/addressing.md)。

<!-- PTO-READER-BLOCK: arch-system-register-types-boundaries role=boundaries -->
## 架构边界

本单元不创建系统寄存器文件，也不定义地址解码。`zero`、`one` 之类的复位意图作为目录数据记录在投影中，而不是作为 ASL 状态转移。

声明了某个维护身份，本身并不保证指令可以调用它，也不定义纪元变化。执行该操作的指令拥有自己的合法性，维护归属单元拥有其效果。

设计要点：枚举与投影覆盖的集合并不相同，读者不得把 `SystemRegister` 当作系统寄存器的完整清单。投影还列出 MSGB 基础地址族和 `context-family` 寄存器，例如低索引 `0xF00` 的 `ECSTATE_ACRn` 和低索引 `0xF10` 的 `TTBR0_ACR1`；这些名字都不是 `SystemRegister` 成员，而枚举中的每个成员都出现在投影中。

<!-- PTO-READER-BLOCK: arch-system-register-types-example-usage role=example-usage -->
## 非规范阅读示例

`SystemRegister_TIME` 命名一个系统寄存器。投影为它分配地址 `0x0010` 和访问类别 `RO`，因此寻找它取值的读者必须跟随定时器归属单元，而不是某个已存域。

`Maintenance_TLB_IALL` 标识全条目 TLB 操作，仅此而已。它的操作数、合法性和它推进的纪元由执行它的指令拥有；例如 `asl/scalar/model/sys/semantics.asl` 就是该身份获得环限制和纪元递增的地方。

<!-- PTO-READER-BLOCK: arch-system-register-types-related-owners role=related-owners-navigation -->
## 相关归属单元

- [系统寄存器寻址](../system-registers/addressing.md)与[消息缓冲状态](../state/message-buffer-state.md)
- [系统寄存器访问控制](../system-registers/access-control.md)
- [维护行为](../system-registers/maintenance.md)
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/arch/data-types/system-registers.asl -->
```asl
// PTO-UNIT: {"id":"PTO-ARCH-DATA-TYPES-SYSTEM-REGISTERS","surface":"arch","classification":["data-types","system-registers"],"depends_on":["PTO-ARCH-DATA-TYPES-MEMORY-OPERATIONS","PTO-ARCH-STATE-MESSAGE-BUFFER-STATE"],"catalog_projection":{"catalog":"system-registers","system_register_address_bits":24,"system_register_file_index_bits":16,"isa":"PTO Instruction Set Architecture","registers":[{"access":"RW","address":"0x0000","name":"THREAD_PTR","scope":"base"},{"access":"RW","address":"0x0001","name":"GLOBAL_PTR","scope":"base"},{"access":"RO","address":"0x0010","name":"TIME","scope":"base"},{"access":"RW","address":"0x0020","name":"CORE_STATE","scope":"base"},{"access":"RO","address":"0x0021","name":"CORE_ID","scope":"base"},{"access":"RO","address":"0x0022","name":"VENDOR","scope":"base"},{"access":"RO","address":"0x0023","name":"VERSION","scope":"base"},{"access":"RO","address":"0x0024","name":"CORE_FEATURE","scope":"base"},{"access":"RW","address":"0x0025","name":"CORE_FEATURE_ENABLE","scope":"base"},{"access":"RO","address":"0x0026","name":"THREAD_ID","scope":"base"},{"access":"RO","address":"0x0027","name":"TILE_CAPACITY","scope":"base"},{"access":"RO","address":"0x0028","name":"CORE_PGAS_BASE","scope":"base"},{"access":"RO","address":"0x0029","name":"CORE_PGAS_LIMIT","scope":"base"},{"access":"RO","address":"0x0050","name":"BLOCKNUM","scope":"base"},{"access":"RO","address":"0x0051","name":"BLOCKID","scope":"base"},{"access":"RO","address":"0x0C00","name":"CYCLE","scope":"base"},{"access":"RW","low_index":"0xF00","name":"ECSTATE_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF01","name":"EVBASE_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF02","name":"TRAPNO_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF03","name":"TRAPARG0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF04","name":"EBSTATEP_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF05","name":"ETEMP_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF06","name":"ETEMP0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF07","name":"ECONFIG_ACRn","scope":"context-family"},{"access":"RO","low_index":"0xF08","name":"IPENDING_ACRn","scope":"context-family"},{"access":"RO","low_index":"0xF09","name":"TOPEI_ACRn","scope":"context-family"},{"access":"WO","low_index":"0xF0A","name":"EOIEI_ACRn","scope":"context-family"},{"access":"RW","fixed_context":1,"low_index":"0xF10","name":"TTBR0_ACR1","scope":"context-family"},{"access":"RW","fixed_context":1,"low_index":"0xF11","name":"TTBR1_ACR1","scope":"context-family"},{"access":"RW","fixed_context":1,"low_index":"0xF12","name":"TCR_ACR1","scope":"context-family"},{"access":"RW","fixed_context":1,"low_index":"0xF13","name":"MAIR_ACR1","scope":"context-family"},{"access":"RW","fixed_context":1,"low_index":"0xF14","name":"IOTTBR_ACR1","scope":"context-family"},{"access":"RW","fixed_context":1,"low_index":"0xF15","name":"IOTCR_ACR1","scope":"context-family"},{"access":"RW","fixed_context":1,"low_index":"0xF16","name":"IOMAIR_ACR1","scope":"context-family"},{"access":"RO","low_index":"0xF20","name":"TIMER_TIME_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF21","name":"TIMER_TIMECMP_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF30","name":"XBINFO_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF31","name":"ACR_PARAM_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF40","name":"EBARG0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF41","name":"EBARG_BPC_CUR_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF42","name":"EBARG_BPC_TGT_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF43","name":"EBARG_TPC_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF44","name":"EBARG_LRA_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF45","name":"EBARG_TQ0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF46","name":"EBARG_TQ1_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF47","name":"EBARG_TQ2_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF48","name":"EBARG_TQ3_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF49","name":"EBARG_UQ0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF4A","name":"EBARG_UQ1_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF4B","name":"EBARG_UQ2_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF4C","name":"EBARG_UQ3_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF4D","name":"EBARG_LB_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF4E","name":"EBARG_LC_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF4F","name":"EBARG_EXTCTX_PTR_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF50","name":"EBARG_EXTCTX_META_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF51","name":"EBARG_TPLFLAGS_ACRn","scope":"context-family"},{"access":"RO","low_index":"0xF80","name":"DBGID_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF90","name":"DBCR0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF92","name":"DBCR1_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF94","name":"DBCR2_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF96","name":"DBCR3_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF91","name":"DBVR0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF93","name":"DBVR1_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF95","name":"DBVR2_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xF97","name":"DBVR3_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xFA0","name":"DCCR0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xFA1","name":"DCVR0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xFB0","name":"DWCR0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xFB2","name":"DWCR1_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xFB4","name":"DWCR2_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xFB6","name":"DWCR3_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xFB1","name":"DWVR0_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xFB3","name":"DWVR1_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xFB5","name":"DWVR2_ACRn","scope":"context-family"},{"access":"RW","low_index":"0xFB7","name":"DWVR3_ACRn","scope":"context-family"},{"access":"RO","address":"0x0830","name":"MSGBCR","scope":"base"},{"access":"RW","address":"0x0831","name":"MSGBD1","scope":"base"},{"access":"RW","address":"0x0832","name":"MSGBD2","scope":"base"},{"access":"RW","address":"0x0833","name":"MSGBD3","scope":"base"},{"access":"RW","address":"0x0834","name":"MSGBD4","scope":"base"},{"access":"RW","address":"0x0835","name":"MSGBD5","scope":"base"},{"access":"RW","address":"0x0836","name":"MSGBD6","scope":"base"},{"access":"RW","address":"0x0837","name":"MSGBD7","scope":"base"},{"access":"RW","address":"0x0838","name":"MSGBD8","scope":"base"},{"access":"RW","address":"0x0839","name":"MSGBD9","scope":"base"},{"access":"RW","address":"0x083A","name":"MSGBD10","scope":"base"},{"access":"WO","address":"0x083B","name":"MSGBRXCLAIM","scope":"base"},{"access":"RO","address":"0x083C","name":"MSGBRXSTATE","scope":"base"},{"access":"RO","address":"0x083D","name":"MSGBRXTOKEN","scope":"base"},{"access":"RO","address":"0x083E","name":"MSGBRXMSGID_HI","scope":"base"},{"access":"RO","address":"0x083F","name":"MSGBRXMSGID_LO","scope":"base"},{"access":"RO","address":"0x0840","name":"MSGBRXCONTROL","scope":"base"},{"access":"WO","address":"0x0841","name":"MSGBRXRELEASE","scope":"base"},{"access":"WO","address":"0x0842","name":"MSGBACK","scope":"base"},{"access":"RO","address":"0x0843","name":"MSGBACKSTAT","scope":"base"},{"access":"RO","address":"0x0844","name":"MSGBACKID","scope":"base"},{"access":"RO","address":"0x0845","name":"MSGBTXID_HI","scope":"base"},{"access":"RO","address":"0x0846","name":"MSGBTXID_LO","scope":"base"},{"access":"RO","address":"0x0847","name":"MSGBTXSTAT","scope":"base"},{"access":"RO","address":"0x0848","name":"MSGBENDPOINT","scope":"base"},{"access":"RW","address":"0x0849","name":"MSGBCFGSEL","scope":"base"},{"access":"RW","address":"0x084A","name":"MSGBCFG","scope":"base"},{"access":"RW","address":"0x084B","name":"MSGBDOMAIN","scope":"base"}],"behavior_classes":[{"id":"base-pointer-storage","behavior_status":"architectural-active","read":"stored-value","registers":["THREAD_PTR","GLOBAL_PTR"],"reset":"zero","side_effects":[],"write":"store-value"},{"id":"core-state-control","behavior_status":"architectural-active","read":"stored-value","registers":["CORE_STATE"],"reset":"zero","side_effects":["write-selects-current-acr"],"write":"store-value"},{"id":"feature-enable-storage","behavior_status":"architectural-active","read":"stored-value","registers":["CORE_FEATURE_ENABLE"],"reset":"zero","side_effects":[],"write":"store-value"},{"id":"architectural-time","behavior_status":"architectural-active","read":"architectural-time","registers":["TIME","CYCLE"],"reset":"zero","side_effects":["advances-on-every-execution-attempt"],"write":"reject-read-only"},{"id":"zero-profile-identity","behavior_status":"fixed-constant","read":"fixed-value","registers":["CORE_ID","VENDOR","CORE_FEATURE"],"reset":"zero","side_effects":[],"write":"reject-read-only"},{"id":"hscb-block-launch-geometry","behavior_status":"architectural-active","read":"current-worker-launch-value-or-base","registers":["BLOCKNUM","BLOCKID"],"reset":"zero","side_effects":["launch-admission-binds-value","matching-done-restores-base-value"],"write":"reject-read-only"},{"id":"version-profile-identity","behavior_status":"fixed-constant","read":"fixed-value","registers":["VERSION"],"reset":"one","side_effects":[],"write":"reject-read-only"},{"id":"core-pgas-range","behavior_status":"architectural-active","read":"core-indexed-pgas-range","registers":["CORE_PGAS_BASE","CORE_PGAS_LIMIT"],"reset":"platform-configuration-default-zero","side_effects":[],"write":"reject-read-only"},{"id":"tile-capacity-profile-limit","behavior_status":"fixed-constant","read":"fixed-value","registers":["TILE_CAPACITY"],"reset":"pto-model-max-tile-capacity-bytes","side_effects":["limits-per-tile-and-aggregate-allocation"],"write":"reject-read-only"},{"id":"execution-context-state","behavior_status":"architectural-active","read":"stored-value","registers":["ECSTATE_ACRn"],"reset":"zero","side_effects":["save-and-recovery-state"],"write":"store-value"},{"id":"exception-vector-base","behavior_status":"architectural-active","read":"stored-value","registers":["EVBASE_ACRn"],"reset":"zero","side_effects":["selects-trap-entry-tpc"],"write":"store-value"},{"id":"trap-status","behavior_status":"architectural-active","read":"packed-trap-status","registers":["TRAPNO_ACRn"],"reset":"zero","side_effects":["reads-and-writes-trap-bank-fields"],"write":"unpack-trap-status"},{"id":"trap-argument","behavior_status":"architectural-active","read":"trap-argument-zero","registers":["TRAPARG0_ACRn"],"reset":"zero","side_effects":["reads-and-writes-trap-bank-argument"],"write":"store-trap-argument-zero"},{"id":"exception-temporary-storage","behavior_status":"architectural-active","read":"stored-value","registers":["ETEMP_ACRn","ETEMP0_ACRn"],"reset":"zero","side_effects":[],"write":"store-value"},{"id":"interrupt-configuration","behavior_status":"architectural-active","read":"stored-value","registers":["ECONFIG_ACRn"],"reset":"external-and-timer-enabled","side_effects":["controls-external-and-timer-trap-entry"],"write":"store-value"},{"id":"interrupt-pending","behavior_status":"architectural-active","read":"refresh-timer-then-pending-bitmap","registers":["IPENDING_ACRn"],"reset":"zero","side_effects":["reflects-external-and-timer-pending-sources"],"write":"reject-read-only"},{"id":"top-pending-interrupt","behavior_status":"architectural-active","read":"refresh-timer-then-lowest-pending-id","registers":["TOPEI_ACRn"],"reset":"zero","side_effects":["priority-derived-from-pending-bitmap"],"write":"reject-read-only"},{"id":"end-of-interrupt","behavior_status":"architectural-active","read":"reject-write-only","registers":["EOIEI_ACRn"],"reset":"zero","side_effects":["clears-selected-pending-id","clears-asynchronous-trap-status"],"write":"acknowledge-interrupt-id"},{"id":"translation-configuration-storage","behavior_status":"storage-only","read":"stored-value","registers":["TTBR0_ACR1","TTBR1_ACR1","TCR_ACR1","MAIR_ACR1","IOTTBR_ACR1","IOTCR_ACR1","IOMAIR_ACR1"],"reset":"zero","side_effects":["identity-translation-does-not-consume-value"],"write":"store-value"},{"id":"timer-time","behavior_status":"architectural-active","read":"architectural-time","registers":["TIMER_TIME_ACRn"],"reset":"zero","side_effects":["aliases-architectural-time"],"write":"reject-read-only"},{"id":"timer-compare","behavior_status":"architectural-active","read":"stored-value","registers":["TIMER_TIMECMP_ACRn"],"reset":"zero","side_effects":["refreshes-timer-pending-state"],"write":"store-value"},{"id":"acr-parameter-storage","behavior_status":"storage-only","read":"stored-value","registers":["XBINFO_ACRn","ACR_PARAM_ACRn"],"reset":"zero","side_effects":["does-not-consume-value"],"write":"store-value"},{"id":"saved-execution-context","behavior_status":"architectural-active","read":"saved-context-value","registers":["EBARG0_ACRn","EBARG_BPC_CUR_ACRn","EBARG_BPC_TGT_ACRn","EBARG_TPC_ACRn","EBARG_LRA_ACRn","EBARG_TQ0_ACRn","EBARG_TQ1_ACRn","EBARG_TQ2_ACRn","EBARG_TQ3_ACRn","EBARG_UQ0_ACRn","EBARG_UQ1_ACRn","EBARG_UQ2_ACRn","EBARG_UQ3_ACRn"],"reset":"zero","side_effects":["save-and-recovery-state"],"write":"store-saved-context-value"},{"id":"saved-loop-context-storage","behavior_status":"storage-only","read":"stored-value","registers":["EBARG_LB_ACRn","EBARG_LC_ACRn"],"reset":"zero","side_effects":["trap-save-clears-value","recovery-does-not-consume-value"],"write":"store-value"},{"id":"extended-context-storage","behavior_status":"storage-only","read":"stored-value","registers":["EBARG_EXTCTX_PTR_ACRn","EBARG_EXTCTX_META_ACRn","EBARG_TPLFLAGS_ACRn"],"reset":"zero","side_effects":["trap-save-preserves-value","recovery-does-not-consume-value"],"write":"store-value"},{"id":"debug-identity-storage","behavior_status":"storage-only","read":"stored-value","registers":["DBGID_ACRn"],"reset":"zero","side_effects":["debug-matching-disabled"],"write":"reject-read-only"},{"id":"debug-control-storage","behavior_status":"storage-only","read":"stored-value","registers":["DBCR0_ACRn","DBCR1_ACRn","DBCR2_ACRn","DBCR3_ACRn","DBVR0_ACRn","DBVR1_ACRn","DBVR2_ACRn","DBVR3_ACRn","DCCR0_ACRn","DCVR0_ACRn","DWCR0_ACRn","DWCR1_ACRn","DWCR2_ACRn","DWCR3_ACRn","DWVR0_ACRn","DWVR1_ACRn","DWVR2_ACRn","DWVR3_ACRn"],"reset":"zero","side_effects":["debug-matching-disabled"],"write":"store-value"},{"id":"executing-pe-identity","behavior_status":"architectural-active","read":"executing-pe-index","registers":["THREAD_ID"],"reset":"zero","side_effects":[],"write":"reject-read-only"},{"id":"msgb-status","behavior_status":"architectural-active","read":"message-status","registers":["MSGBCR","MSGBRXSTATE","MSGBRXTOKEN","MSGBACKSTAT","MSGBACKID","MSGBTXID_HI","MSGBTXID_LO","MSGBTXSTAT","MSGBENDPOINT"],"reset":"zero","side_effects":[],"write":"reject-read-only"},{"id":"msgb-payload","behavior_status":"architectural-active","read":"message-snapshot","registers":["MSGBD1","MSGBD2","MSGBD3","MSGBD4","MSGBD5","MSGBD6","MSGBD7","MSGBD8","MSGBD9","MSGBD10"],"reset":"zero","side_effects":["marks-valid-snapshot-read","writes-private-tx-staging"],"write":"message-staging"},{"id":"msgb-snapshot","behavior_status":"architectural-active","read":"message-snapshot","registers":["MSGBRXMSGID_HI","MSGBRXMSGID_LO","MSGBRXCONTROL"],"reset":"zero","side_effects":[],"write":"reject-read-only"},{"id":"msgb-command","behavior_status":"architectural-active","read":"reject-write-only","registers":["MSGBRXCLAIM","MSGBRXRELEASE","MSGBACK"],"reset":"zero","side_effects":["updates-claim-or-ack"],"write":"message-command"},{"id":"msgb-config","behavior_status":"architectural-active","read":"message-config","registers":["MSGBCFGSEL","MSGBCFG","MSGBDOMAIN"],"reset":"zero","side_effects":["selects-and-binds-message-context"],"write":"message-config"},{"id":"exception-status-pointer-storage","behavior_status":"storage-only","read":"stored-value-with-low-six-bits-zero","registers":["EBSTATEP_ACRn"],"reset":"zero","side_effects":[],"write":"store-value-clearing-low-six-bits"}],"schema_version":1,"trap_numbers":[{"argument":"source-tpc","cause":"zero","name":"EXEC_STATE_CHECK","number":0,"producers":["ArchitectureEnterRequest","SetFault(Fault_ExecutionStateCheck)"],"trap_status":"production-active","restart":"saved-source-context"},{"argument":"fault-address","cause":"zero","name":"ILLEGAL_INST","number":4,"producers":["SetFault(Fault_IllegalInstruction)"],"trap_status":"production-active","restart":"saved-source-context"},{"argument":"fault-address","cause":"zero","name":"BUNDLE_TRAP","number":5,"producers":["SetFault(Fault_BundleControl)","SetFault(Fault_TileAllocation)","SetFault(Fault_TileLegality)"],"trap_status":"production-active","restart":"saved-source-context"},{"argument":"source-tpc","cause":"request-type","name":"SCALL","number":6,"producers":["RaiseServiceRequest","SetFault(Fault_ServiceRequest)"],"trap_status":"production-active","restart":"saved-context-resume-next-instruction"},{"argument":"invalid-target","cause":"zero","name":"INST_PC_FAULT","number":32,"producers":["SetFault(Fault_InstructionPC)"],"trap_status":"production-active","restart":"saved-source-context"},{"argument":"fault-address","cause":"zero","name":"INST_PAGE_FAULT","number":33,"producers":["SetFault(Fault_InstructionPage)"],"trap_status":"envelope-only-no-trigger","restart":"saved-source-context"},{"argument":"fault-address","cause":"zero","name":"DATA_ALIGN_FAULT","number":34,"producers":["SetFault(Fault_DataAlignment)"],"trap_status":"production-active","restart":"saved-source-context"},{"argument":"fault-address","cause":"zero","name":"DATA_PAGE_FAULT","number":35,"producers":["SetFault(Fault_DataPage)"],"trap_status":"production-active","restart":"saved-source-context"},{"argument":"interrupt-id","cause":"source-supplied","name":"INTERRUPT","number":44,"producers":["RaiseInterrupt"],"trap_status":"production-active","restart":"saved-source-context"},{"argument":"instruction-address","cause":"zero","name":"HW_BREAKPOINT","number":49,"producers":["SetFault(Fault_HardwareBreakpoint)"],"trap_status":"envelope-only-no-trigger","restart":"saved-source-context"},{"argument":"instruction-address","cause":"zero","name":"SW_BREAKPOINT","number":50,"producers":["SetFault(Fault_SoftwareBreakpoint)"],"trap_status":"production-active","restart":"saved-source-context"},{"argument":"data-address","cause":"zero","name":"HW_WATCHPOINT","number":51,"producers":["SetFault(Fault_HardwareWatchpoint)"],"trap_status":"envelope-only-no-trigger","restart":"saved-source-context"},{"argument":"instruction-address","cause":"zero","name":"ASSERT_FAIL","number":52,"producers":["SetFault(Fault_Assert)"],"trap_status":"production-active","restart":"saved-source-context"}]}}
// NDF-BEGIN: PTO-ARCH-MSGB-REGISTER-FIELDS-001
// ndf: kind=contract level=L1 layer=state status=accepted
// The base-address family 0x0830..0x084b MUST use the access classes in this
// owning catalog. MSGBCR (0x0830) reads the control of the latest successful admission or exact replay; MSGBD1..10
// (0x0831..0x083a) write private TX staging and read the claimed RX snapshot.
// MSGBRXCLAIM (0x083b) assigns only bit 0: zero is a no-op, one claims;
// nonzero reserved bits MUST return BAD_COMMAND without a claim effect.
// MSGBRXSTATE (0x083c) reports result [7:0], OWNED[8], ACKED[9], and valid
// word count [15:12]; all other bits MUST read zero. MSGBRXTOKEN (0x083d)
// reports RX_EPOCH[63:48] and CLAIM_SEQUENCE[47:0]. Each field MUST be nonzero
// in a valid token. MSGBRXMSGID_HI/LO (0x083e/0x083f) expose trusted source
// endpoint[63:32], source epoch[31:0], and transmit sequence[63:0].
// MSGBRXCONTROL (0x0840) reads the claimed control. MSGBRXRELEASE (0x0841)
// and MSGBACK (0x0842) consume the complete 64-bit RX token, not a current-head
// selector. MSGBACKSTAT (0x0843) reports result[7:0] and VALID[8] with upper
// bits zero; MSGBACKID (0x0844) echoes the same attempt's complete token.
// MSGBTXID_HI/LO (0x0845/0x0846) expose the transport ID of the latest successful admission or exact replay.
// A rejected send or changed-control retry preserves this ID and MSGBCR.
// MSGBTXSTAT (0x0847) reports result[7:0] and VALID[8]. MSGBENDPOINT (0x0848)
// reads the current context's endpoint binding; reference index geometry
// MUST NOT impose a physical topology on implementations.
// MSGBCFGSEL (0x0849) selects target ACR[3:0] on the current PE; upper bits
// MUST be zero. MSGBCFG (0x084a) assigns ENABLE[0], RX_EPOCH[31:16], and
// SOURCE_EPOCH[63:32]; bits[15:1] MUST be zero. MSGBDOMAIN (0x084b) is the
// selected bank's 64-bit trusted isolation domain. Configuration is ACR0-only.
// Reads of result registers MUST NOT clear results or dequeue data. Empty or
// inaccessible RX payload reads MUST fault before destination/read-mask
// changes. All MSGB SSRSWAP forms MUST reject before read-side effects.
// NDF-END: PTO-ARCH-MSGB-REGISTER-FIELDS-001
type SystemRegister of enumeration {
    SystemRegister_THREAD_PTR,
    SystemRegister_GLOBAL_PTR,
    SystemRegister_TIME,
    SystemRegister_CORE_STATE,
    SystemRegister_CORE_ID,
    SystemRegister_THREAD_ID,
    SystemRegister_VENDOR,
    SystemRegister_VERSION,
    SystemRegister_CORE_FEATURE,
    SystemRegister_CORE_FEATURE_ENABLE,
    SystemRegister_TILE_CAPACITY,
    SystemRegister_CORE_PGAS_BASE,
    SystemRegister_CORE_PGAS_LIMIT,
    SystemRegister_BLOCKNUM,
    SystemRegister_BLOCKID,
    SystemRegister_CYCLE
};

type SystemRegisterAccess of enumeration {
    SystemRegisterAccess_Unknown,
    SystemRegisterAccess_ReadOnly,
    SystemRegisterAccess_WriteOnly,
    SystemRegisterAccess_ReadWrite
};

type MaintenanceOperation of enumeration {
    Maintenance_DC_IALL,
    Maintenance_DC_IVA,
    Maintenance_DC_ISW,
    Maintenance_DC_ZVA,
    Maintenance_DC_CVA,
    Maintenance_DC_CIVA,
    Maintenance_DC_CSW,
    Maintenance_DC_CISW,
    Maintenance_IC_IALL,
    Maintenance_IC_IVA,
    Maintenance_BC_IALL,
    Maintenance_BC_IVA,
    Maintenance_TLB_IV,
    Maintenance_TLB_IAV,
    Maintenance_TLB_IA,
    Maintenance_TLB_IALL
};
```
<!-- GENERATED-ASL-END: unit -->
