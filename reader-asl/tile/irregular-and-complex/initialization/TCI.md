---
id: PTO-TILE-TCI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.SFU selects TEPL Mode 3 Function 6. BSTART DataType selects
S16/S32/S64 or U16/U32/U64. Omitted or all-zero B.DATR selects RowMajor.
This form has one valid row, and absent LB2 selects the valid column count.
An absent B.IOR selects start zero and ascending order. A present direction
is exactly 0 for ascending or 1 for descending.

An explicit CUBE_M32 or CUBE_M16 B.DATR with DTYPE_NONE selects the CUBE
form. Its required B.IOR binds StartGPR and Step2DGPR in the first two
source slots. The ordinary tuple is `B.IOR StartGPR, Step2DGPR, zero, ->zero`.
With a GPR ExecutionMask, the mask words follow those two inputs under
the shared mask stream rules. Both signed 32-bit
steps must be -1, 0, or +1. M16 admits at most 16 valid rows and excludes
64-bit elements. An omitted LB2 aligns ValidCol to the CUBE column quantum,
which is 4 bytes per M32 row or 8 bytes per M16 row, with one logical
column per double-CELL group for M32 64-bit elements. An explicit LB2 is
exact and must already be aligned. The prepared target holds the checked
shape.

```asl
let participate = Bundle.participating;
let t = DecodeTileType(Bundle.data_type);
let w = TileElementBits(t);
let d = Bundle.local_target;
let cube = Bundle.layout == CUBE_M16 || Bundle.layout == CUBE_M32;
let has_args = cube || Generation.ior_present;
let n = if has_args then Generation.first_reg else None;
let m = if has_args then Generation.second_reg else None;
let mask = Bundle.execution_mask;
```

## Operation

```asl
if !participate then return; end;
let start = if has_args then GPR[n] else Zeros{PTO_XLEN};
let control = if has_args then GPR[m] else Zeros{PTO_XLEN};
let row_step = if cube then SInt(control[63:32]) else 0;
let col_step = if cube then SInt(control[31:0])
    else if control[0] == '1' then -1 else 1;
var result = NewLocalTile(d);
for r = 0 to d.valid_rows - 1 do
    for c = 0 to d.valid_cols - 1 do
        var x: bits(w) = Zeros{w};
        if !cube || Active(mask, r, c) then
            let value = ToWord(UInt(start) + r * row_step + c * col_step);
            x = value[w-1:0];
        else
            x = Inactive(mask, r, c);
        end;
        result = PutElem(result, r, c, x);
    end;
end;
PublishTile(d, Pad(result, Null));
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/irregular-and-complex/initialization/TCI.asl)
- [Tile bundle dispatch](../../../../asl/block/model/dispatch/tile-execution.asl)
- [Generation geometry and closed bindings](../../../../asl/block/model/dispatch/generation-schema.asl)
- [Step and scalar schema](../../../../asl/block/model/dispatch/scalar-schema.asl)
- [GPR execution mask source stream](../../../../asl/block/model/dispatch/execution-mask-schema.asl)
- [TCI and TCICubeToValue](../../../../asl/tile/model/execution/generation.asl)
- [Focused AVS · tile-exec-tci-wrap-001](../../../../tests/asl/tile/irregular-and-complex/initialization/TCI/tile-exec-tci-wrap-001.asl)
- [Focused AVS · tile-exec-tci-cube-001](../../../../tests/asl/tile/irregular-and-complex/initialization/TCI/tile-exec-tci-cube-001.asl)
- [Focused AVS · tile-exec-tci-local64-002](../../../../tests/asl/tile/irregular-and-complex/initialization/TCI/tile-exec-tci-local64-002.asl)
- [Focused AVS · tile-fault-tci-cube-shape-001](../../../../tests/asl/tile/irregular-and-complex/initialization/TCI/tile-fault-tci-cube-shape-001.asl)

The CUBE specialized branch requires its two bound GPRs and passes the
packed step to TCICubeToValue. The RowMajor dispatch supplies the
ascending or descending control. ExecutionMask
uses CUBE logical elements only and preserves the normal ZERO/MERGE
rule. The owner metadata calls LB1 mandatory in CUBE, but
SelectedBundleGenerationDimensionsLegal tests only the effective
positive row count. The accepted NDF states a positive extent without
an explicit LB1 presence check. Omission with all remaining fields
legal therefore uses effective LB1=1 in the pinned path.
