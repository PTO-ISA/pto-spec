---
id: PTO-TILE-GMOV
baseline_commit: da417d26816aaeaf859e68fa0df68ef1a43fefcb
status: RECONCILED
reconciliation_commit: 6f368b69b975210b11240e5cf64e4129509ffae1
---

## Decode

BSTART.GMOV selects TLSU Function 13. The terminating B.IOT supplies one
Local source selector, one Local destination allocation, TSize, PE_MASK,
and source reuse. The high mask bit selects PE0. A zero mask completes
without source access, allocation or a fault. With a nonzero mask, all
four PEs rendezvous before any destination is allocated.

B.IOR binds the peer selector in each PE's private GPR file. Omission
selects PE0 independently for all four PEs. An explicit zero register
selects the same PE. Repeated peer IDs are legal. Resolve the B.IOT source
against the chosen peer's Local bank and capture its physical generation
before any selected destination allocation changes relative bindings.

B.DATR Layout selects NORM (RowMajor), CUBE_M16, or CUBE_M32. CUBE_N8
and B.IOS fault. The explicit DataType must be an admitted raw carrier
or packed baseline type and match the source. For B64 in CUBE_M32,
FP64, S64 and U64 use the same double-CELL column representation at
source and destination. Every effective LB value is one.

```asl
let t = DecodeTileType(Bundle.data_type);
let layout = Bundle.layout;
let pe_mask = Peer.pe_mask;
let have_ior = Peer.ior_present;
let peer_reg = Peer.peer_reg;
let source_refs = Peer.source_refs;
let targets = Peer.targets;
```

The source binding resolves the selected peer’s Local generation.
Each selected target has the captured source’s physical and valid
shape, storage format and layout, and the requested per-PE capacity.

## Operation

```asl
if pe_mask == Zeros{4} then return; end;

var sources = [];
for pe = 0 to 3 do
    let peer = if have_ior then UInt(PEGPR[pe, peer_reg]) else 0;
    if peer > 3 then
        // TileLegality.
        return;
    end;
    Append(sources, Tile[source_refs[pe, peer]]);
end;

// Check collective readiness, generation identity, descriptor agreement,
// capacity, backing type t and layout before the first destination effect.
for pe = 0 to 3 do
    if pe_mask[3 - pe] == '1' then
        let source = sources[pe];
        let target = targets[pe];
        let result = CopyTilePayload(NewLocalTile(target), source);
        PublishTile(target, result);
    end;
end;
```

A failed collective check terminates before destination effects.
The complete snapshot preserves read-old semantics when relative
allocation changes a source hand, including payload and definedness
outside the valid region. Source last-use follows successful completion
by the required consumers of that captured source generation and honors
reuse. Only the selected PE publishes to its own Local bank. GMOV has
no GM, memory event or Shared Tile effect.

## Internal reconciliation

<!-- NOT FOR MANUAL -->
- [Mnemonic owner, PTO-GMOV-CORE4-PEER-001](../../../../asl/tile/memory-and-data-movement/pe-movement/GMOV.asl), [command owner, PTO-BSTART-GMOV-COLLECTIVE-001](../../../../asl/block/execution/BSTART.GMOV.asl).
- [Collective dispatch](../../../../asl/block/model/dispatch/tlsu-gmov.asl) — `CaptureBundleGMOVSourceSelection`, `BundleGMOVCore4SourceReady`, `BundleGMOVSourceParticipantMask` and `ExecuteBundleGMOVOperation`. [Descriptor matching](../../../../asl/block/model/dispatch/tlsu-gmov-helpers.asl), [raw copy and definedness](../../../../asl/tile/model/memory/shared-movement-values.asl#L79), [architectural PE bit order](../../../../asl/arch/programming-model/core-pe-topology.asl#L24).
- [Collective AVS](../../../../tests/asl/block/execution/BSTART.GMOV/block-exec-bstart-gmov-collective-001.asl), [zero-mask AVS](../../../../tests/asl/block/execution/BSTART.GMOV/block-bound-bstart-gmov-zero-001.asl), [actual private streams AVS](../../../../tests/asl/block/model/dispatch/tlsu-gmov/block-exec-gmov-private-fourstream-010.asl), [peer last-use AVS](../../../../tests/asl/block/model/dispatch/tlsu-gmov/block-state-gmov-peer-last-use-011.asl).
- **GMOV-PEER-OMISSION.** The private PE context resolves omitted B.IOR
  to peer zero at selection and readiness. It applies the same collective
  checks to explicit and defaulted peers.
  [Peer selection](../../../../asl/block/model/dispatch/tlsu-gmov.asl),
  [decoded omission AVS](../../../../tests/asl/block/execution/BSTART.GMOV/block-exec-bstart-gmov-default-peer-001.asl).
- **GMOV-DIM-PRESENCE.** Every effective dimension must be one.
  [Command owner](../../../../asl/block/execution/BSTART.GMOV.asl).
