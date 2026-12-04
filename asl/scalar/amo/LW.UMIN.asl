// PTO-INSTRUCTION: {"assembly":["lw.umin<.{aq, rl, f, aqrl, aqf, rlf, aqrlf}> [SrcL], SrcR, {->t, ->u, ->Rd}"],"block":[],"catalog_indices":[343],"catalog_records":[{"asm":"lw.umin<.{aq, rl, f, aqrl, aqf, rlf, aqrlf}> [SrcL], SrcR, {->t, ->u, ->Rd}","constraints":[],"encoding":[{"index":0,"mask":"0x7800707f","match":"0x3800200b","width_bits":32}],"encoding_kind":"L32","fields":[{"name":"RegDst","pieces":[{"instruction_lsb":7,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcL","pieces":[{"instruction_lsb":15,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"SrcR","pieces":[{"instruction_lsb":20,"value_lsb":0,"width":5}],"signedness":"encoding-defined","width":5},{"name":"aq","pieces":[{"instruction_lsb":26,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"far","pieces":[{"instruction_lsb":31,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1},{"name":"rl","pieces":[{"instruction_lsb":25,"value_lsb":0,"width":1}],"signedness":"encoding-defined","width":1}],"form_id":"lw_umin_32_fd9b7bb538a3","length_bits":32,"mnemonic":"LW.UMIN","semantic_family":"AMO","semantic_group":"AMO","semantic_handler":"AtomicReadModifyWrite","semantic_summary":"LW.UMIN atomically stores the width-sized unsigned minimum and publishes the prior memory value.","status":"accepted"}],"classification":["amo"],"contract":{"block_composition":["none"],"canonical_assembly":["lw.umin [SrcL], SrcR, ->Rd","lw.umin.aq [SrcL], SrcR, ->Rd","lw.umin.rl [SrcL], SrcR, ->Rd","lw.umin.f [SrcL], SrcR, ->Rd","lw.umin.aqrl [SrcL], SrcR, ->Rd","lw.umin.aqf [SrcL], SrcR, ->Rd","lw.umin.rlf [SrcL], SrcR, ->Rd","lw.umin.aqrlf [SrcL], SrcR, ->Rd"],"defaults":["SrcL, SrcR, and RegDst are required Reg5 fields. Encoded source zero reads the architectural zero register; encoded destination zero discards the published old value.","aq=0 and rl=0 select relaxed ordering. aq=1 selects acquire, rl=1 selects release, and aq=1 with rl=1 selects acquire-release.","far=0 selects the default flat-address route. far=1 is a profile routing hint; the reference profile preserves the same architectural address and atomic result."],"encoding_class":"standalone-encoded","examples":["lw.umin [a0], a1, ->a2","lw.umin.aqrl [t#1], u#1, ->t","lw.umin.f [sp], a0, ->u"],"exceptions":["The effective address must be aligned to 4 bytes. Alignment, translation, and permission checks occur before effects in that precedence order and report the original address.","Read and write access probes both complete before the memory load or store, and both probes must resolve to the same translated address.","On a fault, the instruction publishes no destination, performs no load, store, event, reservation update, or TPC advance. Trap entry saves the original TPC and recovery restores that TPC for full reissue.","An undecodable or operand-illegal form raises Fault_IllegalInstruction before effects."],"field_contracts":{},"field_zero_meanings":{"RegDst":"Encoded zero discards the published old value.","SrcL":"Encoded zero reads the architectural zero register as the atomic address.","SrcR":"Encoded zero supplies numeric zero as the atomic operand.","aq":"Encoded zero disables acquire ordering.","far":"Encoded zero selects the default flat-address route.","rl":"Encoded zero disables release ordering."},"legality":["All 32 Reg5 source encodings are assigned: 0..23 select absolute GPRs, 24..27 select T#1..T#4, and 28..31 select U#1..U#4.","All 32 Reg5 destination encodings are assigned. Destination code 0 and destination codes 24..29 discard. Destination code 30 pushes U, destination code 31 pushes T, and codes 1..23 write the named absolute GPR.","The effective address must be aligned to 4 bytes. aq, rl, and far have no reserved combinations."],"memory_effects":["Atomically read one aligned 4-byte little-endian value, compute the width-sized unsigned minimum, and write one 4-byte result to the same location.","On success, record one atomic memory event. A completed overlapping write invalidates the overlapping local reservation; a nonoverlapping reservation remains valid.","The published old value is sign-extended from 32 bits to XLEN."],"operands":[{"field":"SrcL","role":"Reg5 atomic address source"},{"field":"SrcR","role":"Reg5 atomic operand source"},{"field":"RegDst","role":"Reg5 old-value destination"},{"field":"aq","role":"acquire ordering bit"},{"field":"rl","role":"release ordering bit"},{"field":"far","role":"flat-address routing hint"}],"ordering":["aq=0,rl=0 records relaxed ordering; aq=1,rl=0 acquire; aq=0,rl=1 release; aq=1,rl=1 acquire-release.","far changes only the route hint in the reference profile and does not change ordering, address arithmetic, or the read-modify-write result."],"standalone_opcode":true,"state_effects":["Snapshot SrcL and SrcR before every memory or destination effect, so GPR and T/U source aliases observe the pre-instruction values.","LW.UMIN computes the unsigned minimum at 32-bit width and publishes the prior memory value only after a successful atomic commit.","The published old value is sign-extended from 32 bits to XLEN.","Successful execution advances TPC by four bytes. On a fault, the instruction does not retire; trap entry saves the original TPC, redirects the live TPC to the trap vector, and recovery restores that TPC for full reissue."]},"depends_on":["PTO-BLOCK-MODEL-SCHEMA-BUNDLE-ENCODING","PTO-SCALAR-MODEL-TYPES-OPERANDS","PTO-SCALAR-MODEL-DISPATCH-DECODE","PTO-SCALAR-MODEL-AMO-SEMANTICS","PTO-SCALAR-MODEL-AGU-MEMORY"],"id":"PTO-SCALAR-LW-UMIN","mnemonic":"LW.UMIN","summary":"LW.UMIN atomically stores the width-sized unsigned minimum and publishes the prior memory value.","surface":"scalar"}
// PTO-REVIEW: {"review_method":"formal-definition-read","outcome":"FORMAL-COMPLETE","reviewed_fields":["assembly","encoding","defaults","operation","state","memory","ordering","faults","reserved"]}
func ExecuteLWUMIN(instruction: bits(48),
                   form: integer {0..PTO_SCALAR_FORM_COUNT-1})
begin
    let RegDst: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_RegDst)[4:0];
    let SrcL: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcL)[4:0];
    let SrcR: bits(5) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_SrcR)[4:0];
    let aq: bits(1) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_aq)[0:0];
    let far: bits(1) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_far)[0:0];
    let rl: bits(1) = DecodeScalarOperandRaw(
        instruction, form, ScalarField_rl)[0:0];
    let scope = _CurrentMemoryShareability;

    // DOC-BEGIN: decode
    let d = UInt(RegDst);
    let n = UInt(SrcL);
    let m = UInt(SrcR);
    let order = MemOrder(aq == '1', rl == '1');
    let far_hint = far == '1';
    // DOC-END: decode

    // DOC-BEGIN: operation
    let address = AtomicAddress(Reg5(n), far_hint);
    let operand = Reg5(m)[31:0];

    let request = MemRequest(order, scope, MemoryRequestClass_Scalar);
    let (ok, access) = ProbeAtomic(address, 4, request);
    if !ok then return; end;

    let (txn, old) = BeginAtomic(access);
    let previous = old[31:0];
    var result: bits(32) = operand;
    if UInt(previous) < UInt(operand) then
        result = previous;
    end;
    EndAtomic(txn, TRUE, ZeroExtend{PTO_XLEN}(result));
    Reg5(d) = SignExtend{PTO_XLEN}(old[31:0]);
    // DOC-END: operation
end;
