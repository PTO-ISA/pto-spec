---
id: PTO-TILE-TGPR2T
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.SFU selects TEPL Mode 3 Function 30. The operation type is U8.
LB1/LB0=32/4 selects CUBE_M32 or 16/8 selects CUBE_M16. The effective LB2
must be one. Omission and an explicit write of one are equivalent.
The two ordered B.IOR records supply four absolute GPR selectors in
source order (3+1). B.DATR RMode[1:0] is a byte-offset selector and
RMode[2] is reserved zero. Omission selects offset zero and Zero padding.
An explicit pad is Zero or Max.

```asl
let participate = Bundle.participating;
let d = Bundle.local_target;
let rsel = Predicate.word_regs;
let m32 = d.layout == CUBE_M32;
let offset = if Bundle.datr_present then UInt(Bundle.rmode[1:0]) else 0;
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id[1:0]) else Zero;
let mask = Bundle.execution_mask;
```

## Operation

```asl
if !participate then return; end;
let words = [GPR[rsel[0]], GPR[rsel[1]], GPR[rsel[2]], GPR[rsel[3]]];
let planes_per_word = if m32 then 2 else 4;
let first = if m32 then offset else 2 * offset;
let count = if m32 then 1 else 2;
var result = NewLocalTile(d);
for r = 0 to d.valid_rows - 1 do
    for c = 0 to d.valid_cols - 1 do
        var value = PadBits(U8, pad);
        if !Active(mask, r, c) then
            value = Inactive(mask, r, c);
        elsif c >= first && c < first + count then
            for b = 0 to 7 do
                let plane = (c - first) * 8 + b;
                let i = plane DIVRM planes_per_word;
                let j = (plane MOD planes_per_word) * d.valid_rows + r;
                value[b] = words[i][j];
            end;
        end;
        result = PutElem(result, r, c, value);
    end;
end;
PublishTile(d, Pad(result, pad));
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/layout-and-rearrangement/layout/TGPR2T.asl)
- [Tile bundle dispatch](../../../../asl/block/model/dispatch/tile-execution.asl)
- [Closed three-plus-one B.IOR and tile schema](../../../../asl/block/model/dispatch/tgpr2t-schema.asl)
- [Effective dimension defaults](../../../../asl/block/model/schema/dimensions.asl)
- [TGPR2TToValue](../../../../asl/tile/model/execution/predicate-carriers-value.asl)
- [Raw bit indexing and pad selector](../../../../asl/tile/model/execution/predicate-carriers.asl)
- [Focused AVS · tile-exec-tgpr2t-byte-offset-001](../../../../tests/asl/tile/layout-and-rearrangement/layout/TGPR2T/tile-exec-tgpr2t-byte-offset-001.asl)
- [Focused AVS · tile-fault-tgpr2t-descriptor-002](../../../../tests/asl/tile/layout-and-rearrangement/layout/TGPR2T/tile-fault-tgpr2t-descriptor-002.asl)

A numeric U8 CUBE result contains one selected byte per M32 row or
two selected bytes per M16 row, with bit zero coming from the first
predicate plane. Other active bytes are typed Zero or Max. An inactive
logical byte takes ZERO/MERGE. Source snapshots are private GPR reads
and the operation leaves GPRs and numeric status intact.

The mnemonic metadata retains the older LB2 absence wording. The
accepted closed schema and the general dimension contract use the
effective value. The executable predicate checks LB2 equal to one.
