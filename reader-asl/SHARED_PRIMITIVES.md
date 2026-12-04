# PTO Reader ASL shared primitives

**Version 0.13.0 · Non-normative reader reference**

Baseline `da417d26816aaeaf859e68fa0df68ef1a43fefcb`. Each entry gives
the Reader signature, what it reads or returns, and any state effects.
An arrow introduces a return value. Brackets select a register,
dimension, or Tile. Assignment to an architectural accessor shows a write.
Source references identify the owning ASL paths for reconciliation.

## Find a primitive

Follow a topic below or search for the spelling in a Decode or Operation
fragment. Each indexed name has a stable `primitive-<lowercase-name>`
anchor. Overloads are listed together by operand type or profile.
For example, [`Reg5`](#primitive-reg5) describes register and queue
selectors, and [`FPAdd`](#primitive-fpadd) includes the Scalar and Tile
profiles. [Resolved context inputs](#resolved-context-inputs) covers
names such as `Bundle` and `Matrix` that expose earlier bindings.

| Topic | Entries |
| --- | --- |
| [Reader notation](#reader-notation) | [`Word`](#primitive-word), [`ElemBits`](#primitive-elembits), [`ToWord`](#primitive-toword), [`Min`](#primitive-min), [`Max`](#primitive-max), [`Append`](#primitive-append), [`None`](#primitive-none) |
| [Scalar state and control](#scalar-state-and-control) | [`Reg5`](#primitive-reg5), [`GPR`](#primitive-gpr), [`PEGPR`](#primitive-pegpr), [`TPC`](#primitive-tpc), [`SetCommitCondition`](#primitive-setcommitcondition), [`SetCommitTarget`](#primitive-setcommittarget), [`ReturnAddress`](#primitive-returnaddress), [`SystemRegister`](#primitive-systemregister), [`InstructionPCFault`](#primitive-instructionpcfault), [`IllegalInstruction`](#primitive-illegalinstruction) |
| [Numeric values and status](#numeric-values-and-status) | [`FPRounding`](#primitive-fprounding), [`RaiseFPFlags`](#primitive-raisefpflags), [`FPAdd`](#primitive-fpadd), [`FPSub`](#primitive-fpsub), [`FPMul`](#primitive-fpmul), [`FPDiv`](#primitive-fpdiv), [`FPFused`](#primitive-fpfused), [`Convert`](#primitive-convert), [`RoundIntegral`](#primitive-roundintegral), [`DecodeBundleRounding`](#primitive-decodebundlerounding), [`FPMaximumNumber`](#primitive-fpmaximumnumber), [`FPMinimumNumber`](#primitive-fpminimumnumber), [`FPIsNaN`](#primitive-fpisnan), [`FPIsSignalingNaN`](#primitive-fpissignalingnan), [`FPOrderedLess`](#primitive-fporderedless), [`FPSqrt`](#primitive-fpsqrt), [`FPExp`](#primitive-fpexp), [`FPReciprocal`](#primitive-fpreciprocal), [`FPLog`](#primitive-fplog), [`FPRsqrt`](#primitive-fprsqrt), [`FPCanonicalNaN`](#primitive-fpcanonicalnan), [`FPModulo`](#primitive-fpmodulo), [`ExactWidenToFP32`](#primitive-exactwidentofp32), [`NumericOne`](#primitive-numericone) |
| [Global memory](#global-memory) | [`MemRequest`](#primitive-memrequest), [`MemOrder`](#primitive-memorder), [`ProbeMem`](#primitive-probemem), [`MemRead`](#primitive-memread), [`ReadMemValue`](#primitive-readmemvalue), [`RecordMemRead`](#primitive-recordmemread), [`MemWrite`](#primitive-memwrite), [`ReadStoreByte`](#primitive-readstorebyte), [`MemFill`](#primitive-memfill), [`PreflightReadFootprint`](#primitive-preflightreadfootprint), [`AtomicAddress`](#primitive-atomicaddress), [`ProbeAtomic`](#primitive-probeatomic), [`BeginAtomic`](#primitive-beginatomic), [`EndAtomic`](#primitive-endatomic), [`Reserve`](#primitive-reserve), [`StoreIfReserved`](#primitive-storeifreserved), [`MemSnapshot64`](#primitive-memsnapshot64), [`MemWriteSnapshot64`](#primitive-memwritesnapshot64), [`RecordMemChunk`](#primitive-recordmemchunk), [`IndexedLaneOrder`](#primitive-indexedlaneorder), [`RecordPrefetch`](#primitive-recordprefetch), [`AtomicTStoreAdmitted`](#primitive-atomictstoreadmitted), [`AdmittedOccurrences`](#primitive-admittedoccurrences), [`GMFloatingAdd`](#primitive-gmfloatingadd), [`KeepPartialLoad`](#primitive-keeppartialload) |
| [Block state and Tile views](#block-state-and-tile-views) | [`LB`](#primitive-lb), [`LBPresent`](#primitive-lbpresent), [`SetDataAttributes`](#primitive-setdataattributes), [`CommitBlock`](#primitive-commitblock), [`OpenBlock`](#primitive-openblock), [`TileElementDescriptor`](#primitive-tileelementdescriptor), [`FieldPresent`](#primitive-fieldpresent), [`SetControlAttributes`](#primitive-setcontrolattributes), [`SetFixedPointAttributes`](#primitive-setfixedpointattributes), [`DecodePEMask`](#primitive-decodepemask), [`ScalarBindingSlot`](#primitive-scalarbindingslot), [`BindScalarIO`](#primitive-bindscalario), [`AppendLocalBinding`](#primitive-appendlocalbinding), [`AppendSharedBinding`](#primitive-appendsharedbinding), [`RecordZeroParticipation`](#primitive-recordzeroparticipation), [`OpenRangeGroup`](#primitive-openrangegroup), [`BindSubview`](#primitive-bindsubview), [`BindAssemble`](#primitive-bindassemble) |
| [Tile elements, masks and publication](#tile-elements-masks-and-publication) | [`DecodeTileType`](#primitive-decodetiletype), [`DecodePad`](#primitive-decodepad), [`Tile`](#primitive-tile), [`SharedTile`](#primitive-sharedtile), [`NewLocalTile`](#primitive-newlocaltile), [`NewSharedTile`](#primitive-newsharedtile), [`TileElementBits`](#primitive-tileelementbits), [`TileDataTypeIsSigned`](#primitive-tiledatatypeissigned), [`TileDataTypeIsFloating`](#primitive-tiledatatypeisfloating), [`TileDataTypeIsInteger`](#primitive-tiledatatypeisinteger), [`Elem`](#primitive-elem), [`PutElem`](#primitive-putelem), [`PredBit`](#primitive-predbit), [`PutPredBit`](#primitive-putpredbit), [`Active`](#primitive-active), [`Inactive`](#primitive-inactive), [`Pad`](#primitive-pad), [`PadBits`](#primitive-padbits), [`CellByte`](#primitive-cellbyte), [`PutCellByte`](#primitive-putcellbyte), [`CopyTilePayload`](#primitive-copytilepayload), [`PublishTile`](#primitive-publishtile), [`PublishTileGroup`](#primitive-publishtilegroup), [`CompleteSharedBindings`](#primitive-completesharedbindings) |
| [CUBE numeric steps](#cube-numeric-steps) | [`MatrixAccumulatorType`](#primitive-matrixaccumulatortype), [`FPDecode`](#primitive-fpdecode), [`ScaleMXOperand`](#primitive-scalemxoperand), [`MatrixBiasAdd`](#primitive-matrixbiasadd), [`MatrixScaleC`](#primitive-matrixscalec), [`MatrixQuantize`](#primitive-matrixquantize), [`MatrixMaximumStep`](#primitive-matrixmaximumstep) |
| [Scalar system effects and synchronization](#scalar-system-effects-and-synchronization) | [`CurrentACR`](#primitive-currentacr), [`RaiseTrap`](#primitive-raisetrap), [`RecordMaintenance`](#primitive-recordmaintenance), [`RecordDataFence`](#primitive-recorddatafence), [`EnterServiceRequest`](#primitive-enterservicerequest), [`ValidRecoveryContext`](#primitive-validrecoverycontext), [`RestoreRecoveryContext`](#primitive-restorerecoverycontext), [`BARGWordApplicable`](#primitive-bargwordapplicable), [`SystemRegisterWritePermitted`](#primitive-systemregisterwritepermitted), [`SystemRegisterSwapPermitted`](#primitive-systemregisterswappermitted), [`MessageBufferWritePreflight`](#primitive-messagebufferwritepreflight), [`ScalarEffectSucceeded`](#primitive-scalareffectsucceeded), [`MessageBufferEnabled`](#primitive-messagebufferenabled), [`MessageBufferSendPermitted`](#primitive-messagebuffersendpermitted), [`MessageBufferSendReceipt`](#primitive-messagebuffersendreceipt), [`ReportMessageBufferReplay`](#primitive-reportmessagebufferreplay), [`AdmitMessagePacket`](#primitive-admitmessagepacket), [`SetMessageBufferTXResult`](#primitive-setmessagebuffertxresult), [`HSCBEnabled`](#primitive-hscbenabled), [`CurrentWorkerHasMessage`](#primitive-currentworkerhasmessage), [`PreflightCoreSyncEnvelope`](#primitive-preflightcoresyncenvelope), [`ProgressEarlierCoreGM`](#primitive-progressearliercoregm), [`CoreSyncArrivalReady`](#primitive-coresyncarrivalready), [`CoreSyncPhase`](#primitive-coresyncphase), [`RecordCoreSyncArrival`](#primitive-recordcoresyncarrival), [`CoreSyncAllArrived`](#primitive-coresyncallarrived), [`CoreSyncGMComplete`](#primitive-coresyncgmcomplete), [`ReleaseCoreSyncPhase`](#primitive-releasecoresyncphase), [`ConsumeCoreSyncRelease`](#primitive-consumecoresyncrelease), [`ParkScalar`](#primitive-parkscalar) |
| [Frame and queue effects](#frame-and-queue-effects) | [`FrameCompleted`](#primitive-framecompleted), [`InsertQueueEntry`](#primitive-insertqueueentry), [`RemoveQueueHead`](#primitive-removequeuehead), [`QueueRelease`](#primitive-queuerelease), [`QueueAcquire`](#primitive-queueacquire), [`NotifyQueue`](#primitive-notifyqueue) |

## Values and execution boundaries

- Scalar operands use [Word](#primitive-word), and Tile elements use
  [ElemBits](#primitive-elembits). A [TileValue](#primitive-tilevalue)
  carries geometry, backing type, layout and definedness.
  A `PredicateValue` uses one bit per logical coordinate. Logical
  element indices are zero-based.
- Fragments may enter after the source-specific encoding, availability and operand checks. Successful Scalar decode enters an active block's inactive body before later applicability and operand checks. A later fault preserves that transition. An unmatched form leaves the body inactive. SYNC.CORE has a separate pre-entry envelope check. Ordinary scalar retirement advances TPC by the actual outer instruction length after successful effects. The Operation shows instruction-specific TPC, branch and block effects explicitly. [Scalar entry](../asl/scalar/model/dispatch/top-level.asl)
- Block headers collect state, and their presence bits distinguish absent fields from encoded zero. The bundle's selected operation interprets LB slots and B.DATR unions. Tile begins at block completion. Its Decode binds the resolved schema roles and the Operation uses their bound locals. The common boundary retains actual fault precedence, readiness, capacity validation, last-use and generation retirement.
- `PE_MASK` decides participation across PEs, and ExecutionMask decides active logical coordinates within a participating PE. Keep the early zero-participation return at the actual boundary for each form. Header placement and preflight may have different precedence across commands. Read valid source coordinates only where the source operation does. `Tile[n]` captures a value view, and `Elem` consumes a particular logical element.
- Accessors below use brackets. `let`, `var`, bit slicing, arithmetic, bitwise operators, `UInt`, `SInt`, `ZeroExtend`, `SignExtend`, `Zeros`, `LSL`, `LSR` and `ASR` use ASL1-style notation. Use explicit fixed-width slices before extension or signed interpretation. Decode may use ASL1 conditional expressions with `if … then … else …`.

## Reader notation

These notation primitives operate on local values. Lists, tuple iteration and sparse coordinate temporaries denote bounded sequences and records.

<a id="primitive-word"></a>

### Word

- `Word = bits(PTO_XLEN)`

The architecture word is 64 bits.

<a id="primitive-elembits"></a>

### ElemBits

- `ElemBits(t)`

A bitvector with width [TileElementBits](#primitive-tileelementbits)
for the selected type. Reader element widths are 4, 8, 16, 32 and 64
bits, including individual packed nibbles.

<a id="primitive-toword"></a>

### ToWord

- `ToWord(i: integer) → Word`

Keep the low 64 bits of an integer, including in strided byte-address expressions.

<a id="primitive-min"></a>
<a id="primitive-max"></a>

### Min, Max

- `Min(a: integer, b: integer) → integer`
- `Max(a: integer, b: integer) → integer`

Return the smaller or larger integer, respectively.

<a id="primitive-append"></a>

### Append

- `Append(list, value)`

Append one item to the local list.

<a id="primitive-none"></a>

### None

- `None`

An absent optional binding. Read that binding only when it is present.

## Scalar state and control

Show arithmetic and logical right modifiers as explicit operations until a repeated selector table has been reconciled. For ADD, `00` sign-extends the low word, `01` zero-extends it, `10` negates, and `11` preserves the source, before the encoded logical left shift. Logical-family `10` complements. The executable `ModifyScalarOperand` is in [Scalar ALU semantics](../asl/scalar/model/alu/semantics.asl).

<a id="primitive-reg5"></a>

### Reg5

- `Reg5[n: 0..31] → Word`
- `Reg5[d: 0..31] = x: Word`

| Access | Selector | Result or effect |
| --- | --- | --- |
| Read | 0–23 | Read the corresponding absolute GPR. |
| Read | 24–27 | Read T#1 through T#4 without consuming an entry. |
| Read | 28–31 | Read U#1 through U#4 without consuming an entry. |
| Write | 1–23 | Write the corresponding absolute GPR. |
| Write | 30, 31 | Push U or T, respectively. Use 31 for an implicit T push. |
| Write | 0, 24–29 | Discard the result. |

An instruction that snapshots both sources reads them before its first write.

**Source references**

Scalar operands, [operands.asl](../asl/scalar/model/types/operands.asl), `ReadReg5`, `WriteReg5`, `WriteCompressedTResult`

<a id="primitive-gpr"></a>

### GPR

- `GPR[n: 0..23] → Word`
- `GPR[d: 0..23] = x: Word`

Absolute register zero reads as zero and discards writes. Use for the forms with absolute-register contracts, including eligible AGU writeback and B.DIM.

**Source references**

Architecture, [scalar-registers.asl](../asl/arch/programming-model/scalar-registers.asl), `ReadGPR`, `WriteGPR`

<a id="primitive-pegpr"></a>

### PEGPR

- `PEGPR[pe: PE, n: 0..23] → Word`

Read absolute GPR from the explicitly named PE. Applies to per-PE bundle inputs even when another PE dispatches the operation.

**Source references**

Scalar operands, [operands.asl](../asl/scalar/model/types/operands.asl), `ReadPEAbsoluteGPROperand`

<a id="primitive-tpc"></a>

### TPC

- `TPC → Word`
- `TPC = address: Word`

Current thread PC, or successful instruction-specific transfer. At targets that require pre-transfer alignment checks, the fragment identifies the checked transfer boundary.

**Source references**

Architecture and Scalar BRU, [program-counter.asl](../asl/arch/state/program-counter.asl), `ReadTPC`, `WriteTPC`; [semantics.asl](../asl/scalar/model/bru/semantics.asl), `JumpRegister`

<a id="primitive-setcommitcondition"></a>

### SetCommitCondition

- `SetCommitCondition(test: boolean)`

Writes 0 or 1 into the CommitArgument and sets the condition-present flag. Also updates taken state if a bundle is active. Use an explicit comparison or boolean expression at the call site.

**Source references**

Scalar BRU, [semantics.asl](../asl/scalar/model/bru/semantics.asl), `ExecuteSetCommit`, `ExecuteSetCommitLogical`

<a id="primitive-setcommittarget"></a>

### SetCommitTarget

- `SetCommitTarget(address: Word, once: boolean)`

Replace the eligible active bundle's BARG.BPCN after its applicability checks. With `once=TRUE`, require and set the clear compressed-instruction occurrence marker. With `once=FALSE`, leave that marker intact. The later block commit checks alignment of the selected target.

**Source references**

Scalar control, [semantics.asl](../asl/scalar/model/sys/semantics.asl), `ScalarOperationApplicable`, `SetCommitTarget`, `SetCompressedCommitTarget`; Block [validation.asl](../asl/block/model/commit/validation.asl), `CompleteBundleAtWithAcceptedApplicabilityRules`

<a id="primitive-returnaddress"></a>

### ReturnAddress

- `ReturnAddress → Word`
- `ReturnAddress = address: Word`

Access the bundle return address. If a form also writes architectural Ra, show `GPR[10]` separately.

**Source references**

Scalar BRU, [semantics.asl](../asl/scalar/model/bru/semantics.asl), `SetReturnAddress`; Block [start.asl](../asl/block/model/dispatch/start.asl)

<a id="primitive-systemregister"></a>

### SystemRegister

- `SystemRegister[address: bits(24)] → Word`
- `SystemRegister[address: bits(24)] = x: Word`

Addressed system register access, including register-specific gating, read/write effects and write masks. Use the actual normalized address and keep authorization and source-read order. A swap must preserve its own combined access checks and write/read order.

**Source references**

Scalar SYS, [registers.asl](../asl/scalar/model/sys/registers.asl), `ReadSystemRegisterAddress`, `WriteSystemRegisterAddress`, `SwapSystemRegisterAddress`; register address type in [integer.asl](../asl/arch/data-types/integer.asl)

<a id="primitive-instructionpcfault"></a>
<a id="primitive-illegalinstruction"></a>

### InstructionPCFault, IllegalInstruction

- `InstructionPCFault(target: Word)`
- `IllegalInstruction()`

Raise the matching architectural instruction fault with the failing target or current instruction PC as its argument. Shared trap entry saves the pre-fault TPC and selects the trap vector. The fragment returns immediately.

**Source references**

Scalar BRU [semantics.asl](../asl/scalar/model/bru/semantics.asl), `JumpRegister`; Block [command-data-attributes.asl](../asl/block/model/dispatch/command-data-attributes.asl), reserved CMode; Architecture [fault-precision.asl](../asl/arch/memory-model/fault-precision.asl), `SetFaultWithCause`

## Numeric values and status

The numeric type arguments are format names or decoded format locals. Raw Scalar and Tile codes can have different meanings. For example scalar FP conversion has a different code space from BSTART DataType. Bind the mnemonic's own selector mapping before using a shared operation. Min/max, comparisons, integer division and shifts must retain their family-specific exceptional results. An ordinary integer expression remains visible in the mnemonic.

For floating unary operations, the explicit `TileSFU` argument selects
the Tile special-value and finite numeric profile. The original
three-argument signatures select the Scalar profile. The explicit
`TileFused` argument selects the TFMA special-case priority before the
shared fused step. The `TileArithmetic` argument selects the confirmed
profile at the applicable Tile operation call sites. These selectors carry no
architectural effects. The caller accumulates flags.

<a id="primitive-fprounding"></a>

### FPRounding

- `FPRounding() → RoundingMode`

Read Scalar active rounding from the architectural control. The caller supplies any fixed override declared for its form.

**Source references**

Scalar FSU, [scalar-fp.asl](../asl/scalar/model/fsu/scalar-fp.asl), `ScalarFPActiveRoundingMode`

<a id="primitive-raisefpflags"></a>

### RaiseFPFlags

- `RaiseFPFlags(flags: bits(5))`

Sticky OR into CORE_STATE[36:32]. NV, DZ, OF, UF, NX correspond to bits 0…4. Zero leaves existing status intact. For a Tile atomic publication group, collect flags until the commit boundary.

**Source references**

Architecture, [numeric-status.asl](../asl/arch/state/numeric-status.asl), `RecordNumericStatusFlags`

<a id="primitive-fpadd"></a>
<a id="primitive-fpsub"></a>
<a id="primitive-fpmul"></a>
<a id="primitive-fpdiv"></a>

### FPAdd, FPSub, FPMul, FPDiv

These primitives perform one typed addition, subtraction, multiplication
or division. They return the rounded result and the flags from that
step. The instruction publishes flags at its selected boundary.

**Scalar forms**

- `FPAdd(t: DataType, rounding: RoundingMode, x: ElemBits(t), y: ElemBits(t)) → (result: ElemBits(t), flags: bits(5))`
- `FPSub(t, rounding, x, y) → (result, flags: bits(5))`
- `FPMul(t, rounding, x, y) → (result, flags: bits(5))`
- `FPDiv(t, rounding, x, y) → (result, flags: bits(5))`

One format-specific operation, rounded to `t`, with the source-defined NaN, infinity, signed-zero and flag rules. Values carry the low format bits. Callers explicitly expose the selected format, normalization at the interface, rounding and status publication. Type coverage must agree with the instruction's own accepted and executable domains.

**Source references**

Scalar FSU, [scalar-fp.asl](../asl/scalar/model/fsu/scalar-fp.asl), `ScalarFPBinaryProfile`; [reference-quantization.asl](../asl/scalar/model/fsu/reference-quantization.asl), `ReferenceScalarFPBinarySpecial`, `ReferenceScalarFPFiniteBinary`; Tile [elementwise.asl](../asl/tile/model/execution/elementwise.asl), `TileProfileBinaryWithFlags`

**Tile add and divide**

- `FPAdd(t: DataType, rounding: RoundingMode, x: ElemBits(t), y: ElemBits(t), profile: TileArithmetic)`
- `FPDiv(t: DataType, rounding: RoundingMode, x: ElemBits(t), y: ElemBits(t), profile: TileArithmetic)`

Interpret both carriers under the selected format. TADD and TDIV extend their existing numerical operation to TF32, HF32, E4M3 and E5M2. Evaluate a finite sum or quotient and round once under RNE into the operation format. E4M3 finite overflow returns canonical quiet NaN with OF and NX. E4M3 finite nonzero division by signed zero returns canonical quiet NaN with DZ. Keep existing NaN, signed-zero and exception handling for the other supported cases, including NV for zero divided by zero.

**Source references**

Tile [elementwise.asl](../asl/tile/model/execution/elementwise.asl), `TileProfileBinaryWithFlags`; [binary profile](../asl/scalar/model/fsu/scalar-fp.asl), four-format pinned limit; [architecture decision 2A](STAGE_2_TILE_ARITHMETIC_CONVERSION.md#confirmed-architecture-decisions)

**Tile multiply and subtract**

- `FPMul(t: DataType, rounding: RoundingMode, x: ElemBits(t), y: ElemBits(t), profile: TileArithmetic)`
- `FPSub(t: DataType, rounding: RoundingMode, x: ElemBits(t), y: ElemBits(t), profile: TileArithmetic)`

Multiply in the row/column product reductions and MUL expansions, or subtract in the SUB expansions. Interpret both carriers in the selected format and round each finite result once under RNE. TF32, HF32, E4M3 and E5M2 use the same multiplication or subtraction special cases. E4M3 finite overflow returns canonical quiet NaN with OF and NX. The caller accumulates flags in scan order. The standalone TMUL and TSUB type domains follow their own Decode.

**Source references**

Tile [reduction step](../asl/tile/model/execution/reduction.asl#L57), [expansion step](../asl/tile/model/execution/expansion.asl#L28), [pinned binary profile](../asl/scalar/model/fsu/scalar-fp.asl#L376), [decision 1A](STAGE_2_TILE_REDUCTION_BROADCAST.md#confirmed-architecture-decisions)

**Exact inputs for CUBE multiply**

- `FPMul(t: DataType, rounding: RoundingMode, x: ExactFP, y: ExactFP) → (result: ElemBits(t), flags: bits(5))`

Exact-input form of the shared multiply. For CUBE, `t` is FP32. Apply the FP32 multiply special-value rules to the operand classes and signs. Any NaN and zero times infinity yield canonical quiet NaN. Infinity and zero use the product sign. For finite operands, multiply the exact values and round once in FP32, allowing gradual underflow and infinity on RNE overflow. The `FPAdd` on the rounded product and the FP32 running sum is a separate step. CUBE discards both steps' flags.

**Source references**

[FP32 binary special rules](../asl/scalar/model/fsu/reference-quantization.asl#L433), `ReferenceScalarFPBinarySpecial`; [FP32 encoding](../asl/scalar/model/fsu/reference-quantization.asl#L62); [decisions 1A and 2A](STAGE_2_TILE_CUBE.md#confirmed-architecture-decisions)

<a id="primitive-fpfused"></a>

### FPFused

**Scalar form**

- `FPFused(t: DataType, rounding: RoundingMode, addend: ElemBits(t), x: ElemBits(t), y: ElemBits(t), subtract_addend: boolean, negate_result: boolean) → (result: ElemBits(t), flags: bits(5))`

Form the exact product, add or subtract the addend, optionally negate the combined value, then round once to the format. Pass the original carriers to preserve the fused variant’s NaN and infinity rules and the profile’s zero encoding.

**Source references**

Scalar FSU, [scalar-fp.asl](../asl/scalar/model/fsu/scalar-fp.asl), `FPMulAdd`; [reference-scalar-fp-specials.asl](../asl/scalar/model/fsu/reference-scalar-fp-specials.asl), `ReferenceScalarFPFusedSpecial`

**Tile fused form**

- `FPFused(t: DataType, rounding: RoundingMode, addend: ElemBits(t), x: ElemBits(t), y: ElemBits(t), subtract_addend: boolean, negate_result: boolean, profile: TileFused)`

TFMA uses FALSE for both sign controls. Its invalid guard produces canonical quiet NaN and NV for a signaling input, an infinity multiplied by zero, or the source-defined opposite-infinity condition before entering the shared fused profile. Other operands use one fused operation and the fixed-rounding profile.

**Source references**

Tile [fused-multiply-add.asl](../asl/tile/model/execution/fused-multiply-add.asl), `TileFixedFusedMultiplyAddValue`, `TileProfileFusedMultiplyAdd`

<a id="primitive-convert"></a>

### Convert

- `Convert(src_type, dst_type, rounding, sat: boolean, x) → (result, flags: bits(5))`

A single typed conversion, including applicable integer signedness/domain, special values, rounding and saturation. Input and result carry the chosen format bits. Format-pair applicability and any Scalar carrier extension are explicit at the call site or in its preflight. The packed Tile branches operate on one logical carrier/lane per invocation. TCVT's shared preflight admits only the directed pairs listed in its Decode under decision 3A.

**Source references**

Scalar FSU, [scalar-fp.asl](../asl/scalar/model/fsu/scalar-fp.asl), `ScalarFPConvertProfile`, `ScalarFPToIntegerProfile`, `ScalarIntegerToFPProfile`; Tile [tcvt-conversion.asl](../asl/tile/model/numeric/tcvt-conversion.asl), `ReferenceTCVTConvert`; [formats.asl](../asl/tile/model/numeric/formats.asl), `TileConvertValue`

<a id="primitive-roundintegral"></a>

### RoundIntegral

- `RoundIntegral(t, rounding, sat: boolean, x) → (result, flags: bits(5))`

TCVT same-format round-to-integral specialization. Round nonintegral finite values and produce NX, preserve signed zero and infinities, and route NaNs through the existing canonicalization and signaling rules. The Decode selects this path with an explicit accepted rounding selector.

**Source references**

Tile numeric, [tcvt-conversion.asl](../asl/tile/model/numeric/tcvt-conversion.asl), `TCVTExplicitRoundIntegralSelected`, `ReferenceTCVTRoundIntegral`

<a id="primitive-decodebundlerounding"></a>

### DecodeBundleRounding

- `DecodeBundleRounding(code: bits(3)) → RoundingMode`

Explicit codes 001/010/011/100/101/110/111 select RNE/RTZ/RTM/RTP/RNA/RTO/RHB. The caller handles 000 as an operation default and checks legality of explicit modes.

**Source references**

Scalar FSU and Tile, [arithmetic.asl](../asl/scalar/model/fsu/arithmetic.asl), `DecodeBundleRoundingSelection`

<a id="primitive-fpmaximumnumber"></a>

### FPMaximumNumber

- `FPMaximumNumber(t: DataType, x: ElemBits(t), y: ElemBits(t)) → (value: ElemBits(t), flags: bits(5))`

Return the typed maximum for the admitted Scalar or Tile format. A single NaN selects the numeric operand, two NaNs select the format's canonical NaN, and signaling NaN contributes NV. A zero pair selects positive zero except when both are negative. An ordinary tie retains the first operand.

**Source references**

Scalar [scalar-fp.asl](../asl/scalar/model/fsu/scalar-fp.asl), `ScalarFPMinMax` and [fsu.asl](../asl/scalar/model/dispatch/fsu.asl) flag selection; Tile [minmax.asl](../asl/tile/model/execution/minmax.asl), `TileFloatingMinMaxValue`; Architecture [minmax.asl](../asl/arch/features/minmax.asl), `HardwareNumericFloatingMinMax`

<a id="primitive-fpminimumnumber"></a>

### FPMinimumNumber

- `FPMinimumNumber(t: DataType, x: ElemBits(t), y: ElemBits(t)) → (value: ElemBits(t), flags: bits(5))`

Return the typed minimum for the admitted Scalar or Tile format. A single NaN selects the number, two NaNs select canonical quiet NaN, and a signaling NaN contributes NV. A zero pair selects negative zero if either operand is negative zero. An ordinary tie selects the right encoding in Scalar or the first in Tile, with identical bits for valid ordinary ties. Admitted Tile formats use the same NaN and signed-zero rules.

**Source references**

Scalar FSU [scalar-fp.asl](../asl/scalar/model/fsu/scalar-fp.asl), `ScalarFPMinMax`, and [fsu.asl](../asl/scalar/model/dispatch/fsu.asl), flag selection; Tile [minmax.asl](../asl/tile/model/execution/minmax.asl), `TileFloatingMinMaxValue`; Architecture [minmax.asl](../asl/arch/features/minmax.asl), `HardwareNumericFloatingMinMax`

<a id="primitive-fpisnan"></a>
<a id="primitive-fpissignalingnan"></a>

### FPIsNaN, FPIsSignalingNaN

- `FPIsNaN(t: DataType, x: ElemBits(t)) → boolean`
- `FPIsSignalingNaN(t: DataType, x: ElemBits(t)) → boolean`

Classify a valid admitted Scalar or Tile encoding under the operation type. The signaling predicate identifies the signaling subset of NaNs. Neither predicate updates status.

**Source references**

Scalar FSU [scalar-fp.asl](../asl/scalar/model/fsu/scalar-fp.asl), `ScalarFPIsNaN`, `ScalarFPIsSignalingNaN`; Tile [comparison.asl](../asl/tile/model/execution/comparison.asl), `TileProfileFloatingCompare`

<a id="primitive-fporderedless"></a>

### FPOrderedLess

- `FPOrderedLess(t: DataType, x: ElemBits(t), y: ElemBits(t)) → boolean`

Compare two ordered values numerically in the admitted Scalar or Tile format, including infinities. Both zeros compare equal. Handle unordered NaN results and status at the call site.

**Source references**

Scalar FSU [scalar-fp.asl](../asl/scalar/model/fsu/scalar-fp.asl), `ScalarFPEncodingLess`; Tile [comparison.asl](../asl/tile/model/execution/comparison.asl), `TileFloatingOrderKey`, `TileProfileFloatingCompare`

<a id="primitive-fpsqrt"></a>

### FPSqrt

**Scalar form**

- `FPSqrt(t: DataType, rounding: RoundingMode, x: ElemBits(t)) → (result: ElemBits(t), flags: bits(5))`

Scalar FP64/FP32 square root with one format-encoding step using the active rounding mode. Preserve signed zero and positive infinity. Negative nonzero input produces canonical quiet NaN and NV. NaNs canonicalize, with NV for signaling NaN. The finite step uses the model's `SqrtRounded(x, 100)` reference value.

**Source references**

Scalar FSU [reference-scalar-fp-specials.asl](../asl/scalar/model/fsu/reference-scalar-fp-specials.asl), `ReferenceScalarFPUnarySpecial`, `ReferenceScalarFPUnaryProfile`; [arithmetic.asl](../asl/scalar/model/fsu/arithmetic.asl), `FloatingUnary`

**Tile form**

- `FPSqrt(t: DataType, rounding: RoundingMode, x: ElemBits(t), profile: TileSFU)`

Use Tile square root with the operation-fixed rounding. Preserve signed zeros and positive infinity. Negative nonzero inputs produce canonical quiet NaN with NV. NaNs canonicalize with NV for signaling input. Finite FP64 uses the dedicated reference square root. The other admitted formats use the rational square-root approximation.

**Source references**

Tile [unary.asl](../asl/tile/model/execution/unary.asl), `TileSFUUnarySpecialValue`; [reference-conversion.asl](../asl/tile/model/numeric/reference-conversion.asl), `ReferenceTileUnaryFinite`

<a id="primitive-fpexp"></a>

### FPExp

**Scalar form**

- `FPExp(t: DataType, rounding: RoundingMode, x: ElemBits(t)) → (result: ElemBits(t), flags: bits(5))`

Scalar FP64/FP32 exponential profile. The finite reference sums the Taylor terms for powers 0 through 18 and encodes the result using the active rounding mode. Positive infinity returns positive infinity, negative infinity returns positive zero, and NaNs canonicalize with NV for signaling NaN. The finite reference specifies its approximation and flag output through the value and encoding steps.

**Source references**

Scalar FSU [reference-scalar-fp-specials.asl](../asl/scalar/model/fsu/reference-scalar-fp-specials.asl), `ReferenceScalarFPUnaryProfile`; [arithmetic.asl](../asl/scalar/model/fsu/arithmetic.asl), `FloatingExponential`

**Tile form**

- `FPExp(t: DataType, rounding: RoundingMode, x: ElemBits(t), profile: TileSFU)`

Use the Tile natural exponential profile with fixed rounding. Signed zero produces one, positive infinity remains infinity and negative infinity produces +0. NaNs canonicalize with NV for signaling input. The pinned finite profile uses dedicated FP64 range reduction and the reduced Taylor series with repeated squaring for FP32, FP16 and BF16. Decision 2A for TEXP uses that same reduced kernel for TF32, HF32, E4M3 and E5M2. Encode the result under RNE in the selected format. E4M3 finite overflow returns canonical quiet NaN with OF and NX.

**Source references**

Tile [unary.asl](../asl/tile/model/execution/unary.asl), `TileSFUUnarySpecialValue`; [reference-conversion.asl](../asl/tile/model/numeric/reference-conversion.asl), `ReferenceTileExponentialFinite`, `ReferenceTileFP64ExponentialFinite`, `ReferenceTileUnaryFinite`

<a id="primitive-fpreciprocal"></a>

### FPReciprocal

**Scalar form**

- `FPReciprocal(t: DataType, rounding: RoundingMode, x: ElemBits(t)) → (result: ElemBits(t), flags: bits(5))`

Scalar FP64/FP32 reciprocal, rounding the finite nonzero reciprocal into the format. A signed zero yields infinity of that sign and DZ. A signed infinity yields zero of that sign. NaNs canonicalize, with NV for signaling NaN.

**Source references**

Scalar FSU [reference-scalar-fp-specials.asl](../asl/scalar/model/fsu/reference-scalar-fp-specials.asl), `ReferenceScalarFPUnarySpecial`, `ReferenceScalarFPUnaryProfile`

**Tile form**

- `FPReciprocal(t: DataType, rounding: RoundingMode, x: ElemBits(t), profile: TileSFU)`

Use Tile reciprocal with fixed rounding. Return the overflow result of the corresponding sign with DZ for signed zero, signed zero for signed infinity, and canonical quiet NaN with NV for signaling NaN. The finite nonzero path encodes the reciprocal. The operation's admitted types determine the available infinity encoding.

**Source references**

Tile [unary.asl](../asl/tile/model/execution/unary.asl), `TileSFUUnarySpecialValue`; [reference-conversion.asl](../asl/tile/model/numeric/reference-conversion.asl), `ReferenceTileUnaryFinite`

<a id="primitive-fplog"></a>

### FPLog

- `FPLog(t: DataType, rounding: RoundingMode, x: ElemBits(t))`

Use Tile natural logarithm with the operation-fixed rounding. One gives +0, signed zero gives negative infinity and DZ, positive infinity is unchanged, and negative nonzero values give canonical quiet NaN with NV. Canonicalize NaNs and set NV for signaling input. The positive finite kernel uses the source-defined normalization and logarithm series.

**Source references**

Tile [unary.asl](../asl/tile/model/execution/unary.asl), `TileSFUUnarySpecialValue`; [reference-conversion.asl](../asl/tile/model/numeric/reference-conversion.asl), `ReferenceTileLogarithmFinite`

<a id="primitive-fprsqrt"></a>

### FPRsqrt

- `FPRsqrt(t: DataType, rounding: RoundingMode, x: ElemBits(t))`

Use Tile reciprocal square root with the operation-fixed rounding. Signed zero gives infinity of the same sign and DZ, positive infinity gives +0, and negative nonzero values give canonical quiet NaN with NV. Canonicalize NaNs and set NV for signaling input. Encode the finite reciprocal of the reference square root.

**Source references**

Tile [unary.asl](../asl/tile/model/execution/unary.asl), `TileSFUUnarySpecialValue`; [reference-conversion.asl](../asl/tile/model/numeric/reference-conversion.asl), `ReferenceTileUnaryFinite`

<a id="primitive-fpcanonicalnan"></a>

### FPCanonicalNaN

- `FPCanonicalNaN(t: DataType) → ElemBits(t)`

Return the admitted format's canonical quiet NaN carrier. Pure. The caller supplies any invalid flag.

**Source references**

Architecture [mx-formats.asl](../asl/arch/features/mx-formats.asl), `HardwareNumericCanonicalNaNResult`; Tile [unary.asl](../asl/tile/model/execution/unary.asl), `TileFloatingUnaryValue`

<a id="primitive-fpmodulo"></a>

### FPModulo

- `FPModulo(t: DataType, rounding: RoundingMode, quotient_rounding: RoundingMode, x: ElemBits(t), y: ElemBits(t))`

For finite nonzero operands select q by rounding the exact quotient to an integer with `quotient_rounding`. Encode x − q × y with `rounding`. TREM and TREMS both select floor (RTM) for the quotient and use RNE to encode the result and produce its flags. The exceptional profile canonicalizes NaNs and invalid infinite dividends or zero divisors, reports NV for signaling NaNs or invalid operands, and returns the dividend for an infinite divisor or signed-zero dividend after those prior cases.

**Source references**

[TREM requirement](../asl/tile/elementwise-tile-tile/transcendental/TREM.asl); Tile [reference-conversion.asl](../asl/tile/model/numeric/reference-conversion.asl), `ReferenceTileFloatingModulo`

<a id="primitive-exactwidentofp32"></a>

### ExactWidenToFP32

- `ExactWidenToFP32(t: DataType, x: ElemBits(t)) → bits(32)`

Widen one FP16 or BF16 carrier to FP32. Preserve sign, finite value, infinity and NaN class and payload, including signaling encoding. Widening contributes no flags.

**Source references**

Tile [expdif.asl](../asl/tile/model/execution/expdif.asl), `ExactWidenFP16ToFP32`, `ExactWidenBF16ToFP32`

<a id="primitive-numericone"></a>

### NumericOne

- `NumericOne(t: DataType) → ElemBits(t)`

Return the multiplicative identity as a carrier of the selected operation width. Integer types use 1. FP64 uses 0x3FF0000000000000. FP32, TF32 and HF32 use 0x3F800000. FP16 uses 0x3C00, BF16 uses 0x3F80, E4M3 uses 0x38 and E5M2 uses 0x3C. Pure and flag-free.

**Source references**

Tile [reduction.asl](../asl/tile/model/execution/reduction.asl#L4), `TileReductionOneEncoding`

## Global memory

A `MemAccess` names a validated access, including the checked 64-byte
range used by DMA. A [MemRequest](#primitive-memrequest) specifies
ordering, scope and request class. Access widths are in bytes.

When a Scalar data access raises a synchronous fault, trap entry saves
the faulting instruction's TPC for reissue and selects the handler
vector as the live TPC. Operation returns at the failed probe without
sequential retirement. A scoped form saves the outer instruction TPC.
[Data access fault](../asl/scalar/model/agu/memory.asl),
[trap entry](../asl/arch/memory-model/fault-precision.asl),
[scoped reissue](../asl/scalar/model/dispatch/top-level.asl)

`MemRequest` admits two further classes. `IndexedGeneratedRequest` uses
IntraCore and the indexed load, store or RMW event path. `PrefetchRequest`
uses Private and the per-PE prefetch load event path. Both carry the
bundle's memory order. The bytes sampled by a packed prefetch are the
entire containing byte for each logical occurrence.
[Event definitions](../asl/arch/memory-model/atomicity.asl),
[prefetch footprint](../asl/tile/model/memory/gather-scatter.asl).

<a id="primitive-memrequest"></a>

### MemRequest

- `MemRequest(order: MemoryOrder, scope: ShareabilityDomain, request_class: RequestClass) → MemRequest`

Pure assembly of the selected memory event/access context. Scope is Private, IntraCore or InterCore. `ScalarRequest`, `AtomicRequest` and `TileRequest` select Scalar access, Scalar atomic/reservation and Tile protocols. `LegacyExcludedRequest` selects the DMA legacy access path. This Reader argument names the protocol. Scalar atomics retain Scalar event provenance and use the architecture’s distinct atomic obligation or event kind where applicable.

**Source references**

Scalar and TLSU, [Scalar entry](../asl/scalar/model/dispatch/top-level.asl), [scoped envelope](../asl/arch/dispatch/top-level.asl), [memory events](../asl/arch/memory-model/atomicity.asl)

<a id="primitive-memorder"></a>

### MemOrder

- `MemOrder(aq: boolean, rl: boolean) → MemoryOrder`

Map the bits to Relaxed, Acquire, Release or AcquireRelease for the selected family. Decode missing bits to their actual defaults.

**Source references**

[memory-model.asl](../asl/arch/data-types/memory-model.asl); Scalar [decode.asl](../asl/scalar/model/dispatch/decode.asl), `ScalarDecodedMemoryOrder`

<a id="primitive-probemem"></a>

### ProbeMem

- `ProbeMem(address: Word, bytes: integer, alignment: integer, write: boolean, request: MemRequest) → (ok: boolean, access: MemAccess)`

Apply the selected access contract and produce a usable access only on success. This boundary covers translation, permission and first applicable fault. Keep the failure disposition explicit when a loop retains earlier effects or when the probe is nonbinding. For paired forms, validate both accesses at the source-defined point before observable effects.

**Source references**

Scalar AGU, [memory.asl](../asl/scalar/model/agu/memory.asl), `ProbeDataAccess`, `RaiseDataAccessFault`; [agu.asl](../asl/scalar/model/dispatch/agu.asl), pair load/store dispatch; Tile [load-store.asl](../asl/tile/model/memory/load-store.asl), `ProbeTileMemoryAccess`

<a id="primitive-memread"></a>

### MemRead

- `MemRead(access: MemAccess) → Word`

Read exactly the checked byte width, little-endian, and zero-extend the result. Record the read event when the selected access calls for one. The caller specifies sign extension or packed subelement extraction.

When sampling and recording occur at distinct points, use
[ReadMemValue](#primitive-readmemvalue) and
[RecordMemRead](#primitive-recordmemread).

**Source references**

Scalar AGU, [memory.asl](../asl/scalar/model/agu/memory.asl), `LoadTranslatedUnsigned`, `LoadWithOrder`; Tile [load-store.asl](../asl/tile/model/memory/load-store.asl), `LoadTileMemoryElement`

<a id="primitive-readmemvalue"></a>
<a id="primitive-recordmemread"></a>

### ReadMemValue, RecordMemRead

- `ReadMemValue(access: MemAccess) → Word`
- `RecordMemRead(access: MemAccess, x: Word)`

The first samples the checked little-endian bytes without a separate event. The second records that read's value, order and request context. Paired Scalar loads sample both values before emitting either event. Frame restore validates a loaded return address before emitting its event or writing the destination.

**Source references**

[Scalar paired loads](../asl/scalar/model/dispatch/agu.asl), `ExecuteDecodedAGULoadPair`; [frame restore](../asl/block/model/lifecycle/lifetime.asl), `ExecuteFrameLoadStep`; [memory](../asl/scalar/model/agu/memory.asl), `LoadTranslatedUnsigned`

<a id="primitive-memwrite"></a>

### MemWrite

- `MemWrite(access: MemAccess, x: Word)`

Write the low accessed bytes little-endian. Apply reservation invalidation and the matching store-event rule. The caller shows any pre-read byte merge or source normalization.

**Source references**

Scalar AGU, [memory.asl](../asl/scalar/model/agu/memory.asl), `StoreTranslated`, `StoreTranslatedForMemoryRequest`, `StoreWithOrder`; Tile [load-store.asl](../asl/tile/model/memory/load-store.asl), `StoreTileMemoryElement`, `StoreIndexedMemoryElement`

<a id="primitive-readstorebyte"></a>

### ReadStoreByte

- `ReadStoreByte(access: MemAccess) → bits(8)`

Read exactly one already translated containing byte at a checked packed-nibble store target. Preserves the other nibble and creates no standalone read event.

**Source references**

TLSU, [load-store.asl](../asl/tile/model/memory/load-store.asl), `StoreTileMemoryElement`

<a id="primitive-memfill"></a>

### MemFill

- `MemFill(access: MemAccess, byte: bits(8))`

Set every byte of a prevalidated MSET range to the operand byte and apply its reservation invalidation rule. `ProbeMem` may bind a checked whole nonempty MSET range at alignment one. The caller shows preflight, width and value; zero length skips the access. The baseline fill has no ordinary per-byte memory event.

**Source references**

[Memory command](../asl/block/model/commit/effects.asl), `ExecuteMemorySet`; [translated fill](../asl/scalar/model/agu/memory.asl), `StoreTranslatedFillModelBoundedForMemoryRequest`

<a id="primitive-preflightreadfootprint"></a>

### PreflightReadFootprint

- `PreflightReadFootprint(addresses: sparse coordinates of integer addresses, bytes: integer, request: MemRequest) → boolean`

Validate translated/permission/alignment checks and wide-address bounds for the complete set before any explicit read event. A padding coordinate has no address. Failure takes the source-defined fault path.

**Source references**

Weight TLSU, [weight-to-shared-gm.asl](../asl/block/model/memory/weight-to-shared-gm.asl), `BundleWeightTLOADPreflightGM`

<a id="primitive-atomicaddress"></a>

### AtomicAddress

- `AtomicAddress(address: Word, far_hint: boolean) → Word`

Select the address under the admitted Scalar routing hint. The reference maps both hint values to the supplied architectural address.

**Source references**

Scalar AMO, [semantics.asl](../asl/scalar/model/amo/semantics.asl), `AtomicAddress`

<a id="primitive-probeatomic"></a>

### ProbeAtomic

- `ProbeAtomic(address: Word, bytes: integer, request: MemRequest) → (ok: boolean, access: AtomicAccess)`

Validate the RMW's read and write accesses, including equal translated location, before any RMW read or store. For indexed forms that require complete footprint preflight, validate all active lanes before entering the effect loop.

**Source references**

Scalar AMO, [semantics.asl](../asl/scalar/model/amo/semantics.asl), `AtomicReadModifyWrite`, `CompareAndSwap`; Tile [gm-atom-red-execution.asl](../asl/tile/model/memory/gm-atom-red-execution.asl), `GMRunAtomicToValue`

<a id="primitive-beginatomic"></a>

### BeginAtomic

- `BeginAtomic(access: AtomicAccess) → (txn: AtomicTxn, old: Word)`

Start one prevalidated RMW and sample its zero-extended old bytes. That read belongs to the atomic event. For indexed forms, use the selected lane serialization order.

**Source references**

Scalar AMO and indexed TLSU, read portions of the `ProbeAtomic` source mappings

<a id="primitive-endatomic"></a>

### EndAtomic

- `EndAtomic(txn: AtomicTxn, write: boolean, value: Word)`

Finish the RMW as one event. Record the access-width value supplied by the caller and the write-performed bit. Store those bytes and invalidate matching reservations only when write is true. On CAS mismatch, Scalar CAS supplies the replacement and MGATHER_CAS supplies the sampled old value.

**Source references**

Scalar [CAS](../asl/scalar/model/amo/semantics.asl), `CompareAndSwap`; indexed [result](../asl/tile/model/memory/gm-atom-red.asl), `GMAtomicResult`; indexed [event](../asl/tile/model/memory/gm-atom-red-execution.asl), `GMRunAtomicToValue`

<a id="primitive-reserve"></a>
<a id="primitive-storeifreserved"></a>

### Reserve, StoreIfReserved

- `Reserve(address: Word, bytes: integer, request: MemRequest) → (ok: boolean, old: Word)`
- `StoreIfReserved(address: Word, bytes: integer, value: Word, request: MemRequest) → (ok: boolean, stored: boolean)`

LR reads and sets the scoped reservation. SC follows the distinct checked reservation test, clearing and conditional store path. Here `ok` reports successful instruction-side access validation; `stored` selects the instruction's architectural SC result code.

**Source references**

Scalar AMO, [semantics.asl](../asl/scalar/model/amo/semantics.asl), `LoadReserved`, `StoreConditional`; Scalar AGU [memory.asl](../asl/scalar/model/agu/memory.asl), reservation matching and invalidation

<a id="primitive-memsnapshot64"></a>

### MemSnapshot64

- `MemSnapshot64(access: MemAccess) → bits(512)`

Snapshot the 64 bytes of the validated DMA source with the lowest-address byte in bits 7:0. The snapshot has no standalone event.

**Source references**

Scalar DMA [memory.asl](../asl/scalar/model/agu/memory.asl), `LoadTranslatedBytes64`; [semantics.asl](../asl/scalar/model/amo/semantics.asl), `ExecuteScalarDMACopy64Core`

<a id="primitive-memwritesnapshot64"></a>

### MemWriteSnapshot64

- `MemWriteSnapshot64(access: MemAccess, data: bits(512))`

Write the previously snapshotted 64-byte range in the same byte order and invalidate overlapping reservations using the legacy request rule. Emit descriptor events separately.

**Source references**

Scalar DMA [memory.asl](../asl/scalar/model/agu/memory.asl), `StoreTranslatedBytes64`; [semantics.asl](../asl/scalar/model/amo/semantics.asl), `ExecuteScalarDMACopy64Core`

<a id="primitive-recordmemchunk"></a>

### RecordMemChunk

- `RecordMemChunk(access: MemAccess, chunk: integer {0..7}, value: Word)`

Emit the DMA relaxed eight-byte memory event at the validated range address plus `8 * chunk`. The access determines load or store direction. The explicit value comes from the existing snapshot, and this event does not access memory again.

**Source references**

Scalar DMA [semantics.asl](../asl/scalar/model/amo/semantics.asl), `ExecuteScalarDMACopy64Core`; [atomicity.asl](../asl/arch/memory-model/atomicity.asl), `RecordLoadEvent`, `RecordStoreEvent`

<a id="primitive-indexedlaneorder"></a>

### IndexedLaneOrder

- `IndexedLaneOrder(entries: list of indexed occurrences) → sequence of indexed occurrences`

Enumerate each enabled store or RMW occurrence exactly once after successful preflight. The allowed implementation-defined permutation preserves multiplicity for aliased addresses and the association with each origin coordinate. The mnemonic still shows each observable transfer or RMW.

**Source references**

[Indexed stores](../asl/tile/model/memory/gather-scatter.asl), `MSCATTER`, `MSCATTER_MASK`; [indexed RMWs](../asl/tile/model/memory/gm-atom-red-execution.asl), `GMRunAtomicToValue`, `GM_RED_VALUE`, `GM_RED_POPC`

<a id="primitive-recordprefetch"></a>

### RecordPrefetch

- `RecordPrefetch(access: MemAccess, pe: 0..3)`

Sample the already checked physical bytes and record one Private Prefetch load event under the recorded PE and order. Call it only after the entire four-PE footprint is validated. There is no destination.

**Source references**

[Prefetch](../asl/tile/model/memory/gather-scatter.asl), `TPREFETCHCore`; [events](../asl/arch/memory-model/atomicity.asl), `RecordPrefetchLoadEventForAgent`

<a id="primitive-atomictstoreadmitted"></a>

### AtomicTStoreAdmitted

- `AtomicTStoreAdmitted() → boolean`

Test for the current PE's already captured Atomic TSTORE obligation, including captured requests whose service completed or was cancelled. The entry skips recapture when this is true. `AdmittedOccurrences` carries each immutable occurrence into scheduled service.

**Source references**

[Atomic TSTORE entry](../asl/block/model/dispatch/tlsu-atomic-tstore.asl), `ExecuteBundleAtomicTSTOREOperation`; [obligation lifetime](../asl/arch/memory-model/atomic-tstore-obligations.asl)

<a id="primitive-admittedoccurrences"></a>

### AdmittedOccurrences

- `AdmittedOccurrences(mode: 0..7, t: DataType, entries: list of (AtomicAccess, ElemBits(t))) → service sequence of (AtomicAccess, integer, DataType, ElemBits(t))`

Preserve a validated Atomic TSTORE request's mode, data type, snapshot, addresses, active coordinates and context. Verify mixed-size overlap constraints before admission. Expose outstanding occurrences exactly once with allowed serialization. A retry or a continued service step uses the previously admitted values. Pre-first-effect cancellation and irrevocable drain retain their model boundary.

**Source references**

TLSU, [atomic TSTORE admission](../asl/block/model/dispatch/tlsu-atomic-tstore.asl), [capture and progress](../asl/tile/model/memory/atomic-tstore.asl), [obligations](../asl/arch/memory-model/atomic-tstore-obligations.asl)

<a id="primitive-gmfloatingadd"></a>

### GMFloatingAdd

- `GMFloatingAdd(t: DataType, old: ElemBits(t), input: ElemBits(t)) → ElemBits(t)`

GM ADD step for FP64/FP32/FP16/BF16. Use nearest-even rounding with the GM profile's canonical NaN, infinities and signed-zero behavior. No Scalar/Tile sticky flag publication.

**Source references**

TLSU, [gm-atom-red.asl](../asl/tile/model/memory/gm-atom-red.asl), `GMFloatingAddPTX`

<a id="primitive-keeppartialload"></a>

### KeepPartialLoad

- `KeepPartialLoad(d: LoadTarget, result: TileValue)`

Finish the selected first-fault path for a TLSU load. Preserve any completed reads and partial payload/definedness already allowed by that path. Carries no successful publication, completion or whole-parent-ready effect.

**Source references**

TLSU, [load-store.asl](../asl/tile/model/memory/load-store.asl), `TLOADToValue`; [shared-movement.asl](../asl/tile/model/memory/shared-movement.asl), `TLOADShared`; [shared-tlsu.asl](../asl/block/model/dispatch/shared-tlsu.asl), failed candidate handling

## Block state and Tile views

Reader Decode binds raw encoded fields, or names the accepted bundle command and its slot/role when the value comes from earlier header work. Map absent controls in the page where the defaults affect behavior. `LocalTarget`, `SharedTarget`, `LocalSource`, `SharedSource`, and `ExecutionMask` are resolved context values. Their binding uses the per-family source map, including `BundleTileInstructionOperands` and the closed schema. They are types for describing interfaces; they do not introduce another decoded-op data structure or a family executor.

Command Decode matches the form and checks raw operand legality at the
common entry. Shared command placement and stream rules keep their source
order. Non-modifiers close the previous range group before the command's
own action. Successful header commands retire by the actual encoding
length. Header bindings leave operand payload access and publication to
the selected block operation.
[Command entry](../asl/block/model/dispatch/top-level.asl),
[shared dispatch boundary](../asl/block/model/dispatch/commands.asl)

<a id="primitive-lb"></a>
<a id="primitive-lbpresent"></a>

### LB, LBPresent

- `LB[i: 0..2] → Word`
- `LB[i: 0..2] = x: Word`
- `LBPresent(i: 0..2) → boolean`

Bundle-local dimensions and presence. Accept a single write to each slot per header. The setter records presence after placement succeeds. The caller applies truncation and interprets default values and roles.

**Source references**

Block, [dimensions.asl](../asl/block/model/schema/dimensions.asl), `SetBundleDimension`; [reset.asl](../asl/block/model/lifecycle/reset.asl)

<a id="primitive-setdataattributes"></a>

### SetDataAttributes

- `SetDataAttributes(type_code: bits(5), layout_code: bits(5), pad_or_id: bits(2), mode: bits(3), rounding: bits(3), sat: boolean, canonicalize: boolean, invert: boolean, zero: boolean)`

Publish one successfully validated B.DATR header record, marking the attribute record present. Stores the raw union and control selections. The owning Tile Decode determines whether they mean padding, byte ID, CCTRL or another accepted use.

**Source references**

Block, [command-data-attributes.asl](../asl/block/model/dispatch/command-data-attributes.asl), `SetBundleDataAttributesFromCommand`; [control-state.asl](../asl/block/model/state/control-state.asl), `SetBundleDataAttributeState`

<a id="primitive-commitblock"></a>

### CommitBlock

- `CommitBlock(continuation: Word) → completed: boolean`

Attempt completion of the active predecessor/header/body, including Tile work and commit-selected continuation. False leaves the caller on the modeled rejection, wait or incomplete path. Show the BSTART condition for installing a new block only when retirement selects the fetched instruction.

**Source references**

Block, [validation.asl](../asl/block/model/commit/validation.asl), `CompleteBundleAtWithAcceptedApplicabilityRules`

<a id="primitive-openblock"></a>

### OpenBlock

- `OpenBlock(start: Word, kind, transfer, target: Word, fallthrough: Word, return_target: Word, taken: boolean, operation)`

Initialize the fresh BARG, header controls and operation descriptor following validated transfer and predecessor selection. For System, pass the published Fallthrough transfer, zero BPCN and false TAKEN. Check the computed next TPC before predecessor completion. A BSTART retains its encoded carrier for consumers such as SYNC.CORE. Opening a Tile block schedules its description for later completion.

**Source references**

Block, [start.asl](../asl/block/model/dispatch/start.asl), `ExecuteDecodedBundleStartWithAcceptedApplicabilityRules`; [begin.asl](../asl/block/model/lifecycle/begin.asl), `BeginBundleAt`

<a id="primitive-tileelementdescriptor"></a>

### TileElementDescriptor

- `TileElementDescriptor(mode: bits(2), selector: bits(7), t: bits(5)) → BlockDescriptor`

Decode the accepted TEPL carrier to a Tile-element block descriptor with mode, selector, encoded type and no branch type. Check carrier, applicability and engine before any predecessor effect.

**Source references**

Block, [decode.asl](../asl/block/model/dispatch/decode.asl), `DecodeBundleOperationDescriptor`; [start.asl](../asl/block/model/dispatch/start.asl)

<a id="primitive-fieldpresent"></a>

### FieldPresent

- `FieldPresent(field: EncodedField) → boolean`

In Decode, query whether the already matched form carries this raw field. The argument names the field and is never a read of its value. The caller supplies the other form's default or fixed meaning. Pure.

**Source references**

Block [command entry](../asl/block/model/dispatch/commands.asl), `CommandOperandPresent`; [decoder generator](../scripts/generate-asl-decoders)

<a id="primitive-setcontrolattributes"></a>

### SetControlAttributes

- `SetControlAttributes(trap: boolean, atomic: boolean, acquire: boolean, release: boolean, remote: boolean, dimension_reduction: boolean)`

Latch the six controls and mark the single B.CATR record present in the live header. Block commit applies the controls.

**Source references**

Block [attributes.asl](../asl/block/model/schema/attributes.asl), `SetBundleControlAttributeState`; [validation.asl](../asl/block/model/commit/validation.asl), `CompleteBundleAtWithAcceptedApplicabilityRules`

<a id="primitive-setfixedpointattributes"></a>

### SetFixedPointAttributes

- `SetFixedPointAttributes(pre_quant: bits(6), activation: bits(3), group_n_code: bits(4), row_max: boolean, group_max: boolean, row_max_init: boolean, max_abs: boolean, trans_a: boolean, trans_b: boolean, scale_c: boolean)`

Apply header-local mode and cross-field legality before latching the controls and marking the B.FPATR descriptor present. The selected matrix operation consumes it.

**Source references**

Block [attributes.asl](../asl/block/model/schema/attributes.asl), `SetBundleFixedPointAttributeState`; [B.FPATR](../asl/block/attributes/B.FPATR.asl), `BundleFPATRFieldsLegal`

<a id="primitive-decodepemask"></a>

### DecodePEMask

- `DecodePEMask(mode: bits(3)) → bits(4)`

Map modes 000, 001, 010, 011, 100, 101, 110, 111 to 0000, 1000, 0100, 0010, 0001, 1100, 1110, 1111 respectively. Mask bits 3 through 0 select PEs 0 through 3. Pure.

**Source references**

Block [bundle-encoding.asl](../asl/block/model/schema/bundle-encoding.asl), `PEMaskOfPEMode`

<a id="primitive-scalarbindingslot"></a>

### ScalarBindingSlot

- `ScalarBindingSlot() → integer {0..1}`

Query the next B.IOR slot from the selected stream and first-record presence. Common placement checks that the slot may be written. Pure.

**Source references**

Block [scalar-schema.asl](../asl/block/model/dispatch/scalar-schema.asl), `BundleMultiIORBindingIndex`

<a id="primitive-bindscalario"></a>

### BindScalarIO

- `BindScalarIO(slot: 0..1, d: 0..23, n0: 0..23, n1: 0..23, n2: 0..23, arity: 1 or 3, exec_mask: boolean)`

Record the absolute GPR selectors, binding presence, encoded source capacity and execution-mask flag. Update the contiguous second-record marker for an eligible indexed TLSU first record. The operation schema determines effective arity and reads GPR values at consumption.

**Source references**

Block [scalar-bindings.asl](../asl/block/model/operands/scalar-bindings.asl), `SetBundleScalarBindingWithExecutionMask`; [indexed-tlsu-range-command-stream.asl](../asl/block/model/dispatch/indexed-tlsu-range-command-stream.asl), `BundleMarkIndexedTLSURangeMaskSecondPending`

<a id="primitive-appendlocalbinding"></a>

### AppendLocalBinding

- `AppendLocalBinding(has_dst: boolean, dst: 0..3, size: 0..10, mask: bits(4), has_src0: boolean, src0: 0..63, has_src1: boolean, src1: 0..63, reuse0: boolean, reuse1: boolean, last: boolean) → appended: boolean`

Append one effective B.IOT record under the selected operation's shared checks. Store the indicated relative source selectors, reuse bits, destination hand and capacity, mask and closing bit. Return false after an append fault, without opening a new range group. Destination allocation and relative-source resolution happen at the operation boundary.

**Source references**

Block [tile-bindings.asl](../asl/block/model/operands/tile-bindings.asl), `AddBundleTileBindingWithReuse`, `MarkBundleTileBindingSourcesRelative`; [commands.asl](../asl/block/model/dispatch/commands.asl)

<a id="primitive-appendsharedbinding"></a>

### AppendSharedBinding

- `AppendSharedBinding(id: 0..63, size: 0..12, mask: bits(4), reuse: boolean) → appended: boolean`

Append one effective B.IOS record after shared checks. Retain its absolute Shared identity, zero-size source or positive-size destination, mask and source reuse. Return false after an append fault, without opening a new range group. The operation later resolves payload generation and capacity.

**Source references**

Block [shared-bindings.asl](../asl/block/model/operands/shared-bindings.asl), `BindBundleSharedIOWithReuse`; [commands.asl](../asl/block/model/dispatch/commands.asl)

<a id="primitive-recordzeroparticipation"></a>

### RecordZeroParticipation

- `RecordZeroParticipation()`

Set the header's zero-participation marker. The caller checks that the block is in its header and separately opens the discarded syntactic group. This operation adds no effective binding.

**Source references**

Block [commands.asl](../asl/block/model/dispatch/commands.asl), B.IOT and B.IOS zero-mask paths

<a id="primitive-openrangegroup"></a>

### OpenRangeGroup

- `OpenRangeGroup(kind: Local or Shared, discarded: boolean, source0: boolean, source1: boolean, destination: boolean)`

Open one immediately following modifier group for the new binder. Set available roles and clear their used markers. A live group identifies the just-appended binding. A discarded group records syntax only. Shared has no source1 role.

**Source references**

Block [range-modifiers.asl](../asl/block/model/operands/range-modifiers.asl), `OpenBundleRangeTileGroup`, `OpenBundleRangeSharedGroup`

<a id="primitive-bindsubview"></a>

### BindSubview

- `BindSubview(second: boolean, n: 0..23, imm: bits(11), size: 1..12, offset: Word)`

Attach raw selector, immediate, range code and captured offset to the selected source in the live open range group. Mark the role used. A Shared binding accepts only its source0 role. The caller checks placement and zero participation.

**Source references**

Block, [range-modifiers.asl](../asl/block/model/operands/range-modifiers.asl), `BundleRangeSubviewLegal`, `RecordBundleRangeSubview`

<a id="primitive-bindassemble"></a>

### BindAssemble

- `BindAssemble(init: boolean, last: boolean, n: 0..23, imm: bits(11), size: 1..12, offset: Word)`

In the validated live group, record the writer range and mark its destination role used. INIT uses the allocating destination. For a Local continuation, require reuse and reclassify the final source as the ParentRef before recording. For a Shared continuation, require reuse and bind the writer to a source-form Shared record whose destination role resolves at block completion. Reuse failure raises the modeled fault before modifying the carrier.

**Source references**

Block [range-modifiers.asl](../asl/block/model/operands/range-modifiers.asl), `BundleRangeAssembleLegal`, `RecordBundleRangeAssemble`, `BundleSharedDestinationAssemblyPolicyLegal`

## Tile elements, masks and publication

The prepared Local target determines physical allocation and layout.
Valid numeric values use the BSTART operation interpretation or the
mnemonic's separately decoded destination type. The source accessor
keeps the retained descriptor and carrier bits. Acquire element values
under the applicable ExecutionMask at the call site. Combine active
numeric status and publish with the result where the accepted operation
defines flags.

Ordered reduction keeps the axis traversal in the calling instruction.
The ADD and DIV expansions and TADD-based sums inherit the existing
`TileArithmetic` profile from their explicit typed-operation contracts.
This profile keeps the width, rounding, exceptions and flags for each
step. Reductions consume every coordinate. Expansion checks the mapped
destination coordinate before reading any source element it uses.
[Reduction step](../asl/tile/model/execution/reduction.asl),
[expansion step and ExecutionMask contract](../asl/tile/model/execution/expansion.asl),
[confirmed arithmetic profile](STAGE_2_TILE_ARITHMETIC_CONVERSION.md#confirmed-architecture-decisions)

<a id="primitive-decodetiletype"></a>

### DecodeTileType

- `DecodeTileType(code: bits(5)) → DataType`

Bind a concrete admitted BSTART or B.DATR format to the Tile type name. Preserve the distinct DTYPE_NONE selection before calling the helper. Scalar conversion uses its own map.

**Source references**

Architecture, [tile-data-types.asl](../asl/arch/data-types/tile-data-types.asl), `TileDataTypeFromEncoding`; Block [descriptor-legality.asl](../asl/block/model/dispatch/descriptor-legality.asl)

<a id="primitive-decodepad"></a>

### DecodePad

- `DecodePad(bits: bits(2)) → PadValue`

Maps explicit 00/01/10/11 to Zero/Max/Min/Null. The caller preserves operation-specific omission and union interpretation.

**Source references**

Block, [control-state.asl](../asl/block/model/state/control-state.asl), `CurrentBundlePadValue`

<a id="primitive-tile"></a>
<a id="primitive-sharedtile"></a>

### Tile, SharedTile

- `Tile[n: LocalSource] → TileValue`
- `SharedTile[n: SharedSource] → TileValue`

Capture the resolved pre-write Local value or the bound ready Shared generation/view. Preserve backing type, logical geometry and descriptor pitch. Source binding and dependency consumption follow the actual block effect boundary.

**Source references**

Block, [tile-bindings.asl](../asl/block/model/operands/tile-bindings.asl), `ResolveBundleRelativeTileSources`; [subview-descriptor.asl](../asl/block/model/operands/subview-descriptor.asl), `BundleTileSourceIndex`; [shared-bindings.asl](../asl/block/model/operands/shared-bindings.asl), `RequireBundleSharedSourcePayloads`; Tile [unary.asl](../asl/tile/model/execution/unary.asl), source snapshot

<a id="primitive-newlocaltile"></a>

### NewLocalTile

- `NewLocalTile(d: LocalTarget) → TileValue`

Obtain the working value for the validated destination. The target fixes shape, backing format, layout and storage capacity through its source-specific Decode. Carries no publication effect; reuse a prepared parent/fragment only when that target schema permits it.

**Source references**

Block, [destination-operation.asl](../asl/block/model/dispatch/destination-operation.asl), `ResolveBundleTileDestinationsForOperationAndWriterEffects`; Tile [types.asl](../asl/tile/model/state/types.asl), `TileOutputValueTarget`

<a id="primitive-newsharedtile"></a>

### NewSharedTile

- `NewSharedTile(d: SharedTarget) → TileValue`

Obtain the working Shared candidate/fragment with the target's shape, layout and generation context. It does not establish whole-parent readiness or publication.

**Source references**

TLSU, [shared-movement.asl](../asl/tile/model/memory/shared-movement.asl), `TLOADShared`; [weight-to-shared-execution.asl](../asl/block/model/dispatch/weight-to-shared-execution.asl), candidate construction

<a id="primitive-tileelementbits"></a>
<a id="primitive-tiledatatypeissigned"></a>
<a id="primitive-tiledatatypeisfloating"></a>

### TileElementBits, TileDataTypeIsSigned, TileDataTypeIsFloating

- `TileElementBits(t: DataType) → integer`
- `TileDataTypeIsSigned(t: DataType) → boolean`
- `TileDataTypeIsFloating(t: DataType) → boolean`

Query the width of one logical element, signed integer classification and floating classification. Decoding selects operation type explicitly. Backing type still governs storage and layout.

**Source references**

Tile, [descriptors.asl](../asl/tile/model/state/descriptors.asl), `TileElementBits`; [elements.asl](../asl/tile/model/definedness/elements.asl), `TileDataTypeIsSigned`, `TileDataTypeIsFloating`

<a id="primitive-tiledatatypeisinteger"></a>

### TileDataTypeIsInteger

- `TileDataTypeIsInteger(t: DataType) → boolean`

Query the selected type's integer classification. Pure.

**Source references**

Tile, [elements.asl](../asl/tile/model/definedness/elements.asl), `TileDataTypeIsInteger`

<a id="primitive-elem"></a>

### Elem

- `Elem(tile: TileValue, r: integer, c: integer) → ElemBits(t)`

Read one logical carrier at `(r,c)`, mapping through the backing layout and any packed lane. Its interpretation comes from the operation's bound type.

**Source references**

Tile, [packed-boundary.asl](../asl/tile/model/definedness/packed-boundary.asl), `TileReadLogicalElement`; [elements.asl](../asl/tile/model/definedness/elements.asl), `TileLogicalLinearIndex`

<a id="primitive-putelem"></a>

### PutElem

- `PutElem(tile: TileValue, r: integer, c: integer, x: ElemBits(t)) → TileValue`

Replace one working logical element with the correctly sized carrier. Publication and region definedness belong to the selected completion path.

**Source references**

Tile, [packed-boundary.asl](../asl/tile/model/definedness/packed-boundary.asl), `TileInfoWithLogicalElement`, `TileInfoWithLogicalElementAndDefined`; [elements.asl](../asl/tile/model/definedness/elements.asl), `TileWithValidRegionDefined`

<a id="primitive-predbit"></a>
<a id="primitive-putpredbit"></a>

### PredBit, PutPredBit

- `PredBit(tile: PredicateValue, r: integer, c: integer) → bit`
- `PutPredBit(tile: PredicateValue, r: integer, c: integer, b: bit) → PredicateValue`

Read or update a logical predicate through the admitted carrier. Packed RowMajor stores one bit per logical predicate. CUBE PredicateCell stores the canonical zero or one byte at each logical predicate coordinate, in its own carrier geometry. The caller shows compare or select.

**Source references**

Tile, [elements.asl](../asl/tile/model/definedness/elements.asl), `TilePredicateBitFromInfo`, `TileInfoWithPredicateBit`

<a id="primitive-active"></a>

### Active

- `Active(mask: ExecutionMask, r: integer, c: integer) → boolean`

Use the resolved coordinate domain and captured GPR or PredicateCELL mask, including invert. No mask enables every valid coordinate. Accept a mask local explicitly.

**Source references**

Tile, [execution-mask-state.asl](../asl/tile/model/execution/execution-mask-state.asl), `BundleExecutionMaskActiveAt`, `BundleExecutionMaskCoordinateBit`

<a id="primitive-inactive"></a>

### Inactive

- `Inactive(mask: ExecutionMask, r: integer, c: integer) → ElemBits(t)`

Return the source-defined zero or the saved merge-base element at the inactive coordinate. Use only for destinations with that accepted inactive policy. Stores, predicate-only effects and reductions may instead skip an effect or use their own rule.

**Source references**

Tile, [execution-mask-state.asl](../asl/tile/model/execution/execution-mask-state.asl), `BundleExecutionMaskDestinationValue`

<a id="primitive-pad"></a>

### Pad

- `Pad(tile: TileValue, pad: PadValue) → TileValue`

Apply selected padding to the operation's physical tail and preserve its valid region. Null leaves the tail undefined. Zero, Max and Min use the format's defined encoding. For packed RowMajor predicates and CUBE PredicateCell, the selected predicate padding boundary determines the physical mask payload and definedness.

**Source references**

Tile, [elements.asl](../asl/tile/model/definedness/elements.asl), `TileWithPadding`, `TilePadValueForDataType`, `PredicateTileWithPadding`

<a id="primitive-padbits"></a>

### PadBits

- `PadBits(t: DataType, pad: PadValue) → ElemBits(t)`

Form the typed Zero, Max or Min encoding. Null maps to zero where the instruction explicitly fills and defines a slot, including indexed gather initialization. `Pad` separately selects whether the physical tail is written or left undefined.

**Source references**

[Tile padding values](../asl/tile/model/definedness/elements.asl), `TilePadValueForDataType`; [indexed gather](../asl/tile/model/memory/gather-scatter-values.asl), `MGATHERToValue`, `MGATHER_MASKToValue`

<a id="primitive-cellbyte"></a>

### CellByte

- `CellByte(tile: TileValue, row: integer, byte: integer) → bits(8)`

Read one logical byte within the selected CELL row. For elements of eight bits or more, byte lanes are numbered from low bits to high bits within the element. Packed four-bit elements form one containing byte from adjacent logical nibbles, low nibble first. A missing high nibble reads zero. Pure.

**Source references**

[Layout legality](../asl/tile/model/legality/layout-rearrangement.asl), `TileReadCellByte`

<a id="primitive-putcellbyte"></a>

### PutCellByte

- `PutCellByte(tile: TileValue, row: integer, byte: integer, value: bits(8)) → TileValue`

Replace one logical byte in the working Tile. Preserve other in-width lanes, and write only present logical nibbles in a packed byte. Output publication is explicit.

**Source references**

[Rearrangement](../asl/tile/model/execution/rearrangement.asl), `TileInfoWithCellByte`

<a id="primitive-copytilepayload"></a>

### CopyTilePayload

- `CopyTilePayload(dst: TileValue, src: TileValue) → TileValue`

Copy raw payload and definition state by physical row and column, including
packed element state, per-row packed padding, and the separate slack lane, into
a working target whose descriptor was prepared separately. Defined physical
padding keeps its value and definition bit. Undefined elements stay undefined.
The target retains its descriptor. The call site may recompute aggregate
definedness before publication.

**Source references**

[TMOV](../asl/tile/model/memory/shared-movement.asl), `TMOV`; [GMOV](../asl/tile/model/memory/shared-movement-values.asl), `GMOVFromSourceTileToValue`; [ordinary Shared TMOV decision](STAGE_3.md#confirmed-tmov-decisions)

<a id="primitive-publishtile"></a>

### PublishTile

- `PublishTile(d: LocalTarget, tile: TileValue)`
- `PublishTile(d: SharedTarget, tile: TileValue)`

Commit the complete result at the owning form's publication boundary, including descriptor and definedness. Shared publication follows the bound writer range, whole-parent readiness and generation rules. Do not use this as a substitute for load partial-progress effects or for a form with no Tile result.

**Source references**

Block, [local-generation.asl](../asl/block/model/operands/local-generation.asl), `CommitBundleLocalGenerationWithWriterEffects`; [shared-generation.asl](../asl/block/model/operands/shared-generation.asl), `CommitBundleSharedGenerationCandidate`; Tile [postprocess.asl](../asl/tile/model/execution/postprocess.asl), `CommitMatrixResultToValues`

<a id="primitive-publishtilegroup"></a>

### PublishTileGroup

- `PublishTileGroup(outputs: list of (LocalTarget, TileValue), flags: bits(5))`

Publish every listed prepared result together in one non-faulting commit
and merge the supplied numeric flags at that boundary.

For a single result without coupled numeric status, use
[PublishTile](#primitive-publishtile).

**Source references**

[CUBE result publication](../asl/tile/model/execution/postprocess.asl), `CommitMatrixResultToValues`; [TCVT publication](../asl/tile/model/numeric/formats.asl)

<a id="primitive-completesharedbindings"></a>

### CompleteSharedBindings

- `CompleteSharedBindings()`

Consume the current attempt's accepted ordinary Shared bindings and complete their eligible Shared source last uses. Preserve reused destinations and sources marked for reuse. Call at the owning successful attempt boundary, including an admitted zero-row matrix PE or an excluded PE of a nonempty Shared TMOV. This action publishes no Tile result or Local allocation.

**Source references**

Block [bindings and last use](../asl/block/model/operands/shared-bindings.asl), `ConsumeBundleSharedBindings`, `FinalizeBundleSharedLastUseSources`; [matrix completion](../asl/block/model/dispatch/cube-tmatmul.asl); [Shared TMOV completion](../asl/block/model/dispatch/shared-tlsu.asl)

## CUBE numeric steps

The instruction shows the K traversal, when each scaling or bias step runs, and where its result is written.

<a id="primitive-matrixaccumulatortype"></a>

### MatrixAccumulatorType

- `MatrixAccumulatorType(t: DataType) → DataType`

Resolve the ordinary CUBE input class to accumulator format FP32, S32 or U32. Both primaries must have the same admitted numeric class. Pure.

**Source references**

CUBE, [matrix-shape.asl](../asl/tile/model/legality/matrix-shape.asl), `TileOrdinaryMatrixAccumulatorType`; [elements.asl](../asl/tile/model/definedness/elements.asl), `TileMatrixAccumulatorDataType`

<a id="primitive-fpdecode"></a>

### FPDecode

- `FPDecode(t: DataType, x: ElemBits(t)) → ExactFP`

Interpret one admitted logical floating element in its own format. `ExactFP` retains an exact finite value with sign, including signed zero, or the signed infinity or NaN class. Packed formats take the one nibble selected by `Elem`. The decode has no rounding or status effect.

**Source references**

[Finite decomposition](../asl/arch/data-types/numeric-formats.asl#L3), `TileNumericFiniteDecomposition`; [classification](../asl/arch/features/mx-formats.asl), `TileNumericValueClass`; [decision 1A](STAGE_2_TILE_CUBE.md#confirmed-architecture-decisions)

<a id="primitive-scalemxoperand"></a>

### ScaleMXOperand

- `ScaleMXOperand(t: DataType, x: ExactFP, scale: bits(8) or bits(32), lane: integer) → ExactFP`

Apply the decoded positive scale exactly. E8M0 codes 0x00..0xfe give `2^(UInt(scale) − 127)`, and 0xff gives quiet NaN. For HiF4X2 the U32 scale contains E6M2 in bits [7:0]. Its finite value has bias 48 and two fraction bits, and low byte 0xff gives quiet NaN. With `lane` the index within the 64-lane group, add the exponents from bits `8 + lane DIVRM 8` and `16 + lane DIVRM 4` to the finite scale's exponent. A finite positive scale preserves a primary zero or infinity's sign. A quiet-NaN scale supplies a quiet NaN to the product. No intermediate rounding or status effect.

**Source references**

[MX type and grouping](../asl/tile/model/legality/matrix-functions.asl#L5); [E8M0](../asl/arch/data-types/formats/e8m0.asl); [HiF4 scale](../asl/arch/data-types/formats/hif4-scale.asl); [decision 2A](STAGE_2_TILE_CUBE.md#confirmed-architecture-decisions)

<a id="primitive-matrixbiasadd"></a>

### MatrixBiasAdd

- `MatrixBiasAdd(t: DataType, sum: Word, bias: ElemBits(t)) → Word`

Add one Bias element after the K fold. S32 and U32 keep the low 32 bits. FP32 uses `FPAdd(FP32, RNE, sum[31:0], bias)`, including its NaN, infinity and signed-zero rules. Return the low sum bits in a Word. Discard the step flags.

**Source references**

[BIAS placement](../asl/tile/model/execution/cube.asl), `MatrixBiasResult`; [baseline bias addition](../asl/tile/model/execution/matrix-scale.asl), `TileProfileMatrixBias`; [decision 1A](STAGE_2_TILE_CUBE.md#confirmed-architecture-decisions)

<a id="primitive-matrixscalec"></a>

### MatrixScaleC

- `MatrixScaleC(x: ElemBits(FP32), exponent: ElemBits(U8)) → (value: Word, flags: bits(5))`

For finite nonzero C, scale by `2^(-UInt(exponent))` and round to FP32 using RNE. Preserve the encoded signed zero, infinity or NaN and return zero new flags in those cases. Accumulate the returned flags for the normal raw or final publication boundary.

**Source references**

[CScale contract](../asl/block/attributes/B.FPATR.asl#L50); [scaling and initial value](../asl/tile/model/execution/matrix-scale.asl), `TileProfileMatrixCScale`, `MatrixInitialAccumulatorValue`

<a id="primitive-matrixquantize"></a>

### MatrixQuantize

- `MatrixQuantize(x: Word, quant_mode: bits(6), relu_mode: bits(3), dst: DataType, rounding: RoundingMode, sat: boolean, q: Word, a: Word) → (value: ElemBits(dst), flags: bits(5))`

One FPATR final-output numeric step. All-zero quant/activation passes the value through. Shift modes perform the selected S32→S16 shift and encoding. Other modes select multiplier from the quant parameter or negative-lane activation, then apply the selected offset and encode. FPATR fixed rounding modes override bundle rounding, and special/nonfinite values and flags follow the selected rule. The caller shows which scalar/vector inputs apply per column.

**Source references**

CUBE, [matrix-postprocess.asl](../asl/tile/model/execution/matrix-postprocess.asl), `MatrixFPATREffectiveControl`, `MatrixPostQuantBaseWithFlags`; [matrix-quantization.asl](../asl/tile/model/execution/matrix-quantization.asl)

<a id="primitive-matrixmaximumstep"></a>

### MatrixMaximumStep

- `MatrixMaximumStep(t: DataType, absolute: boolean, x: ElemBits(t), y: ElemBits(t)) → (value: ElemBits(t), flags: bits(5))`

One typed maximum. With MaxAbs, take both magnitudes first. S32 minimum saturates to S32 maximum and contributes OF. Floating max uses the Tile maximum-number rule. Combine the step and magnitude flags.

**Source references**

CUBE, [postprocess.asl](../asl/tile/model/execution/postprocess.asl), `TileProfileMatrixReductionStepWithFlags`; [matrix-postprocess.asl](../asl/tile/model/execution/matrix-postprocess.asl), `MatrixReductionAbsoluteWithFlags`

## Scalar system effects and synchronization

<a id="primitive-currentacr"></a>

### CurrentACR

- `CurrentACR() → integer {0..15}`

Read the active access-control ring. Pure.

**Source references**

[Access control](../asl/arch/system-registers/access-control.asl), `CurrentACR`

<a id="primitive-raisetrap"></a>

### RaiseTrap

- `RaiseTrap(fault: FaultCode, address: Word, cause: bits(24))`
- `RaiseTrap(fault: FaultCode, address: Word)`

Take the selected synchronous fault, preserving the owning path's snapshot, trap number, address and vector rules. The two-argument form supplies zero cause. This path does not retire the current instruction normally.

**Source references**

[Trap entry](../asl/arch/memory-model/fault-precision.asl), `SetFaultWithCause`, `SetFault`

<a id="primitive-recordmaintenance"></a>

### RecordMaintenance

- `RecordMaintenance(operation: MaintenanceOperation, operand: Word)`

Record the exact operation and operand at successful completion. The caller shows the epoch and prerequisites.

**Source references**

[SYS maintenance](../asl/scalar/model/sys/semantics.asl), `ExecuteMaintenance`

<a id="primitive-recorddatafence"></a>

### RecordDataFence

- `RecordDataFence(predecessor: bits(4), successor: bits(4))`

Record the ordering event when event capture is enabled. The caller shows the mask assignments, reservation and instruction visibility effects.

**Source references**

[SYS fence](../asl/scalar/model/sys/semantics.asl), `FenceData`; [events](../asl/arch/memory-model/atomicity.asl), `RecordDataFenceEvent`

<a id="primitive-enterservicerequest"></a>

### EnterServiceRequest

- `EnterServiceRequest(target: integer {0..15}, resume: Word, cause: bits(24))`

Enter the prevalidated service trap at the selected ACR. Save the faulting context with the supplied resume TPC, establish trap number 6 and handler origin, and select its vector.

**Source references**

[Service entry](../asl/arch/memory-model/fault-precision.asl), `RaiseServiceRequest`

<a id="primitive-validrecoverycontext"></a>
<a id="primitive-restorerecoverycontext"></a>

### ValidRecoveryContext, RestoreRecoveryContext

- `ValidRecoveryContext(ring: integer {0..15}) → boolean`
- `RestoreRecoveryContext(ring: integer {0..15})`

Read-only recoverability check of the saved frame and its extended context register values, followed where selected by restoring and consuming that frame. The mnemonic determines validation, commit and restore order.

**Source references**

[Recovery](../asl/arch/state/trap-context.asl), `TrapContextRecoverable`, `RecoverTrapContext`

<a id="primitive-bargwordapplicable"></a>

### BARGWordApplicable

- `BARGWordApplicable(id: bits(12)) → boolean`

Test the selected BARG word under the current block kind and phase. Pure.

**Source references**

[BARG](../asl/block/model/state/barg.asl), `CurrentBARGWordApplicable`

<a id="primitive-systemregisterwritepermitted"></a>
<a id="primitive-systemregisterswappermitted"></a>

### SystemRegisterWritePermitted, SystemRegisterSwapPermitted

- `SystemRegisterWritePermitted(address: bits(24)) → boolean`
- `SystemRegisterSwapPermitted(address: bits(24)) → boolean`

Check access and register class before reading the GPR source or triggering a register side effect. A swap requires the combined permissions and admitted swap address class.

**Source references**

[Addressed registers](../asl/scalar/model/sys/registers.asl), `SystemRegisterWritePermitted`, `SystemRegisterSwapPermitted`

<a id="primitive-messagebufferwritepreflight"></a>
<a id="primitive-scalareffectsucceeded"></a>

### MessageBufferWritePreflight, ScalarEffectSucceeded

- `MessageBufferWritePreflight(address: bits(24)) → boolean`
- `ScalarEffectSucceeded() → boolean`

The first gates a Message Buffer write at the addressed-register effect boundary and passes other register classes. The second reports whether the attempted Scalar effect reached its successful boundary without a fault or a blocked execution.

**Source references**

[Message Buffer access](../asl/arch/state/message-buffer.asl), `MessageBufferWritePreflight`; [register dispatch](../asl/scalar/model/sys/registers.asl)

<a id="primitive-messagebufferenabled"></a>
<a id="primitive-messagebuffersendpermitted"></a>

### MessageBufferEnabled, MessageBufferSendPermitted

- `MessageBufferEnabled() → boolean`
- `MessageBufferSendPermitted() → boolean`

Select the issuing context's enabled Message Buffer path, then perform its operational-access check. Failed access takes the source-defined fault or blocked path.

**Source references**

[Message Buffer access](../asl/arch/state/message-buffer.asl), `MessageBufferEnabledForCurrentContext`, `MessageBufferOperationalAccessPermitted`

<a id="primitive-messagebuffersendreceipt"></a>
<a id="primitive-reportmessagebufferreplay"></a>

### MessageBufferSendReceipt, ReportMessageBufferReplay

- `MessageBufferSendReceipt() → (replayed: boolean, receipt: Receipt)`
- `ReportMessageBufferReplay(receipt: Receipt, control: Word)`

Find the retained receipt for this dynamic send; when found, report the original or malformed replay result by comparing control and preserve the once-only admission.

**Source references**

[Send receipts](../asl/arch/state/message-buffer-send.asl), `FindMessageBufferReplayReceipt`, `ReportMessageBufferReplay`

<a id="primitive-admitmessagepacket"></a>
<a id="primitive-setmessagebuffertxresult"></a>

### AdmitMessagePacket, SetMessageBufferTXResult

- `AdmitMessagePacket(control: Word, destination: bits(32), count: integer) → MessageBufferResult`
- `SetMessageBufferTXResult(result: MessageBufferResult)`

Apply the chosen packet's admission, draining and capacity rules, including exact staging snapshot, identity and receipt on success. The second publishes the result code and validity. The mnemonic exposes the permitted packet fields and replay order.

**Source references**

[Packet admission](../asl/arch/state/message-buffer-send.asl), `AdmitMessageBufferPacket`, `CaptureMessageBufferReplayReceipt`, `ExecuteMessageBufferSend`

<a id="primitive-hscbenabled"></a>
<a id="primitive-currentworkerhasmessage"></a>

### HSCBEnabled, CurrentWorkerHasMessage

- `HSCBEnabled() → boolean`
- `CurrentWorkerHasMessage() → boolean`

Test HSCB bank enable and the issuing worker's queued-message eligibility. Use `MessageBufferEnabled()` for the separate current-context enable check.

**Source references**

[Worker wait](../asl/arch/state/hscb-dispatch.asl), `HSCBWorkerHasMessage`, `HSCBObserveWaitEvent`

<a id="primitive-preflightcoresyncenvelope"></a>

### PreflightCoreSyncEnvelope

- `PreflightCoreSyncEnvelope() → boolean`

Validate the exact SYNC envelope, continuation and current invocation before ordinary Scalar body entry. Failure follows the identified fault path.

**Source references**

[SYNC owner](../asl/scalar/sys/SYNC.CORE.asl), `PreflightSyncCoreEnvelope`

<a id="primitive-progressearliercoregm"></a>
<a id="primitive-coresyncarrivalready"></a>

### ProgressEarlierCoreGM, CoreSyncArrivalReady

- `ProgressEarlierCoreGM() → boolean`
- `CoreSyncArrivalReady() → boolean`

Allow earlier GM effects to progress at the SYNC boundary. A fault prevents arrival. Eligibility separately checks older fault-capable obligations of the issuing PE.

**Source references**

[SYNC owner](../asl/scalar/sys/SYNC.CORE.asl), `ExecuteSyncCore`; [GM obligations](../asl/arch/memory-model/gm-obligations.asl); [collective state](../asl/arch/state/core-synchronization.asl)

<a id="primitive-coresyncphase"></a>
<a id="primitive-recordcoresyncarrival"></a>

### CoreSyncPhase, RecordCoreSyncArrival

- `CoreSyncPhase(site: Word) → (present: boolean, phase: CoreSyncPhase)`
- `RecordCoreSyncArrival(phase: CoreSyncPhase)`

Resolve or allocate the current core, invocation and generation record under the declared site. False preserves the applicable fault or wait boundary. Record this PE's arrival and program order only once.

**Source references**

[Collective phase](../asl/arch/state/core-synchronization.asl), `SyncCore`

<a id="primitive-coresyncallarrived"></a>
<a id="primitive-coresyncgmcomplete"></a>

### CoreSyncAllArrived, CoreSyncGMComplete

- `CoreSyncAllArrived(phase: CoreSyncPhase) → boolean`
- `CoreSyncGMComplete(phase: CoreSyncPhase) → boolean`

Query the full four-PE arrival mask and the required earlier kernel-origin GM effects for each PE's captured arrival order, respectively.

**Source references**

[Collective readiness](../asl/arch/state/core-synchronization.asl), `TryCompleteCoreSynchronization`

<a id="primitive-releasecoresyncphase"></a>
<a id="primitive-consumecoresyncrelease"></a>
<a id="primitive-parkscalar"></a>

### ReleaseCoreSyncPhase, ConsumeCoreSyncRelease, ParkScalar

- `ReleaseCoreSyncPhase(phase: CoreSyncPhase)`
- `ConsumeCoreSyncRelease() → boolean`
- `ParkScalar()`

Release one generation, record collective order, invalidate the four PE reservations, and retain per-PE release tokens. Consumption advances this PE's generation/epoch only for its matching retained release. Parking records a blocked attempt without advancing TPC.

**Source references**

[Collective release](../asl/arch/state/core-synchronization.asl), `ReleaseCoreSyncGeneration`, `ConsumeCoreSyncRelease`, `SyncCore`

## Frame and queue effects

<a id="primitive-framecompleted"></a>

### FrameCompleted

- `FrameCompleted(start: 2..23, end: 2..23, size: integer, entry: boolean)`

Publish last-frame metadata and update frame depth on a successful complete attempt. Clear the retained active flag. The mnemonic shows the return transfer at the owning completion boundary.

**Source references**

[Frame completion](../asl/block/model/lifecycle/lifetime.asl), `CompleteFrameTemplate`

<a id="primitive-insertqueueentry"></a>
<a id="primitive-removequeuehead"></a>

### InsertQueueEntry, RemoveQueueHead

- `InsertQueueEntry(address: Word, value: Word, at_head: boolean, release_epoch: integer)`
- `RemoveQueueHead(address: Word) → QueueEntry`

Update the checked ordered queue, adjusting count once for a successful insertion or removal. The returned head carries its Word and release epoch. The mnemonic checks queue state and selects the control and result.

**Source references**

[Queue operations](../asl/arch/programming-model/general-queue-management.asl), `PushGQMQueueEntry`, `PopGQMQueueEntry`

<a id="primitive-queuerelease"></a>
<a id="primitive-queueacquire"></a>
<a id="primitive-notifyqueue"></a>

### QueueRelease, QueueAcquire, NotifyQueue

- `QueueRelease() → integer`
- `QueueAcquire(epoch: integer)`
- `NotifyQueue(address: Word)`

Publish a queue release stamp, observe a popped nonzero release stamp where acquire is selected, or record the queue notification with its exact address.

**Source references**

[Queue effects](../asl/block/model/commit/effects.asl), `ExecuteQueuePush`, `ExecuteQueuePop`, `ExecuteQueueMove`; [notification](../asl/arch/programming-model/general-queue-management.asl), `BroadcastGQMEvent`

## Resolved context inputs

These are named read-only views of earlier Decode or bundle binding
work. They carry only the members listed here. They have no execution
effect. Boolean members end in `present` or otherwise identify the
stated selection. A source accessor with an absent binding is never
evaluated. A conditional choice between a Local and Shared source is
a reference whose domain is fixed by the same condition at access. `CurrentPE` is the selected PE identity. `valid_rows` and
`valid_cols` are logical counts, `layout` is a descriptor layout, and
`data_type` is its backing type.

[Block and RangeGroup](#primitive-block) · [Bundle](#primitive-bundle) · [Predicate](#primitive-predicate) · [TLSU](#primitive-tlsu) · [IndexedTLSU](#primitive-indexedtlsu) · [Peer](#primitive-peer) · [Matrix](#primitive-matrix) · [Generation](#primitive-generation) · [Move and TileValue](#primitive-move) · [LocalTarget](#primitive-localtarget) · [Scalar system state](#primitive-controlrequest) · [RecoveryContext and BARGWord](#primitive-recoverycontext) · [Transfer state](#primitive-barg) · [Frame and Copy](#primitive-frame) · [Hint and Queue](#primitive-hint)

<a id="primitive-block"></a>
<a id="primitive-rangegroup"></a>

### Block and RangeGroup

`Block.active` exposes active block state. `Block.in_header` is true
for an active block whose body has not entered. `Block.operation_valid`,
`Block.operation_class`, `Block.selector_valid` and `Block.selector`
expose the selected descriptor. `Block.tgpr2t` queries the TGPR2T
selection used by the B.IOR stream.
`RangeGroup.discarded` identifies the zero-participation syntactic
range group. [Header state](../asl/block/model/state/control-state.asl),
[range group](../asl/block/model/operands/range-modifiers.asl),
[GPR stream selection](../asl/block/model/dispatch/scalar-schema.asl)

`Block.kind` is the current BARG block kind. `Block.sequential_pc` is
its declared sequential continuation. `BARG.bpcn` reads the active
block's commit target for the retiring Standard or Floating predecessor.

<a id="primitive-bundle"></a>

### Bundle

`Bundle.participating` is the resolved PE participation. `data_type`
is the BSTART DataType code. `datr_present`, `datr_type`, `layout_code`,
`pad_or_id`, `rmode`, `cmode`, `saturating` and `canonicalize` are
the raw B.DATR latch and its presence. `local_source0` and
`local_source1` are the resolved ordinary Local source slots.
`local_source2` is the resolved third source from the second B.IOT,
including TFMA's addend, MGATHER_CAS's replacement Tile and
MSCATTER_MASK's operation MaskTile.
`local_target` is the prepared logical result descriptor. `layout`
is the resolved numeric operand layout. `predicate_cell` indicates
the PredicateCell logical form. `scalar_reg` is the resolved absolute
scalar GPR selector. Ordinary Tile–Scalar defaults the omitted selector
to GPR0. A compare or select schema locates its scalar separately
from predicate and ExecutionMask words.
`execution_mask` captures the per-coordinate mask and merge policy.
`execution_mask_present` indicates a bound mask. `zero_inactive`
indicates its ZERO writeback policy.
`memory_order` is the order selected by B.CATR aq/rl.
[Bundle bindings and schemas](../asl/block/model/dispatch/tile-instruction-operands.asl),
[Tile completion](../asl/block/model/dispatch/tile-execution.asl),
[bundle controls](../asl/block/model/state/control-state.asl),
[Tile–Scalar bindings](../asl/block/model/dispatch/tile-scalar-schema.asl)

<a id="primitive-predicate"></a>

### Predicate

`Predicate.gpr_carrier` selects the CUBE operation predicate GPR form.
`Predicate.source` is the resolved packed RowMajor or PredicateCell
operation selector. `Predicate.true_source` and `false_source` are the
corresponding Local data roles. `Predicate.low_reg` and `high_reg`
bind the operation-owned select mask GPRs. Use `high_reg` only for the
admitted two-word 8-bit form. `Predicate.dest_reg` binds the compare
GPR destination. These are operation predicate roles. The independent
ExecutionMask uses the Bundle inputs above.
[Comparison schema](../asl/block/model/dispatch/comparison-schema.asl),
[prepared value dispatch](../asl/block/model/dispatch/tile-execution.asl),
[predicate carrier semantics](../asl/tile/model/execution/predicate-carriers.asl)

`Predicate.word_regs[0..3]`
binds TGPR2T's four absolute GPR selectors in the admitted 3+1 source
stream. [Generation schema](../asl/block/model/dispatch/generation-schema.asl),
[TGPR2T schema](../asl/block/model/dispatch/tgpr2t-schema.asl),
[operand binding](../asl/block/model/dispatch/tile-instruction-operands.asl)

<a id="primitive-tlsu"></a>

### TLSU

`TLSU.ior_present`, `base_reg`, `stride_reg` and `third_reg` bind
B.IOR presence and the corresponding absolute GPR selectors. Weight
mode uses the last two as shape and start words. `local_cube` means
the direction-specific Local CUBE transfer. `target` denotes the
resolved Local or Shared load output, `shared_target_present` selects
the Shared case and `shared_target` obtains its generation target.
`shared_source_present` selects the Shared store case and
`shared_source` binds its admitted parent or per-PE view.
`load_coordinates` iterates admitted `(GM row, GM column, result row,
result column)` in the source-defined first-fault traversal. Local or
singleton Shared coordinates cover the valid rectangle. Cooperative
Shared reads the current PE's source stripe, with explicit writer
placement at commit. `writer_row_start` and `writer_row_count` describe
the Weight Shared writer's range. Selected PEs are ranked by identity.
Split valid rows by quotient and remainder, with one extra row for
each of the first remainder ranks. [Local operands](../asl/block/model/dispatch/tile-instruction-operands.asl),
[Shared TLSU](../asl/tile/model/memory/shared-movement.asl),
[Weight ranges](../asl/block/model/dispatch/weight-to-shared-schema.asl)

<a id="primitive-indexedtlsu"></a>

### IndexedTLSU

`IndexedTLSU.first_mask_present` is the first B.IOR's ExecutionMask
flag. `IndexedTLSU.min_reg` and `IndexedTLSU.max_reg` are its absolute
RegSrc1 and RegSrc2 selectors. Test the selectors for the range presence
rule before reading the selected PE's GPRs. `TLSU.base_reg` still binds
RegSrc0. A present range uses signed XLEN bounds and affects request
conflict analysis. Effective addresses still come from the IndexTile.
[Indexed B.IOR schema](../asl/block/model/dispatch/scalar-schema.asl),
[range presence and bounds](../asl/block/model/dispatch/indexed-tlsu-range-schema.asl),
[range envelope](../asl/arch/memory-model/ordering.asl)

<a id="primitive-peer"></a>

### Peer

`Peer.pe_mask` binds the GMOV destination PE_MASK. `Peer.ior_present`
and `Peer.peer_reg` bind the presence and absolute RegSrc0 of its B.IOR.
`Peer.source_refs[pe, peer]` names the Local generation resolved from
the destination PE's source selector in the chosen peer bank.
`Peer.targets[pe]` gives a prepared matching Local target for each
selected PE. Source generation and value snapshots precede destination
publication. [Peer binding and collective completion](../asl/block/model/dispatch/tlsu-gmov.asl)

<a id="primitive-matrix"></a>

### Matrix

`Matrix.a_shared`, `b_shared`, `a_local_source`, `b_local_source`,
`a_shared_source` and `b_shared_source` expose the primary role
bindings. Shared operands carry original descriptor pitch. `trans_a`
and `trans_b` bind FPATR transpose bits. `primary_target`,
`row_target`, and `group_target` are the resolved D/RowMaxOut/GroupMaxOut
targets. `pre_quant_mode`, `relu_mode`, `row_max_enabled`,
`group_max_enabled`, `max_abs`, `row_max_input_present` and
`group_width` represent decoded FPATR controls. `row_max_input` is the
bound RowMaxIn. `quant_vector_present`, `quant_source`, `quant_scalar`,
`relu_vector_present`, `relu_source`, and `relu_scalar` bind one
vector or scalar parameter per selected role. An omitted multiplier
input follows the admitted FPATR identity path. `bias_source` names the
Local 1×N accumulator-type Bias. `c_source` names the distinct Local
read-only accumulator C. `c_scale_present` and `c_scale_source` bind
the U8 Local row exponent where FPATR CScale is allowed. `a_scale_source`
and `b_scale_source` name the independently present MX scale Tiles, with
each reference's domain selected by the corresponding shared-primary tag.
[Matrix bindings](../asl/block/model/dispatch/cube-tmatmul.asl),
[postprocess roles](../asl/tile/model/execution/postprocess.asl),
[Shared layout](../asl/block/model/dispatch/shared-cube-matrix.asl)

<a id="primitive-generation"></a>

### Generation

`Generation.ior_present` identifies the B.IOR carrying generation inputs.
RowMajor TCI and TTRI can use omission defaults. CUBE TCI requires the
admitted Start and Step2D binding. `Generation.first_reg` and
`Generation.second_reg` are the absolute selectors in source-slot order.
[Generation schema](../asl/block/model/dispatch/generation-schema.asl)

<a id="primitive-move"></a>
<a id="primitive-tilevalue"></a>

### Move and TileValue

`Move.shared_source_present` and `Move.shared_target_present` select
TMOV's resolved Shared role. The corresponding `shared_source` and
`shared_target` bind its source generation/view and destination writer.
`Move.shared_mask` is the four-bit mask on the bound B.IOS, including
PEs other than the current PE.
ND-to-CUBE binds the original parent before applying its explicit offset.
`Move.subview_present` and `Move.subview_cell_offset` expose the admitted
source0 B.SUBVIEW and its per-PE offset in 128-byte units for the
Shared ND-to-Local CUBE conversion. `TileValue.rows` and `cols` are the
physical logical-element counts; `valid_rows` and `valid_cols` are the
valid rectangle. For ordinary Shared extraction, `SharedTile[sn]` carries
the raw elements and per-element definedness of the admitted parent or
projected subview. `TileValue.defined_valid_elements` counts the defined
elements in its valid rectangle, independently of the aggregate
`TileValue.contents_defined` bit. The latter can be assigned on a working
value before publication.
[Shared TLSU](../asl/block/model/dispatch/shared-tlsu.asl),
[Shared view projection](../asl/block/model/operands/shared-generation.asl),
[valid-region definedness](../asl/tile/model/definedness/elements.asl),
[Shared ND conversion](../asl/block/model/dispatch/shared-tmov-nd-to-cube.asl)

<a id="primitive-localtarget"></a>

### LocalTarget

`LocalTarget.rows` and `LocalTarget.cols` expose the prepared destination's
physical logical-element counts. They include the tail used when an indexed
gather or ATOM publishes a fully defined result. The corresponding
`valid_rows` and `valid_cols` describe the requested logical rectangle.
[Prepared target](../asl/tile/model/state/types.asl),
[indexed destination](../asl/block/model/dispatch/tlsu-mgather.asl),
[definedness](../asl/tile/model/memory/gm-atom-red-execution.asl).

<a id="primitive-controlrequest"></a>
<a id="primitive-controlrequestoperand"></a>
<a id="primitive-architecturerequestepoch"></a>
<a id="primitive-datacacheepoch"></a>
<a id="primitive-instructioncacheepoch"></a>
<a id="primitive-bundlecacheepoch"></a>
<a id="primitive-tlbepoch"></a>
<a id="primitive-reservationvalid"></a>
<a id="primitive-lastfencepredecessor"></a>
<a id="primitive-lastfencesuccessor"></a>
<a id="primitive-systemblockterminalpending"></a>
<a id="primitive-workerwaiting"></a>

### Scalar system state

`DataCacheEpoch`, `InstructionCacheEpoch`, `BundleCacheEpoch`, and
`TLBEpoch` are the pinned model's completion counters. The mnemonic
shows which counter changes. `ControlRequest`, `ControlRequestOperand`
(a Word) and `ArchitectureRequestEpoch` record the selected control
handoff and epoch. `ReservationValid` exposes the reservation valid bit.
`LastFencePredecessor` and `LastFenceSuccessor` hold the last four-bit
FENCE.D masks.
`SystemBlockTerminalPending` marks the pending SYS terminal boundary.
`WorkerWaiting` denotes the issuing HSCB worker's retained wait state.
[SYS state effects](../asl/scalar/model/sys/semantics.asl),
[worker wait](../asl/arch/state/hscb-dispatch.asl)

<a id="primitive-recoverycontext"></a>
<a id="primitive-bargword"></a>

### RecoveryContext and BARGWord

`RecoveryContext[ring: 0..15] → TrapSnapshot` snapshots the prior
recovery image. Assignment preserves that image, including the saved
register-bank values used by recovery. The `valid` member identifies
an existing record. ACRE preserves this image on a same-ring fault when
a prior record exists. [ACRE verification](SCALAR_BLOCK_CLOSURE.md#acre-recovery)

`BARGWord[id: bits(12)] → Word` reads the
selected applicable BARG word after its applicability check.
[Trap context and register bank](../asl/arch/state/trap-context.asl),
[BARG words](../asl/block/model/state/barg.asl)

<a id="primitive-barg"></a>
<a id="primitive-matchedform"></a>
<a id="primitive-matchedtransfer"></a>
<a id="primitive-encodedinstruction"></a>
<a id="primitive-nodescriptor"></a>

### Transfer state

`MatchedForm` names the accepted raw encoding form. `MatchedTransfer`
binds the form's fixed transfer classification. `EncodedInstruction`
is the raw carrier. `NoDescriptor` denotes the absence of an installed
operation descriptor on a form such as B.HINT TRACE.
[Block state](../asl/block/model/state/barg.asl),
[predecessor target](../asl/block/model/dispatch/start.asl)

<a id="primitive-frame"></a>
<a id="primitive-copy"></a>
<a id="primitive-lastmemorycommand"></a>

### Frame and Copy

`Frame` is the retained frame attempt. Its `active`, `kind`, `pc`,
`caller_sp`, `start`, `end_reg`, `count`, `size`, `saved`, `stack_adjusted`,
`progress`, and `target` fields follow the entry, exit or return form.
`saved` holds the pre-store GPR snapshot. `progress` counts committed
register beats. `target` holds an admitted return address including on
retry. `Copy` similarly retains `active`, `pc`, `dst`, `src`, `length`,
and `progress` for the forward nonoverlapping MCOPY, with progress in
bytes. `LastMemoryCommand.address` and `.size` record the completed
command range. [Frame template](../asl/block/model/lifecycle/lifetime.asl),
[memory effects](../asl/block/model/commit/effects.asl)

<a id="primitive-hint"></a>
<a id="primitive-queue"></a>

### Hint and Queue

`Hint` holds the `present`, `trace`, `trace_end`, `branch_valid`,
`branch_likely`, `temperature`, `prefetch_size`, `payload`, and `epoch`
state written by the admitted B.HINT form. `Queue[address]` represents
the checked queue at the exact Word address. Queue state includes
`valid`, `corrupt`, `suspended`, `capacity`, `count`, and ordered
`entries` of Word values and release epochs. `capacity` and `count` are
0..1023. [Hint state](../asl/block/model/state/control-state.asl),
[queue state](../asl/arch/programming-model/general-queue-management.asl)

## Editing the registry

Reuse the existing spelling and signature for each operation. For a new primitive, record its inputs, result, state effects, width conventions and owning source path. Keep the stable anchor tied to the canonical name. The instruction's reconciliation records differences between the accepted contract and the executable model.

[Golden samples](GOLDEN_SAMPLES.md) · [Reader delivery](STAGE_4.md)
