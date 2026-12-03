// PTO-UNIT: {"id":"PTO-SCALAR-MODEL-AGU-MEMORY","surface":"scalar","classification":["model","agu","memory"],"depends_on":["PTO-SCALAR-MODEL-BRU-SEMANTICS","PTO-ARCH-MEMORY-MODEL-ORDERING"]}
// PTO-REQ-MEMORY-001, PTO-REQ-MEMORY-COMPLETION-001,
// PTO-REQ-MEMORY-RC-001: profile-backed, little-endian memory with precise
// instruction-wide completion and PTO-RC event extraction.

pure func RangesOverlap(left_address: Word, left_size: integer,
                        right_address: Word, right_size: integer) => boolean
begin
    let left_start = UInt(left_address);
    let right_start = UInt(right_address);
    return left_start < right_start + right_size &&
           right_start < left_start + left_size;
end;

pure func ReservationGranuleAddressFor(address: Word) => Word
begin
    return address - NaturalToWord(
        (UInt(address) MOD PTO_RESERVATION_GRANULE_BYTES) as
            integer {0..262144});
end;

pure func ReservationDomainsMatch(
    write_scope: MemoryShareability, write_core: PTOModelCoreIdentity,
    write_pe: MemoryAgentId, reservation_scope: MemoryShareability,
    reservation_core: PTOModelCoreIdentity,
    reservation_pe: MemoryAgentId) => boolean
begin
    if write_scope != reservation_scope then return FALSE; end;
    case write_scope of
        when MemoryShareability_Private =>
            return write_core == reservation_core && write_pe == reservation_pe;
        when MemoryShareability_IntraCore =>
            return write_core == reservation_core;
        when MemoryShareability_InterCore => return TRUE;
    end;
end;

func InvalidateReservationsForGMWrite(address: Word,
                                     size_bytes: integer {0..262144})
begin
    if size_bytes == 0 then return; end;
    let legacy_write =
        _CurrentMemoryRequestClass == MemoryRequestClass_LegacyExcluded;
    if _ReservationValid &&
       (legacy_write || ReservationDomainsMatch(
           _CurrentMemoryShareability, _CurrentModelCore, _CurrentMemoryAgent,
           _ReservationShareability, _CurrentModelCore, _CurrentMemoryAgent)) &&
       RangesOverlap(address, size_bytes,
           ReservationGranuleAddressFor(_ReservationAddress),
           PTO_RESERVATION_GRANULE_BYTES) then
        _ReservationValid = FALSE;
    end;
    for core = 0 to PTO_MODEL_CORE_INSTANCES - 1 do
        for pe = 0 to PTO_MODEL_MEMORY_AGENTS - 1 do
            let saved = _PEExecutionContexts[[core]][[pe]];
            if saved.reservation_valid &&
               (legacy_write || ReservationDomainsMatch(
                   _CurrentMemoryShareability, _CurrentModelCore,
                   _CurrentMemoryAgent, saved.reservation_shareability,
                   core as PTOModelCoreIdentity, pe as MemoryAgentId)) &&
               RangesOverlap(address, size_bytes,
                   ReservationGranuleAddressFor(saved.reservation_address),
                   PTO_RESERVATION_GRANULE_BYTES) then
                _PEExecutionContexts[[core]][[pe]].reservation_valid = FALSE;
            end;
        end;
    end;
    let default_context = _DefaultPEExecutionContext;
    if default_context.reservation_valid &&
       (legacy_write || ReservationDomainsMatch(
           _CurrentMemoryShareability, _CurrentModelCore, _CurrentMemoryAgent,
           default_context.reservation_shareability, 0, 0)) &&
       RangesOverlap(address, size_bytes,
           ReservationGranuleAddressFor(default_context.reservation_address),
           PTO_RESERVATION_GRANULE_BYTES) then
        _DefaultPEExecutionContext.reservation_valid = FALSE;
    end;
end;

readonly func ReservationGranuleAddress() => Word
begin
    return _ReservationAddress - NaturalToWord(
        (UInt(_ReservationAddress) MOD PTO_RESERVATION_GRANULE_BYTES) as
            integer {0..262144});
end;

readonly func TranslateDataAddress(address: Word,
                                                  size_bytes: integer {1..262144},
                                                  write: boolean) => Word
begin
    return address;
end;

readonly func DataAccessPermitted(address: Word,
                                                 size_bytes: integer {1..262144},
                                                 write: boolean) => boolean
begin
    let end_address = UInt(address) + size_bytes;
    if end_address > PTO_MODEL_MEMORY_BYTES then
        return FALSE;
    end;
    // PTO v0 assigns ACR0 and ACR1 full bounded-memory access. ACR2 through
    // ACR15 use the bounded 3072-byte application region.
    if CurrentACR() >= 2 then return end_address <= 3072;
    else return TRUE;
    end;
end;

func ProbeDataAccess(address: Word,
                     size_bytes: integer {1..262144},
                     alignment_bytes: integer {1,2,4,8},
                     write: boolean) => DataAccessProbe
begin
    if UInt(address) MOD alignment_bytes != 0 then
        return DataAccessProbe {
            fault = Fault_DataAlignment,
            translated_address = address
        };
    end;
    let translated_address = TranslateDataAddress(address, size_bytes, write);
    // The active profile owns the physical address-space limit.  The
    // reference profile still applies PTO_MODEL_MEMORY_BYTES in its
    // DataAccessPermitted implementation, while a hosted profile may
    // authorize addresses outside the reference array.
    if !DataAccessPermitted(translated_address, size_bytes, write) then
        return DataAccessProbe {
            fault = Fault_DataPage,
            translated_address = translated_address
        };
    end;
    return DataAccessProbe {
        fault = Fault_None,
        translated_address = translated_address
    };
end;

func RaiseDataAccessFault(probe: DataAccessProbe, address: Word) => boolean
begin
    if probe.fault == Fault_None then return FALSE; end;
    SetFault(probe.fault, address);
    return TRUE;
end;

readonly func LoadTranslatedUnsigned(translated_address: Word,
                                     size_bytes: integer {1,2,4,8}) => Word
begin
    var result: Word = Zeros{PTO_XLEN};
    for byte_index = 0 to size_bytes - 1 do
        let byte_address = translated_address +
            NaturalToWord(byte_index as integer {0..262144});
        result[(byte_index * 8) +: 8] = ReadMemoryByte(byte_address);
    end;
    return result;
end;

readonly func LoadTranslatedBytes64(translated_address: Word) => array [[64]] of Byte
begin
    var result: array [[64]] of Byte;
    for byte_index = 0 to 63 do
        let byte_address = translated_address +
            NaturalToWord(byte_index as integer {0..262144});
        result[[byte_index]] = ReadMemoryByte(byte_address);
    end;
    return result;
end;

pure func Bytes64ChunkValue(value: array [[64]] of Byte,
                            chunk: integer {0..7}) => Word
begin
    var result: Word = Zeros{PTO_XLEN};
    for byte_index = 0 to 7 do
        let snapshot_index = (chunk * 8 + byte_index) as integer {0..63};
        result[(byte_index * 8) +: 8] = value[[snapshot_index]];
    end;
    return result;
end;

readonly func LoadTranslatedBytesBounded(translated_address: Word,
                                         byte_count: integer {0..63})
                                         => array [[64]] of Byte
begin
    var result: array [[64]] of Byte;
    for byte_index = 0 to 63 do
        if byte_index < byte_count then
            let byte_address = translated_address +
                NaturalToWord(byte_index as integer {0..262144});
            result[[byte_index]] = ReadMemoryByte(byte_address);
        else
            result[[byte_index]] = Zeros{8};
        end;
    end;
    return result;
end;

pure func NormalizeLoadedValue(value: Word,
                               size_bytes: integer {1,2,4,8},
                               signed_load: boolean) => Word
begin
    if !signed_load then return value; end;
    case size_bytes of
        when 1 => return SignExtend{PTO_XLEN}(value[7:0]);
        when 2 => return SignExtend{PTO_XLEN}(value[15:0]);
        when 4 => return SignExtend{PTO_XLEN}(value[31:0]);
        when 8 => return value;
    end;
end;

pure func NormalizeMemoryAccessValue(value: Word,
                                     size_bytes: integer {1,2,4,8}) => Word
begin
    case size_bytes of
        when 1 => return ZeroExtend{PTO_XLEN}(value[7:0]);
        when 2 => return ZeroExtend{PTO_XLEN}(value[15:0]);
        when 4 => return ZeroExtend{PTO_XLEN}(value[31:0]);
        when 8 => return value;
    end;
end;

func StoreTranslatedBytes64(original_address: Word, translated_address: Word,
                            value: array [[64]] of Byte)
begin
    for byte_index = 0 to 63 do
        let byte_address = translated_address +
            NaturalToWord(byte_index as integer {0..262144});
        WriteMemoryByte(byte_address, value[[byte_index]]);
    end;
    InvalidateReservationsForGMWrite(original_address, 64);
end;

func StoreTranslatedBytesBounded(original_address: Word,
                                 translated_address: Word,
                                 byte_count: integer {0..63},
                                 value: array [[64]] of Byte)
begin
    for byte_index = 0 to 63 do
        if byte_index < byte_count then
            let byte_address = translated_address +
                NaturalToWord(byte_index as integer {0..262144});
            WriteMemoryByte(byte_address, value[[byte_index]]);
        end;
    end;
    InvalidateReservationsForGMWrite(original_address, byte_count);
end;

func StoreTranslatedFillModelBounded(
    original_address: Word,
    translated_address: Word,
    byte_count: integer {1..262144},
    value: Byte)
begin
    for byte_index = 0 to byte_count - 1
        looplimit 262144 do
        let byte_address = translated_address +
            NaturalToWord(byte_index as integer {0..262144});
        WriteMemoryByte(byte_address, value);
    end;
    InvalidateReservationsForGMWrite(original_address, byte_count);
end;

func StoreTranslatedFillModelBoundedForMemoryRequest(
    original_address: Word,
    translated_address: Word,
    byte_count: integer {1..262144},
    value: Byte,
    shareability: MemoryShareability,
    request_class: MemoryRequestClass)
begin
    let old_scope = _CurrentMemoryShareability;
    let old_class = _CurrentMemoryRequestClass;
    _CurrentMemoryShareability = shareability;
    _CurrentMemoryRequestClass = request_class;
    StoreTranslatedFillModelBounded(original_address, translated_address,
        byte_count, value);
    _CurrentMemoryShareability = old_scope;
    _CurrentMemoryRequestClass = old_class;
end;

func StoreTranslated(original_address: Word, translated_address: Word,
                     size_bytes: integer {1,2,4,8}, value: Word)
begin
    for byte_index = 0 to size_bytes - 1 do
        let byte_address = translated_address +
            NaturalToWord(byte_index as integer {0..262144});
        WriteMemoryByte(byte_address, value[(byte_index * 8) +: 8]);
    end;
    InvalidateReservationsForGMWrite(original_address, size_bytes);
end;

func StoreTranslatedForMemoryRequest(
    original_address: Word, translated_address: Word,
    size_bytes: integer {1,2,4,8}, value: Word,
    shareability: MemoryShareability, request_class: MemoryRequestClass)
begin
    let old_scope = _CurrentMemoryShareability;
    let old_class = _CurrentMemoryRequestClass;
    _CurrentMemoryShareability = shareability;
    _CurrentMemoryRequestClass = request_class;
    StoreTranslated(original_address, translated_address, size_bytes, value);
    _CurrentMemoryShareability = old_scope;
    _CurrentMemoryRequestClass = old_class;
end;

func LoadWithOrder(address: Word, size_bytes: integer {1,2,4,8},
                   order: MemoryOrder) => Word
begin
    let probe = ProbeDataAccess(address, size_bytes, size_bytes, FALSE);
    if RaiseDataAccessFault(probe, address) then return Zeros{PTO_XLEN}; end;
    let value = LoadTranslatedUnsigned(probe.translated_address, size_bytes);
    RecordLoadEvent(probe.translated_address, size_bytes, value, order);
    return value;
end;

func LoadUnsigned(address: Word, size_bytes: integer {1,2,4,8}) => Word
begin
    return LoadWithOrder(address, size_bytes, MemoryOrder_Relaxed);
end;

func LoadSigned(address: Word, size_bytes: integer {1,2,4,8}) => Word
begin
    let value = LoadUnsigned(address, size_bytes);
    return NormalizeLoadedValue(value, size_bytes, TRUE);
end;

func StoreWithOrder(address: Word, size_bytes: integer {1,2,4,8}, value: Word,
                    order: MemoryOrder)
begin
    let probe = ProbeDataAccess(address, size_bytes, size_bytes, TRUE);
    if RaiseDataAccessFault(probe, address) then return; end;
    StoreTranslated(address, probe.translated_address, size_bytes, value);
    RecordStoreEvent(probe.translated_address, size_bytes, value, order);
end;

func Store(address: Word, size_bytes: integer {1,2,4,8}, value: Word)
begin
    StoreWithOrder(address, size_bytes, value, MemoryOrder_Relaxed);
end;

type ScalarMemoryRequest of record {
    order: MemoryOrder,
    scope: MemoryShareability,
    request_class: MemoryRequestClass
};

type ScalarMemoryAccess of record {
    address: Word,
    translated_address: Word,
    size_bytes: integer {1,2,4,8},
    order: MemoryOrder
};

pure func MemRequest(order: MemoryOrder, scope: MemoryShareability,
                     request_class: MemoryRequestClass) => ScalarMemoryRequest
begin
    return ScalarMemoryRequest {order = order, scope = scope,
                                request_class = request_class};
end;

func ProbeMem(address: Word, size_bytes: integer {1,2,4,8},
              alignment: integer {1,2,4,8}, write: boolean,
              request: ScalarMemoryRequest) => (boolean, ScalarMemoryAccess)
begin
    // The outer Scalar entry binds scope and request provenance for the attempt.
    assert request.scope == _CurrentMemoryShareability;
    assert request.request_class == _CurrentMemoryRequestClass;
    let probe = ProbeDataAccess(address, size_bytes, alignment, write);
    let fault = RaiseDataAccessFault(probe, address);
    return (!fault, ScalarMemoryAccess {
        address = address,
        translated_address = probe.translated_address,
        size_bytes = size_bytes,
        order = request.order
    });
end;

readonly func ReadMemValue(access: ScalarMemoryAccess) => Word
begin
    return LoadTranslatedUnsigned(access.translated_address, access.size_bytes);
end;

func RecordMemRead(access: ScalarMemoryAccess, value: Word)
begin
    RecordLoadEvent(access.translated_address, access.size_bytes, value, access.order);
end;

func MemRead(access: ScalarMemoryAccess) => Word
begin
    let value = ReadMemValue(access);
    RecordMemRead(access, value);
    return value;
end;

func MemWrite(access: ScalarMemoryAccess, value: Word)
begin
    StoreTranslated(access.address, access.translated_address, access.size_bytes, value);
    RecordStoreEvent(access.translated_address, access.size_bytes, value, access.order);
end;
