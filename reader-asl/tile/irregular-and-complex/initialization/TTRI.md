---
id: PTO-TILE-TTRI
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

BSTART.SFU selects TEPL Mode 3 Function 7. LB0 gives nonzero ValidCol. LB1
defaults to one valid row and LB2 defaults to physical Col=ValidCol. The
destination is RowMajor. Omit B.DATR or supply its all-zero encoding. The
optional B.IOR supplies a signed diagonal in -65535..65535 and orientation
0 (lower) or 1 (upper). Omission gives a lower triangle with diagonal zero.
Valid typed results use FP64, FP32, FP16, S16/S32/S64 or U16/U32/U64.

```asl
let participate = Bundle.participating;
let d = Bundle.local_target;
let t = DecodeTileType(Bundle.data_type);
let w = TileElementBits(t);
let has_args = Generation.ior_present;
let n = if has_args then Generation.first_reg else None;
let m = if has_args then Generation.second_reg else None;
```

## Operation

```asl
if !participate then return; end;
let diagonal = if has_args then SInt(GPR[n]) else 0;
let upper = if has_args then UInt(GPR[m]) == 1 else FALSE;
let one = NumericOne(t);
var result = NewLocalTile(d);
for r = 0 to d.valid_rows - 1 do
    let boundary = r + diagonal;
    for c = 0 to d.valid_cols - 1 do
        let inside = if upper then c >= boundary else c <= boundary;
        result = PutElem(result, r, c, if inside then one else Zeros{w});
    end;
end;
PublishTile(d, Pad(result, Null));
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../../asl/tile/irregular-and-complex/initialization/TTRI.asl)
- [Tile bundle dispatch](../../../../asl/block/model/dispatch/tile-execution.asl)
- [Generation schema](../../../../asl/block/model/dispatch/generation-schema.asl)
- [Signed diagonal and boolean operand routing](../../../../asl/block/model/dispatch/tile-instruction-operands.asl)
- [TTRI and TileTTRIOneEncoding](../../../../asl/tile/model/execution/generation.asl)
- [Accepted mask applicability](../../../../asl/tile/model/legality/execution-mask-source-schema.asl)
- [Focused AVS · tile-exec-ttri-typed-001](../../../../tests/asl/tile/irregular-and-complex/initialization/TTRI/tile-exec-ttri-typed-001.asl)
- [Focused AVS · tile-exec-ttri-edge-001](../../../../tests/asl/tile/irregular-and-complex/initialization/TTRI/tile-exec-ttri-edge-001.asl)
- [Focused AVS · tile-fault-ttri-orient-001](../../../../tests/asl/tile/irregular-and-complex/initialization/TTRI/tile-fault-ttri-orient-001.asl)

Scalar schema validates orientation and the signed diagonal before
execution. Integer boundary arithmetic can extend past either edge
without wrapping. TTRI has no applicable ExecutionMask form. Valid
outputs, Null tail and renamed descriptor publish together.
