<!-- GENERATED FROM: asl/block/model/state/types.asl -->
# Types

**Normative ASL source:** `asl/block/model/state/types.asl`

This page is a generated reference view of the normative ASL unit.

## ASL unit identity {#PTO-BLOCK-MODEL-STATE-TYPES}

## Reader guide

> **Non-normative explanation.** Exact behavior remains owned by the ASL source and generated contract on this page.

<!-- SUPPLEMENTARY-BEGIN -->
<!-- PTO-READER-BLOCK: block-model-state-types-purpose role=purpose-scope -->
## Purpose and scope

This unit declares the enumerations and record types used by all bundle state. It defines no transitions. Reading it tells you what each bundle-state variable can hold.

<!-- PTO-READER-BLOCK: block-model-state-types-concepts role=concepts-state -->
## Concepts and visible state

The main types group as follows.

- Bundle identity: `BundleKind` (Standard, Floating, System, TileElement, TileMemory, TileMatrix, FrameTemplate), `BundleTransfer` (seven transfer rules), and `BundleArgumentRegister`, the `BARG` record.
- Operation: `BundleOperationClass` (Control, TileElement, TileMemory, TileMatrix, FixedPoint) and `BundleOperationDescriptor`.
- Bindings: `BundleScalarBinding`, `BundleTileBinding`, `BundleSharedBinding`, `BundleRangeModifier`, `BundleRangeGroupState`, `BundleSubviewDescriptor`, and `BundleExecutionMaskBinding`.
- Attributes: `BundleControlAttributes`, `BundleDataAttributes`, `BundleHintAttributes`, and `BundleFixedPointAttributes`.
- Generations: `LocalGenerationState`, its writer, parent-descriptor, and consumer-dependency records, and `SharedGenerationState`.
- Templates: `MemoryCopyTemplateState` and `FrameTemplateState`.

Snapshot array types fix the sizes: 3 dimensions, 32 scalar bindings, 16 Tile bindings, 4 Shared bindings, and 64 Local generation records (16 per hand `T`, `U`, `M`, `N`).

<!-- PTO-READER-BLOCK: block-model-state-types-rules role=rules-interactions -->
## Rules and interactions

Many records carry a separate `valid` or `present` flag next to their fields.

Design point: presence is tracked apart from value. The comment on `BundleFixedPointAttributes` states that `valid` keeps omission, duplicate headers, and encoded zero distinct at commit. A field that is all zeros can therefore still mean "explicitly written as zero".

Design point: a `BundleSubviewDescriptor` is kept apart from the parent Tile's descriptor. The comment says the parent stays the live allocation, and the view is a bounded read-only interpretation until the selected operation has passed preflight. A subview therefore never becomes a Tile in its own right before the operation is known to be legal.

Design point: `BundleExecutionMaskBinding` is pending bundle-operand state. The comment says it never survives commit as an implicit current mask, so each operation must bind its own mask.

Design point: `PortableSpeculationIdentity` pairs an instruction instance with an execution-domain token. The comment explains that the token separates distinct dynamic writers that happen to use the same range.

<!-- PTO-READER-BLOCK: block-model-state-types-boundaries role=boundaries -->
## Architectural boundaries

`BARG` has no trap field. `BPC` is not in this record; it lives in program-control state.

The consumer-dependency record describes readiness as a logical required-cell set and a lifecycle state (Waiting, Eligible, Retired, Cancelled). The comment says it exposes no backend queue or physical ready table.

<!-- PTO-READER-BLOCK: block-model-state-types-example role=example-usage -->
## Non-normative reading example

This example illustrates the current ASL owner and does not replace the normative operation.

A `B.IOT` with two source Tiles, a destination on hand `T` with a size code, PE mask `1111`, and `last` set fills one `BundleTileBinding`. `source0_valid` and `source1_valid` are true, `destination_valid` is true, and `destination_allocated_by_bundle` stays false until commit allocates the destination.

<!-- PTO-READER-BLOCK: block-model-state-types-related role=related-owners-navigation -->
## Related owners

- [Control state](control-state.md) declares the variables of these types.
- [Bundle encoding](../schema/bundle-encoding.md) maps kinds and transfers to their codes.
- [Local generation](../operands/local-generation.md) and [Shared generation](../operands/shared-generation.md) use the generation records.
- [Subview descriptor](../operands/subview-descriptor.md) builds `BundleSubviewDescriptor`.
<!-- SUPPLEMENTARY-END -->

## Normative ASL

<!-- GENERATED-ASL-BEGIN: unit source=asl/block/model/state/types.asl -->
```asl
// PTO-UNIT: {"id":"PTO-BLOCK-MODEL-STATE-TYPES","surface":"block","classification":["model","state","types"],"depends_on":["PTO-ARCH-DATA-TYPES-FAULT"]}
type BundleKind of enumeration {
    BundleKind_Standard,
    BundleKind_Floating,
    BundleKind_System,
    BundleKind_TileElement,
    BundleKind_TileMemory,
    BundleKind_TileMatrix,
    BundleKind_FrameTemplate
};

type BundleTransfer of enumeration {
    BundleTransfer_Fallthrough,
    BundleTransfer_Direct,
    BundleTransfer_Conditional,
    BundleTransfer_Call,
    BundleTransfer_Return,
    BundleTransfer_Indirect,
    BundleTransfer_IndirectCall
};

// BARG is the single architectural continuation record installed by BSTART.
// BPC is stored by the architectural program-control state; the remaining
// fields are stored here and are consumed only at the block commit boundary.
type BundleArgumentRegister of record {
    block_type: BundleKind,
    transfer_type: BundleTransfer,
    taken: boolean,
    bpcn: Word
};

// A bundle start always installs one descriptor. Control-only starts retain
// their exact form and modifiers, while operation-bearing starts additionally
// carry the selector consumed when the bundle is committed.
// PTO-REQ-BUNDLE-OPERATION-001: exact start fields survive decode and commit.
type BundleOperationClass of enumeration {
    BundleOperation_Control,
    BundleOperation_TileElement,
    BundleOperation_TileMemory,
    BundleOperation_TileMatrix,
    BundleOperation_FixedPoint
};

type BundleOperationDescriptor of record {
    valid: boolean,
    form_identity: bits(7),
    operation_class: BundleOperationClass,
    selector_valid: boolean,
    selector: bits(10),
    data_type_valid: boolean,
    data_type: bits(5),
    mode_valid: boolean,
    mode: bits(2),
    branch_type_valid: boolean,
    branch_type: bits(3)
};

type BundleScalarBinding of record {
    valid: boolean,
    destination: Reg5Selector,
    source0: Reg5Selector,
    source1: Reg5Selector,
    source2: Reg5Selector,
    source_count: integer {0..3},
    execution_mask_present: boolean,
    command_pc: Word,
    indexed_tlsu_mask_second_contiguous: boolean
};

type BundleExecutionMaskCarrier of enumeration {
    BundleExecutionMask_None,
    BundleExecutionMask_GPR,
    BundleExecutionMask_PredicateTile
};

// This is the explicit carrier bound by one selected TileOp. It is pending
// bundle-operand state and never survives commit as an implicit current mask.
type BundleExecutionMaskBinding of record {
    valid: boolean,
    carrier: BundleExecutionMaskCarrier,
    predicate_tile: TileIndex,
    predicate_source_ordinal: integer {0..31},
    low_word: Word,
    high_word: Word,
    word_count: integer {0..2},
    layout: TileLayout,
    valid_rows: integer {0..65535},
    valid_columns: integer {0..65535},
    invert: boolean,
    zero_inactive: boolean,
    merge_base_valid: boolean,
    merge_base: TileIndex,
    merge_base_waiting: boolean,
    merge_base_generation_valid: boolean,
    merge_base_generation_slot: integer {0..64},
    merge_base_generation_instance: Word,
    merge_base_writer_instruction_instance: Word,
    merge_base_writer_execution_domain_token: integer,
    predicate_tile_snapshot: bits(524288)
};

// A B.SUBVIEW carrier retains the pure descriptor derived from its parent.
// The descriptor is intentionally separate from TileInfo: the parent remains
// the live architectural allocation and the view is a bounded read-only
// interpretation until the selected operation has passed preflight.
type BundleSubviewDescriptor of record {
    valid: boolean,
    parent: TileIndex,
    offset_cells: integer {0..65535},
    origin_row: integer {0..65535},
    origin_column: integer {0..65535},
    rows: integer {0..65535},
    columns: integer {0..65535},
    valid_rows: integer {0..65535},
    valid_columns: integer {0..65535},
    cell_count: integer {0..16384},
    capacity_bytes: integer {0..262144}
};

// A portable speculation identity is deliberately opaque.  The instruction
// instance provides replay identity and the execution-domain token separates
// distinct dynamic writers that happen to use the same range.
type PortableSpeculationIdentity of record {
    instruction_instance: Word,
    execution_domain_token: integer
};

type LocalGenerationWriter of record {
    valid: boolean,
    offset_cells: integer {0..2047},
    cell_count: integer {0..2048},
    destination: TileIndex,
    pe_mask: bits(4),
    ready: boolean,
    physical_rows: integer {0..65535},
    physical_columns: integer {0..65535},
    valid_rows: integer {0..65535},
    valid_columns: integer {0..65535},
    data_type: TileDataType,
    predicate_basis_type: TileDataType,
    layout: TileLayout,
    identity: PortableSpeculationIdentity
};

type LocalGenerationWriterSnapshot of array [[16]] of LocalGenerationWriter;

type LocalGenerationPECoverageSnapshot of array [[4]] of bits(2048);
type LocalGenerationPEBooleanSnapshot of array [[4]] of boolean;
type LocalGenerationPEDestinationSnapshot of array [[4]] of TileIndex;

type BundleConsumerDependencyMode of enumeration {
    BundleConsumerDependency_Range,
    BundleConsumerDependency_WholeParent
};

type BundleConsumerDependencyState of enumeration {
    BundleConsumerDependency_Waiting,
    BundleConsumerDependency_Eligible,
    BundleConsumerDependency_Retired,
    BundleConsumerDependency_Cancelled
};

// A consumer dependency is a portable readiness carrier.  It records the
// logical required CELL set and lifecycle without exposing a backend queue or
// physical ready table.
type BundleConsumerDependency of record {
    valid: boolean,
    source: TileIndex,
    participant_mask: bits(4),
    generation_instance: Word,
    execution_domain_token: integer,
    mode: BundleConsumerDependencyMode,
    required_cells: bits(2048),
    required_cell_count: integer {0..2048},
    after_last: boolean,
    state: BundleConsumerDependencyState,
    consumer_instruction_instance: Word
};

type BundleConsumerDependencySnapshot of array [[16]] of BundleConsumerDependency;

type BundleProducerEffectClass of enumeration {
    BundleProducerEffect_RollbackSafe,
    BundleProducerEffect_AtomicAuxiliary,
    BundleProducerEffect_NonRollbackAuxiliary
};

// The descriptor captured by INIT is the normalized architectural object
// identity.  It is compared on every later writer before the operation body;
// a matching range alone is not sufficient to rebind an open generation.
type LocalGenerationParentDescriptor of record {
    valid: boolean,
    object_name: TileIndex,
    object_kind: TileStorageKind,
    participant_mask: bits(4),
    capacity_bytes: integer {0..262144},
    rows: integer {0..65535},
    columns: integer {0..65535},
    valid_rows: integer {0..65535},
    valid_columns: integer {0..65535},
    data_type: TileDataType,
    predicate_basis_type: TileDataType,
    layout: TileLayout,
    cube_k_repeat: integer {0..65535},
    cube_n_repeat: integer {0..8192},
    cube_cell_count: integer {0..16384},
    cube_storage_bytes: integer {0..262144}
};

type LocalGenerationState of record {
    open: boolean,
    closed: boolean,
    published: boolean,
    generation_identity_valid: boolean,
    descriptor_finalized: boolean,
    destination_hand: integer {0..3},
    participant_mask: bits(4),
    generation_instance: Word,
    init_tpc: Word,
    init_tpc_valid: boolean,
    parent_size_code: integer {0..12},
    parent_cell_count: integer {0..2048},
    parent_descriptor: LocalGenerationParentDescriptor,
    covered_cells: bits(2048),
    ready_cells: bits(2048),
    writer_count: integer {0..16},
    writers: LocalGenerationWriterSnapshot,
    last_seen: boolean,
    consumers: BundleConsumerDependencySnapshot,
    consumer_count: integer {0..16},
    working_destination: TileIndex,
    published_destination: TileIndex,
    committed_destination: TileIndex,
    committed_valid: boolean,
    per_pe_covered_cells: LocalGenerationPECoverageSnapshot,
    per_pe_ready_cells: LocalGenerationPECoverageSnapshot,
    per_pe_closed: LocalGenerationPEBooleanSnapshot,
    per_pe_published: LocalGenerationPEBooleanSnapshot,
    per_pe_working_destination: LocalGenerationPEDestinationSnapshot
};

// The 64 records are the four ordinary relative-generation queues (T/U/M/N),
// sixteen positions per hand.  A record is keyed by its allocated destination
// and carries the independent participating-PE state for one logical parent.
type LocalGenerationSnapshot of array [[64]] of LocalGenerationState;

type SharedGenerationState of record {
    open: boolean,
    closed: boolean,
    published: boolean,
    shared_tile_id: SharedTileID,
    participant_mask: bits(4),
    core_identity: PTOModelCoreIdentity,
    invocation_identity: integer,
    origin: MemoryEventOrigin,
    source_acr: AccessControlRing,
    producer_site: Word,
    start_instruction: bits(64),
    operation_form: bits(7),
    operation_selector: bits(10),
    operation_ordinal: integer,
    next_operation_ordinal: integer,
    actual_pe_owned: boolean,
    parent_size_code: integer {0..12},
    parent_cell_count: integer {0..8192},
    covered_cells: bits(8192),
    ready_cells: bits(8192),
    arrived_participants: bits(4),
    released_participants: bits(4),
    arrival_request_tokens: array [[PTO_MODEL_MEMORY_AGENTS]] of integer,
    arrival_program_orders: array [[PTO_MODEL_MEMORY_AGENTS]] of integer,
    specialized_inputs_valid: boolean,
    specialized_input0: Word,
    specialized_input1: Word,
    specialized_input2: Word,
    specialized_input3: Word,
    specialized_metadata: Word,
    last_seen: boolean,
    working_valid: boolean,
    working_tile: TileInfo,
    working_initialized_mask: bits(4)
};

type SharedGenerationSnapshot of array [[PTO_SHARED_TILE_COUNT]]
    of SharedGenerationState;

// Range modifiers are retained as decoded carriers until the enclosing
// B.IOT/B.IOS syntax group is closed.  `offset` is the XLEN-wrapped result of
// GPR[reg_src] + zero-extended uimm11; the carrier is deliberately inert until
// the later bundle schema consumes it.
type BundleRangeModifier of record {
    valid: boolean,
    reg_src: Reg5Selector,
    uimm11: bits(11),
    size_code: integer {0..15},
    offset: Word,
    init: boolean,
    last: boolean,
    shared_request_identity_valid: boolean,
    shared_request_waiting: boolean,
    shared_request_squashed: boolean,
    shared_request_execution_domain: integer,
    shared_request_operation_ordinal: integer,
    derived: BundleSubviewDescriptor,
    materialized: boolean,
    materialized_index: TileIndex
};

type BundleRangeGroupKind of enumeration {
    BundleRangeGroup_None,
    BundleRangeGroup_Local,
    BundleRangeGroup_Shared
};

// This is syntactic header state only.  It records the immediately preceding
// binder and modifier roles; destination allocation and operation binding stay
// deferred to bundle closure.
type BundleRangeGroupState of record {
    open: boolean,
    zero_mode: boolean,
    kind: BundleRangeGroupKind,
    tile_binding: integer {0..15},
    shared_binding: integer {0..3},
    source0_allowed: boolean,
    source1_allowed: boolean,
    destination_allowed: boolean,
    source0_seen: boolean,
    source1_seen: boolean,
    destination_seen: boolean
};

type BundleTileBinding of record {
    valid: boolean,
    destination_valid: boolean,
    destination: TileIndex,
    destination_hand: bits(2),
    destination_allocated_by_bundle: boolean,
    destination_reused_by_generation: boolean,
    destination_size: integer {0..15},
    pe_mask: bits(4),
    source0_valid: boolean,
    source1_valid: boolean,
    source0_reuse: boolean,
    source1_reuse: boolean,
    source0_lifetime_captured: boolean,
    source0_lifetime_ordinal: integer,
    gmov_selection_captured: boolean,
    gmov_selection_ordinal: integer,
    source0_relative: boolean,
    source1_relative: boolean,
    source0_selector: TileIndex,
    source0_selector_relative: boolean,
    source0: TileIndex,
    source1: TileIndex,
    parent_ref_valid: boolean,
    parent_ref_relative: boolean,
    parent_ref: TileIndex,
    last: boolean,
    source0_subview: BundleRangeModifier,
    source1_subview: BundleRangeModifier,
    destination_assemble: BundleRangeModifier
};

type BundleSharedBinding of record {
    valid: boolean,
    shared_tile_id: SharedTileID,
    size_code: integer {0..12},
    pe_mask: bits(4),
    source_reuse: boolean,
    source_lifetime_captured: boolean,
    source_lifetime_ordinal: integer,
    consumed: boolean,
    source0_subview: BundleRangeModifier,
    destination_assemble: BundleRangeModifier
};

type BundleControlAttributes of record {
    present: boolean,
    trap_enabled: boolean,
    atomic: boolean,
    acquire: boolean,
    release: boolean,
    far: boolean,
    dimension_reduction: boolean
};

type BundleDataAttributes of record {
    data_type_present: boolean,
    data_type: bits(5),
    data_layout: bits(5),
    pad_value: bits(2),
    comparison_mode: bits(3),
    rounding_mode: bits(3),
    saturating: boolean,
    canonicalize: boolean,
    execution_mask_invert: boolean,
    execution_mask_zero: boolean
};

type BundleHintAttributes of record {
    present: boolean,
    trace: boolean,
    trace_end: boolean,
    branch_valid: boolean,
    branch_likely: boolean,
    temperature: bits(2),
    prefetch_size: bits(12),
    target_valid: boolean,
    target_offset: bits(16)
};

// B.FPATR is a complete-bundle post-processing descriptor.  `valid` tracks
// encoded presence separately from the field values so omission, duplicate
// headers, and encoded zero remain distinct at bundle commit.
type BundleFixedPointAttributes of record {
    valid: boolean,
    pre_quant_mode: bits(6),
    relu_mode: bits(3),
    group_n_code: bits(4),
    row_max_en: boolean,
    group_max_en: boolean,
    row_max_init: boolean,
    max_abs_en: boolean,
    trans_a: boolean,
    trans_b: boolean,
    c_scale_en: boolean
};

// MCOPY retains the complete operand snapshot and the next byte offset across
// a recoverable memory fault.  Progress names the first byte not yet committed.
type MemoryCopyTemplateState of record {
    active: boolean,
    instruction_pc: Word,
    destination: Word,
    source: Word,
    length: Word,
    progress: Word
};

type FrameTemplateKind of enumeration {
    FrameTemplate_Entry,
    FrameTemplate_Exit,
    FrameTemplate_ReturnAddress,
    FrameTemplate_ReturnStack
};

type FrameRegisterCount of integer {0..22};
type FrameRegisterOrdinal of integer {0..21};
type FrameRegisterSnapshot of array [[22]] of Word;

// Frame-template progress names the next register memory event that has not
// committed.  Source values are retained before FENTRY changes sp, and the
// whole record survives a recoverable memory fault.
type FrameTemplateState of record {
    active: boolean,
    kind: FrameTemplateKind,
    instruction_pc: Word,
    begin_reg: Reg5Selector,
    end_reg: Reg5Selector,
    register_count: FrameRegisterCount,
    frame_size: Word,
    caller_sp: Word,
    stack_adjusted: boolean,
    progress: FrameRegisterCount,
    return_target: Word,
    return_target_valid: boolean,
    source_values: FrameRegisterSnapshot
};

// ACR0 is the root ring. The active profile defines permissions and the
// implemented Access Control Ring subtree.
type AccessControlRing of integer {0..15};
type TemporaryQueueSnapshot of array [[PTO_TEMPORARY_QUEUE_DEPTH]] of Word;
type TemporaryQueueValiditySnapshot of array
    [[PTO_TEMPORARY_QUEUE_DEPTH]] of boolean;
type PredicateSnapshot of array [[PTO_PREDICATE_REGISTER_COUNT]]
    of PredicateWord;
type BundleDimensionSnapshot of array [[PTO_BUNDLE_DIMENSION_COUNT]] of Word;
type BundleDimensionPresenceSnapshot of array [[PTO_BUNDLE_DIMENSION_COUNT]]
    of boolean;
type BundleScalarBindingSnapshot of array [[PTO_BUNDLE_SCALAR_BINDING_COUNT]]
    of BundleScalarBinding;
type BundleTileBindingSnapshot of array [[PTO_BUNDLE_TILE_BINDING_COUNT]]
    of BundleTileBinding;
type BundleSharedBindingSnapshot of array [[4]] of BundleSharedBinding;
```
<!-- GENERATED-ASL-END: unit -->
