---
id: PTO-BLOCK-HL-QPOP
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
let d0 = UInt(RegDst0);
let d1 = UInt(RegDst1);
let notify = e == '1';
let relaxed = r == '1';
```

## Operation

```asl
let address = Reg5[n];
var value = Zeros{PTO_XLEN};
var count = 0;
var status = '10';

if Queue[address].valid && !Queue[address].corrupt then
    if Queue[address].count == 0 then
        status = '01';
    else
        let entry = RemoveQueueHead(address);
        if !relaxed && entry.release_epoch != 0 then
            QueueAcquire(entry.release_epoch);
        end;
        if notify then NotifyQueue(address); end;
        value = entry.value;
        count = Queue[address].count;
        status = '00';
    end;
end;

var result = Zeros{PTO_XLEN};
result[12:0] = Zeros{13} + count;
result[63:62] = status;
Reg5[d0] = value;
Reg5[d1] = result;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/block/lifecycle/HL.QPOP.asl) — canonical forms, operand fields and accepted contract.
- [top-level.asl](../../../asl/arch/dispatch/top-level.asl) — ExecutePTOInstruction
- [top-level.asl](../../../asl/block/model/dispatch/top-level.asl) — ExecuteCommandInstruction and CommandFormOperandsLegal
- [commands.asl](../../../asl/block/model/dispatch/commands.asl) — ExecuteDecodedBundleCommand
- [decode.asl](../../../asl/block/model/dispatch/decode.asl) — CommandDecodedQueueMoveFlags, CommandDecodedQueuePushFlags, CommandDecodedQueuePopFlags
- [effects.asl](../../../asl/block/model/commit/effects.asl) — ExecuteQueueManagerMove, ExecuteQueueManagerPush, ExecuteQueueManagerPop
- [general-queue-management.asl](../../../asl/arch/programming-model/general-queue-management.asl) — GQMResult, InitializeGQMQueue, BroadcastGQMEvent, PushGQMQueueEntry and PopGQMQueueEntry
- [operands.asl](../../../asl/scalar/model/types/operands.asl) — ScalarSourceSelectorLegal, ReadReg5 and WriteReg5

Common decode checks fixed reserved bits and the source selector before any queue observation. Pop can remove an entry from a suspended queue. Data, including zero on a failed pop, is written before status even when selectors alias. Model-only last-queue observations are omitted. Shared six-byte command retirement follows the destination writes.
