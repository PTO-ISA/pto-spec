---
id: PTO-SCALAR-DMA
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
---

## Decode

```asl
let n = UInt(SrcL);
let m = UInt(SrcR);
let size = 64;
let request = MemRequest(Relaxed, Private, LegacyExcludedRequest);
```

## Operation

```asl
let source = Reg5[n];
let destination = Reg5[m];

let (source_ok, source_access) = ProbeMem(source, size, 1, FALSE, request);
if !source_ok then return; end;
let (destination_ok, destination_access) = ProbeMem(destination, size, 1, TRUE, request);
if !destination_ok then return; end;

let snapshot = MemSnapshot64(source_access);
for chunk = 0 to 7 do
    RecordMemChunk(source_access, chunk, snapshot[(64 * chunk) +: 64]);
end;

MemWriteSnapshot64(destination_access, snapshot);
for chunk = 0 to 7 do
    RecordMemChunk(destination_access, chunk, snapshot[(64 * chunk) +: 64]);
end;
```

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner](../../../asl/scalar/amo/DMA.asl) — 32-bit encoding, address-only Reg5 operands, fixed 64-byte copy and precise restart.
- [Scalar catalog](../../../spec/catalog/scalar-forms.json) and [decoder generator](../../../scripts/generate-asl-decoders) — source fields and exclusion from the scoped carrier.
- [Architecture dispatch](../../../asl/arch/dispatch/top-level.asl), [Scalar entry](../../../asl/scalar/model/dispatch/top-level.asl) and [AMO dispatch](../../../asl/scalar/model/dispatch/amo.asl) — `ExecutePTOInstruction` through `ExecuteDecodedAMOForm`.
- [AMO semantics](../../../asl/scalar/model/amo/semantics.asl) — `ExecuteScalarDMACopy64` sets the temporary Private, LegacyExcluded request context and `ExecuteScalarDMACopy64Core` performs the copy.
- [Memory model](../../../asl/scalar/model/agu/memory.asl) — `ProbeDataAccess`, `LoadTranslatedBytes64`, `Bytes64ChunkValue`, `StoreTranslatedBytes64` and legacy reservation invalidation.
- [Atomicity](../../../asl/arch/memory-model/atomicity.asl) and [ordering](../../../asl/arch/memory-model/ordering.asl) — captured load/store events and LegacyExcluded provenance.
- [Overlap AVS](../../../tests/asl/scalar/amo/DMA/scalar-bound-dma-overlap-001.asl) and [precise fault AVS](../../../tests/asl/scalar/amo/DMA/scalar-fault-dma-precise-001.asl) — existing source evidence for overlapping copies and full reissue.

Both complete byte-aligned ranges must pass preflight, source first. All 64 source bytes are sampled before the first event or write, so overlapping copies use the original source values. Captured load events precede the destination commit, then eight store events report the same little-endian chunks in address order. The commit invalidates reservations whose 64-byte granules overlap the destination range under the legacy rule. Either probe fault preserves memory, reservations and the event log. Successful common retirement advances TPC by four bytes. The source reads preserve queue entries. DMA has no scalar destination.
