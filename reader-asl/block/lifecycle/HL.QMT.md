---
id: PTO-BLOCK-HL-QMT
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let d = UInt(RegDst);
let n = UInt(SrcL);
let m = UInt(SrcR);
let initialize = i == '1';
let notify = e == '1';
let suspend = s == '1';
let restore = r == '1';
if suspend && restore then IllegalInstruction(); return; end;
```

## Operation

```asl
var capacity = 0;
if initialize then
    let capacity_source = Reg5[m];
    capacity = UInt(capacity_source[9:0]);
end;
let address = Reg5[n];

var primary = 0;
var status = '01';
if initialize then
    Queue[address] = QueueState {
        valid = TRUE, corrupt = FALSE, suspended = FALSE,
        capacity = capacity, count = 0, entries = []
    };
    primary = capacity * 8;
    status = '00';
elsif Queue[address].valid && !Queue[address].corrupt then
    primary = Queue[address].capacity - Queue[address].count;
    status = '00';
end;
if status == '00' then
    if notify then NotifyQueue(address); end;
    if suspend || restore then Queue[address].suspended = suspend; end;
end;

var result = Zeros{PTO_XLEN};
result[12:0] = Zeros{13} + primary;
result[63:62] = status;
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/lifecycle/HL.QMT.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — CommandDecodedQueueMoveFlags, CommandDecodedQueuePushFlags, CommandDecodedQueuePopFlags
- [effects.asl](../../../asl/block/model/commit/effects.asl) — ExecuteQueueManagerMove, ExecuteQueueManagerPush, ExecuteQueueManagerPop
- [general-queue-management.asl](../../../asl/arch/programming-model/general-queue-management.asl) — GQMResult, InitializeGQMQueue, BroadcastGQMEvent, PushGQMQueueEntry and PopGQMQueueEntry
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — ScalarSourceSelectorLegal, ReadReg5 and WriteReg5

Common command validation rejects s+r first, checks SrcL readiness, then checks SrcR readiness only for i=1. The operation reads the conditional capacity source before the address. Replacement recreates an empty queue even at capacity zero. The primary operation, optional event, optional suspension/restore, and result publication retire together. Model-only last-queue observations are omitted. The shared command entry advances TPC by six bytes on success.
