// PTO-UNIT: {"id":"PTO-SCALAR-MODEL-SYS-REGISTERS","surface":"scalar","classification":["model","sys","registers"],"depends_on":["PTO-SCALAR-MODEL-SYS-SEMANTICS","PTO-ARCH-SYSTEM-REGISTERS-MAINTENANCE","PTO-ARCH-STATE-MESSAGE-BUFFER"]}
// PTO-REQ-SCALAR-SSR-001, PTO-REQ-RESET-001: canonical 24-bit
// system-register addressing with explicit Access Control Ring checks.
// NDF-BEGIN: PTO-SCALAR-EBSTATEP-STORAGE-001
// ndf: kind=contract level=L1 layer=state status=accepted
// EBSTATEP_ACRn MUST be manager-only, per-ACR pure pointer storage. A write
// MUST clear bits [5:0] before storing the value. Reads MUST return those bits
// as zero, and neither read nor write MUST perform an implicit memory access.
// NDF-END: PTO-SCALAR-EBSTATEP-STORAGE-001

readonly func SystemRegisterAccessPermitted(
    address: SystemRegisterAddress, write: boolean,
    ring: AccessControlRing) => boolean
begin
    if IsMessageBufferConfigAddress(address) then return ring == 0; end;
    // Base registers are available at every level. Context, translation, and
    // debug register families are ACR0-only in the PTO v0 profile.
    return UInt(address[11:0]) < 0x0f00 || ring == 0;
end;

pure func IsBaseSystemRegisterAddress(address: SystemRegisterAddress) => boolean
begin
    return address == Zeros{24} + 0x0000 ||
           address == Zeros{24} + 0x0001 ||
           address == Zeros{24} + 0x0010 ||
           address == Zeros{24} + 0x0020 ||
           address == Zeros{24} + 0x0021 ||
           address == Zeros{24} + 0x0022 ||
           address == Zeros{24} + 0x0023 ||
           address == Zeros{24} + 0x0024 ||
           address == Zeros{24} + 0x0025 ||
           address == Zeros{24} + 0x0026 ||
           address == Zeros{24} + 0x0027 ||
           address == Zeros{24} + 0x0028 ||
           address == Zeros{24} + 0x0029 ||
           address == Zeros{24} + 0x0050 ||
           address == Zeros{24} + 0x0051 ||
           address == Zeros{24} + 0x0c00;
end;

pure func BaseSystemRegisterOfAddress(address: SystemRegisterAddress) => SystemRegister
begin
    case UInt(address) of
        when 0x0000 => return SystemRegister_THREAD_PTR;
        when 0x0001 => return SystemRegister_GLOBAL_PTR;
        when 0x0010 => return SystemRegister_TIME;
        when 0x0020 => return SystemRegister_CORE_STATE;
        when 0x0021 => return SystemRegister_CORE_ID;
        when 0x0022 => return SystemRegister_VENDOR;
        when 0x0023 => return SystemRegister_VERSION;
        when 0x0024 => return SystemRegister_CORE_FEATURE;
        when 0x0025 => return SystemRegister_CORE_FEATURE_ENABLE;
        when 0x0026 => return SystemRegister_THREAD_ID;
        when 0x0027 => return SystemRegister_TILE_CAPACITY;
        when 0x0028 => return SystemRegister_CORE_PGAS_BASE;
        when 0x0029 => return SystemRegister_CORE_PGAS_LIMIT;
        when 0x0050 => return SystemRegister_BLOCKNUM;
        when 0x0051 => return SystemRegister_BLOCKID;
        when 0x0c00 => return SystemRegister_CYCLE;
        otherwise => unreachable;
    end;
end;

pure func SystemRegisterFileIndexOf(address: SystemRegisterAddress)
        => SystemRegisterFileIndex
begin
    assert address[23:16] == Zeros{8};
    return UInt(address[15:0]) as SystemRegisterFileIndex;
end;

func ReadSystemRegisterAddress(address: SystemRegisterAddress) => Word
begin
    if !SystemRegisterAccessPermitted(address, FALSE, CurrentACR()) then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return Zeros{PTO_XLEN};
    end;
    let access = SystemRegisterAccessOf(address);
    if access == SystemRegisterAccess_Unknown ||
       access == SystemRegisterAccess_WriteOnly then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return Zeros{PTO_XLEN};
    end;
    if IsMessageBufferAddress(address) then
        return ReadMessageBufferRegister(address);
    end;
    if IsBaseSystemRegisterAddress(address) then
        return ReadSystemRegister(BaseSystemRegisterOfAddress(address));
    end;

    let low_index = UInt(address[11:0]);
    let ring = UInt(address[15:12]) as AccessControlRing;
    if low_index == 0x0f02 then return PackTrapStatus(ring); end;
    if low_index == 0x0f03 then return _ACRTrapArgument0[[ring]]; end;
    if low_index == 0x0f08 then return ReadInterruptPending(ring); end;
    if low_index == 0x0f09 then return ReadTopPendingInterrupt(ring); end;
    if low_index == 0x0f20 then return ReadMonotonicTime(); end;
    return _ExtendedSystemRegisters[[SystemRegisterFileIndexOf(address)]];
end;

readonly func SystemRegisterWritePermitted(address: SystemRegisterAddress)
    => boolean
begin
    let access = SystemRegisterAccessOf(address);
    return SystemRegisterAccessPermitted(address, TRUE, CurrentACR()) &&
           access != SystemRegisterAccess_Unknown &&
           access != SystemRegisterAccess_ReadOnly;
end;

readonly func SystemRegisterSwapPermitted(address: SystemRegisterAddress)
    => boolean
begin
    return !IsMessageBufferAddress(address) &&
           SystemRegisterAccessPermitted(address, FALSE, CurrentACR()) &&
           SystemRegisterAccessPermitted(address, TRUE, CurrentACR()) &&
           SystemRegisterAccessOf(address) == SystemRegisterAccess_ReadWrite;
end;

func WriteSystemRegisterAddress(address: SystemRegisterAddress, value: Word)
begin
    if !SystemRegisterWritePermitted(address) then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return;
    end;
    if IsMessageBufferAddress(address) then
        WriteMessageBufferRegister(address, value);
        return;
    end;
    if IsBaseSystemRegisterAddress(address) then
        WriteSystemRegister(BaseSystemRegisterOfAddress(address), value);
        return;
    end;

    let low_index = UInt(address[11:0]);
    let ring = UInt(address[15:12]) as AccessControlRing;
    if low_index == 0x0f02 then
        UnpackTrapStatus(ring, value);
    elsif low_index == 0x0f03 then
        _ACRTrapArgument0[[ring]] = value;
    else
        if low_index == 0x0f0a then
            EndOfInterrupt(ring, value);
        else
            let stored_value = if low_index == 0x0f04 then
                value AND NOT (Zeros{PTO_XLEN} + 0x3f)
                else value;
            _ExtendedSystemRegisters[[SystemRegisterFileIndexOf(address)]] = stored_value;
            if low_index == 0x0f21 then RefreshTimerPending(ring); end;
        end;
    end;
end;

func SwapSystemRegisterAddress(address: SystemRegisterAddress, value: Word) => Word
begin
    // A swap is a read/write transaction.  Preflight both permissions and the
    // access class before reading so a rejected swap cannot trigger read-side
    // effects such as timer-pending refresh on a read-only register.
    if !SystemRegisterSwapPermitted(address) then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return Zeros{PTO_XLEN};
    end;
    let old_value = ReadSystemRegisterAddress(address);
    if _LastFault == Fault_None then WriteSystemRegisterAddress(address, value); end;
    return old_value;
end;

func ExecuteSystemRegisterGet(destination: Reg5Selector,
                              address: SystemRegisterAddress)
begin
    let value = ReadSystemRegisterAddress(address);
    if _LastFault == Fault_None && !_ScalarExecutionBlocked then
        WriteReg5(destination, value);
    end;
end;

func ExecuteCompressedSystemRegisterGet(address: SystemRegisterAddress)
begin
    let value = ReadSystemRegisterAddress(address);
    if _LastFault == Fault_None && !_ScalarExecutionBlocked then
        WriteCompressedTResult(value);
    end;
end;

func ExecuteSystemRegisterSet(source: Reg5Selector,
                              address: SystemRegisterAddress)
begin
    if !SystemRegisterWritePermitted(address) then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return;
    end;
    if !MessageBufferWritePreflight(address) then return; end;
    let value = ReadReg5(source);
    WriteSystemRegisterAddress(address, value);
end;

func ExecuteSystemRegisterSwap(destination: Reg5Selector, source: Reg5Selector,
                               address: SystemRegisterAddress)
begin
    if !SystemRegisterSwapPermitted(address) then
        SetFault(Fault_IllegalInstruction, ReadPC());
        return;
    end;
    let value = ReadReg5(source);
    let old_value = SwapSystemRegisterAddress(address, value);
    if _LastFault == Fault_None then WriteReg5(destination, old_value); end;
end;
