# PTO Reader ASL · Stage 2 Scalar ALU chapter

**Non-normative Reader Pseudocode · Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`**

The chapter covers the 107 active Scalar mnemonic owners classified as
ALU in the pinned inventory. It contains 104 newly authored pages and the
three Stage 1 samples ADD, ADDW and SLL. All 107 are `RECONCILED` for this
chapter review, with zero `DRAFT` or `BLOCKED` pages.

| Family | Representative pages and review points |
| --- | --- |
| Register arithmetic and logic | [SUBW](scalar/alu/SUBW.md), [ANDW](scalar/alu/ANDW.md). Resolve the right-source selector before shifting. Use the defined operand order, bit width and extension on writeback. |
| Immediate and compressed forms | [HL.ADDIW](scalar/alu/HL.ADDIW.md), [HL.XORI](scalar/alu/HL.XORI.md), [C.ADD](scalar/alu/C.ADD.md), [C.MOVI](scalar/alu/C.MOVI.md). Distinguish unsigned arithmetic immediates from signed logic immediates and show implicit T publication where encoded. |
| Shifts and concatenation | [SRAW](scalar/alu/SRAW.md), [C.SLLI](scalar/alu/C.SLLI.md), [HL.CCAT](scalar/alu/HL.CCAT.md), [HL.CCATW](scalar/alu/HL.CCATW.md). Use the actual amount and signedness, including the wide word-pair cutoff at shift 64. |
| Multiply and accumulate | [MULW](scalar/alu/MULW.md), [HL.MULU](scalar/alu/HL.MULU.md), [HL.MADDW](scalar/alu/HL.MADDW.md), [HL.MISUB](scalar/alu/HL.MISUB.md). Keep low and high results, width and extension explicit. |
| Divide and remainder | [DIV](scalar/alu/DIV.md), [REMUW](scalar/alu/REMUW.md), [HL.DIVUW](scalar/alu/HL.DIVUW.md), [HL.REMW](scalar/alu/HL.REMW.md). Preserve zero-divisor behavior, truncation toward zero for signed division and the different ordered publication of quotient and remainder. |
| Bitfields | [BXS](scalar/alu/BXS.md), [HL.BFI](scalar/alu/HL.BFI.md), [CTZ](scalar/alu/CTZ.md), [REV](scalar/alu/REV.md). Field positions wrap at XLEN. A REV width that is not byte-aligned returns zero. |
| Select, min/max and value materialization | [CSEL](scalar/alu/CSEL.md), [MAXU](scalar/alu/MAXU.md), [HL.LIS](scalar/alu/HL.LIS.md), [C.ZEXT.W](scalar/alu/C.ZEXT.W.md). Preserve eager source reads, unsigned comparisons and the selected extension. |
| Compressed control forms classified as ALU | [C.SETC.TGT](scalar/alu/C.SETC.TGT.md), [C.SETRET](scalar/alu/C.SETRET.md). Preserve the compressed target occurrence marker and deferred alignment check. The return-address form writes both architectural ra and captured return state. |

## Repository dispositions

- **SUBW operand order is settled.** Compute `SrcL[31:0] - shifted[31:0]`
  and sign-extend the word result. The owner's phrase “subtract SrcL”
  reverses the direction if read literally. The owning `SUBWResult`, actual
  decoded `ScalarBinaryW` path and independent AVS assertion all agree.
  For SrcL=10, SrcR=3, modifier 10 and shift 1, the result is +16.
  [Owning ASL](../asl/scalar/alu/SUBW.asl),
  [decoded route](../asl/scalar/model/dispatch/alu.asl),
  [modifier AVS](../tests/asl/scalar/alu/SUBW/scalar-exec-subw-modifier-001.asl)
- **The unsigned long division and remainder forms have settled unsigned
  behavior.** The signed-minimum divided by minus-one sentence in HL.DIVU,
  HL.DIVUW, HL.REMU and HL.REMUW does not apply to their unsigned operand
  interpretation. The corresponding bit patterns produce quotient zero
  and remainder equal to the effective dividend, published in the order
  of the mnemonic. W forms sign-extend each low 32-bit result. The decoded
  branch and value functions select unsigned arithmetic, and the
  existing word-pair AVS points include a dividend with the top bit set.
  [Unsigned value functions](../asl/scalar/model/alu/semantics.asl),
  [decoded route](../asl/scalar/model/dispatch/alu.asl),
  [HL.DIVUW AVS](../tests/asl/scalar/alu/HL.DIVUW/scalar-exec-hl-divuw-pair-001.asl),
  [HL.REMUW AVS](../tests/asl/scalar/alu/HL.REMUW/scalar-exec-hl-remuw-pair-001.asl)
- **The shared commit-target signature now preserves both forms.**
  `SetCommitTarget(address, once)` writes the target. The compressed
  form passes TRUE to check and set its successful-occurrence marker.
  The full form passes FALSE and preserves the marker. Both defer target
  alignment validation to block commit. [Registry v0.3.0](SHARED_PRIMITIVES.md),
  [control state transitions](../asl/scalar/model/sys/semantics.asl#L359)

## Verification

- `python3 reader-asl/check_samples.py --scalar-alu` checks all 107
  expected paths, headers, Decode field references, helper calls, local name
  bindings, architectural writes and source links. It checks the three ALU
  gold samples and runs 20 chapter reference points for division, circular
  bitfields and concatenation, in addition to the original 14 Stage 1
  integer reference points.
- `python3 reader-asl/inventory.py --check` and
  `python3 scripts/project_asl_catalogs.py --check` reproduce the pinned
  inventory and confirm the canonical catalog projections. The numerical
  points are standalone Python calculations and the source checks are
  lexical. This chapter review does not constitute ASLRef execution or
  Stage 3 review.
