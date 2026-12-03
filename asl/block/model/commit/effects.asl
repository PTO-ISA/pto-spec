// PTO-UNIT: {"id":"PTO-BLOCK-MODEL-COMMIT-EFFECTS","surface":"block","classification":["model","commit","effects"],"depends_on":["PTO-BLOCK-MODEL-LIFECYCLE-LIFETIME"]}
pure func MemoryRangeWraps(address: Word, length: Word) => boolean
begin
    if length == Zeros{PTO_XLEN} then
        return FALSE;
    end;
    let end_address = address + length;
    return UInt(end_address) < UInt(address);
end;

func ExecuteCrossBlockTransferState(acr_id: bits(10), block_id: bits(7))
begin
    _LastCrossBlockACR = acr_id;
    _LastCrossBlockID = block_id;
    _BARG.transfer_type = BundleTransfer_Indirect;
end;
