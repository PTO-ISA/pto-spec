---
id: PTO-BLOCK-HL-QPUSH
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
let m = UInt(SrcR);
let d = UInt(RegDst);
let at_head = h == '1';
let notify = e == '1';
let relaxed = r == '1';
```

## Operation

```asl
let address = Reg5[n];
let value = Reg5[m];

var status = '10';
var remaining = 0;
if Queue[address].valid && !Queue[address].corrupt then
    remaining = Queue[address].capacity - Queue[address].count;
    if Queue[address].suspended || remaining == 0 then
        status = '01';
    else
        let epoch = if relaxed then 0 else QueueRelease();
        InsertQueueEntry(address, value, at_head, epoch);
        remaining = remaining - 1;
        status = '00';
        if notify then NotifyQueue(address); end;
    end;
end;

var result = Zeros{PTO_XLEN};
result[9:0] = Zeros{10} + remaining;
result[63:62] = status;
Reg5[d] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/lifecycle/HL.QPUSH.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — CommandDecodedQueueMoveFlags, CommandDecodedQueuePushFlags, CommandDecodedQueuePopFlags
- [effects.asl](../../../asl/block/model/commit/effects.asl) — ExecuteQueueManagerMove, ExecuteQueueManagerPush, ExecuteQueueManagerPop
- [general-queue-management.asl](../../../asl/arch/programming-model/general-queue-management.asl) — GQMResult, InitializeGQMQueue, BroadcastGQMEvent, PushGQMQueueEntry and PopGQMQueueEntry
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — ScalarSourceSelectorLegal, ReadReg5 and WriteReg5

Common selector checks precede snapshots. InsertQueueEntry updates the ordered queue atomically, selecting the head for h=1 and the tail otherwise. A non-relaxed success associates its release epoch with the inserted entry. A full or suspended queue reports remaining capacity without changing it. Model-only last-queue observations are omitted. Shared six-byte command retirement follows the destination write.
