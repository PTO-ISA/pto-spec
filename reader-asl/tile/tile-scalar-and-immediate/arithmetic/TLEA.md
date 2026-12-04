---
id: PTO-TILE-TLEA
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.VEC selects TEPL Mode 1 Function 14. BSTART DataType is the exact
S32, U32, S64 or U64 index backing type. A required B.IOR RegSrc0 gives 8,
16, 32 or 64 element bits. The destination type is S64 for signed indices
and U64 for unsigned indices. One Local B.IOT binds the index Tile and the
fresh result. Their logical valid shapes and RowMajor or CUBE_M32 layout
agree. Omitted B.DATR selects RowMajor and Null padding. LB0 supplies
ValidCol; LB1 defaults to one and LB2 to ValidCol. A CUBE_M32 64-bit output
uses the paired CELL mapping.

```asl
let participate = Bundle.participating;
let d = Bundle.local_target;
let n = Bundle.local_source0;
let m = Bundle.scalar_reg;
let t = DecodeTileType(Bundle.data_type);
let pad = if Bundle.datr_present then DecodePad(Bundle.pad_or_id[1:0]) else Null;
let mask = Bundle.execution_mask;
```

## Operation

```asl
if !participate then return; end;
let src = Tile[n];
let bytes = ToWord(UInt(GPR[m]) DIVRM 8);
var result = NewLocalTile(d);
for r = 0 to d.valid_rows - 1 do
    for c = 0 to d.valid_cols - 1 do
        var value: bits(64);
        if Active(mask, r, c) then
            let x = Elem(src, r, c);
            let index = if t == S32 then SignExtend{64}(x)
                else if t == U32 then ZeroExtend{64}(x) else x;
            value = index * bytes;
        else
            value = Inactive(mask, r, c);
        end;
        result = PutElem(result, r, c, value);
    end;
end;
PublishTile(d, Pad(result, pad));
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/tile-scalar-and-immediate/arithmetic/TLEA.asl)
- [Tile bundle dispatch](../../../../asl/block/model/dispatch/tile-execution.asl)
- [Bundle index and required width operands](../../../../asl/block/model/dispatch/lea-schema.asl)
- [Resolved result backing type](../../../../asl/block/model/dispatch/descriptor-legality.asl)
- [TLEAToValue and width extension](../../../../asl/tile/model/execution/lea.asl)
- [Operand preflight](../../../../asl/tile/model/legality/lea-operands.asl)
- [Focused AVS · tile-exec-tlea-overflow-alias-effects-001](../../../../tests/asl/tile/tile-scalar-and-immediate/arithmetic/TLEA/tile-exec-tlea-overflow-alias-effects-001.asl)
- [Focused AVS · tile-exec-tlea-m32-decoded-mask-001](../../../../tests/asl/tile/tile-scalar-and-immediate/arithmetic/TLEA/tile-exec-tlea-m32-decoded-mask-001.asl)
- [Focused AVS · tile-bound-tlea-pe-zero-001](../../../../tests/asl/tile/tile-scalar-and-immediate/arithmetic/TLEA/tile-bound-tlea-pe-zero-001.asl)

Only the low 64 product bits survive. There is no base address
addition, memory access or numeric-status update. CUBE masking affects
only active logical indices, and inactive coordinates merge or zero.
Direct 64-bit aliases read the pre-write snapshot.
