from __future__ import annotations

import json
import unittest
from pathlib import Path

from scripts.instruction_symbols import contract_symbol


ROOT = Path(__file__).resolve().parents[2]


def instruction_metadata(mnemonic: str) -> dict[str, object]:
    path = ROOT / "asl" / "scalar" / "sys" / f"{mnemonic}.asl"
    first_line = path.read_text(encoding="utf-8").splitlines()[0]
    prefix = "// PTO-INSTRUCTION: "
    if not first_line.startswith(prefix):
        raise AssertionError(f"{path} has no PTO-INSTRUCTION record")
    return json.loads(first_line.removeprefix(prefix))


class ScalarSysContractTest(unittest.TestCase):
    def test_dsb_and_isb_keep_input_only_legacy_aliases(self) -> None:
        self.assertEqual(
            instruction_metadata("DSB")["contract"]["assembly_aliases"],
            ["fence.d pred_imm, succ_imm"],
        )
        self.assertEqual(
            instruction_metadata("ISB")["contract"]["assembly_aliases"],
            ["fence.i"],
        )
        self.assertEqual(
            instruction_metadata("DSB")["contract"]["canonical_assembly"],
            ["dsb pred_imm, succ_imm"],
        )
        self.assertEqual(
            instruction_metadata("ISB")["contract"]["canonical_assembly"],
            ["isb"],
        )

    def test_sys_reg5_operand_roles_are_explicit(self) -> None:
        source_role = "Reg5 source: R0..R23, T#1..T#4, or U#1..U#4"
        destination_role = (
            "Reg5 destination: discard, R1..R23, push U, or push T"
        )

        for owner in sorted((ROOT / "asl/scalar/sys").glob("*.asl")):
            metadata = instruction_metadata(owner.stem)
            operands = {
                operand["field"]: operand["role"]
                for operand in metadata["contract"]["operands"]
            }
            with self.subTest(mnemonic=owner.stem):
                if "SrcL" in operands:
                    self.assertEqual(operands["SrcL"], source_role)
                if "RegDst" in operands:
                    self.assertEqual(operands["RegDst"], destination_role)

    def test_every_sys_owner_is_formally_complete_and_nontrivial(self) -> None:
        owners = sorted((ROOT / "asl/scalar/sys").glob("*.asl"))
        self.assertEqual(len(owners), 34)

        for owner in owners:
            text = owner.read_text(encoding="utf-8")
            mnemonic = owner.stem.replace(".", "_")
            with self.subTest(mnemonic=owner.stem):
                self.assertIn('"outcome":"FORMAL-COMPLETE"', text)
                self.assertIn(
                    contract_symbol("RequiresSystemBlock", mnemonic), text
                )
                self.assertGreaterEqual(len(text.splitlines()), 28)

    def test_lsrget_reads_barg_not_system_registers(self) -> None:
        dispatch = (ROOT / "asl/scalar/model/dispatch/sys.asl").read_text(
            encoding="utf-8"
        )
        start = dispatch.index("when ScalarOperation_LSRGET =>")
        end = dispatch.index("when ScalarOperation_SSRGET =>", start)
        lsrget = dispatch[start:end]

        self.assertIn("ExecuteLSRGET(instruction, form)", lsrget)
        owner = (ROOT / "asl/scalar/sys/LSRGET.asl").read_text(encoding="utf-8")
        operation = owner.split("func ExecuteLSRGET(", 1)[1]
        self.assertLess(
            operation.index("CurrentBARGWordApplicable(id)"),
            operation.index("ReadCurrentBARGWord(id)"),
        )
        self.assertNotIn("ReadSystemRegisterAddress", operation)

        metadata = instruction_metadata("LSRGET")
        record = metadata["catalog_records"][0]
        self.assertEqual(record["semantic_handler"], "ExecuteLocalStateRegisterGet")
        self.assertEqual(record["constraints"], [])
        self.assertIn(
            "IDs 3 through 4095 are reserved",
            metadata["contract"]["legality"][0],
        )

    def test_compressed_ssrget_assigns_only_three_direct_ids(self) -> None:
        metadata = instruction_metadata("C.SSRGET")
        constraints = metadata["catalog_records"][0]["constraints"]

        self.assertEqual(
            constraints,
            [{"field": "SSRID", "operator": "one-of", "values": [0, 1, 16]}],
        )

    def test_acre_assigns_only_two_alias_request_types(self) -> None:
        metadata = instruction_metadata("ACRE")
        constraints = metadata["catalog_records"][0]["constraints"]

        self.assertEqual(
            constraints,
            [{"field": "RRA_Type", "operator": "one-of", "values": [0, 1]}],
        )

    def test_breakpoint_cause_has_no_parallel_tag_state(self) -> None:
        semantics = (ROOT / "asl/scalar/model/sys/semantics.asl").read_text(
            encoding="utf-8"
        )
        faults = (ROOT / "asl/arch/memory-model/fault-precision.asl").read_text(
            encoding="utf-8"
        )
        execution_context = (
            ROOT / "asl/arch/programming-model/execution-context.asl"
        ).read_text(encoding="utf-8")

        self.assertNotIn("_BreakpointTag", semantics)
        self.assertNotIn("_BreakpointTag", execution_context)
        self.assertIn("SetFaultWithCause", semantics)
        self.assertIn("func SetFaultWithCause", faults)

    def test_register_write_preflights_before_source_read(self) -> None:
        for mnemonic in ("SSRSET", "HL.SSRSET"):
            with self.subTest(mnemonic=mnemonic):
                owner = (ROOT / "asl/scalar/sys" / f"{mnemonic}.asl").read_text(
                    encoding="utf-8"
                )
                setter = owner.split(f"func Execute{mnemonic.replace('.', '')}(", 1)[1]

                permission = setter.index("SystemRegisterWritePermitted")
                buffer = setter.index("MessageBufferWritePreflight")
                source_read = setter.index("Reg5(n)")
                self.assertLess(permission, buffer)
                self.assertLess(buffer, source_read)

    def test_register_swap_preflights_before_source_read(self) -> None:
        owner = (ROOT / "asl/scalar/sys/SSRSWAP.asl").read_text(encoding="utf-8")
        swap = owner.split("func ExecuteSSRSWAP(", 1)[1]

        preflight = swap.index("SystemRegisterSwapPermitted")
        source_read = swap.index("Reg5(n)")
        transaction = swap.index("SwapSystemRegisterAddress")
        self.assertLess(preflight, source_read)
        self.assertLess(source_read, transaction)

    def test_scalar_placement_precedes_operand_legality(self) -> None:
        top_level = (ROOT / "asl/scalar/model/dispatch/top-level.asl").read_text(
            encoding="utf-8"
        )

        placement = top_level.index("ScalarOperationApplicable")
        operand_legality = top_level.index("ScalarFormOperandsLegal")
        self.assertLess(placement, operand_legality)

    def test_acrc_marks_the_terminal_sys_position_before_trap_entry(self) -> None:
        owner = (ROOT / "asl/scalar/sys/ACRC.asl").read_text(encoding="utf-8")
        close_request = owner.split("func ExecuteACRC(", 1)[1]

        marker = close_request.index("_SystemBlockTerminalPending = TRUE")
        trap_entry = close_request.index("RaiseServiceRequest")
        self.assertLess(marker, trap_entry)

    def test_acre_preflights_then_commits_then_recovers(self) -> None:
        owner = (ROOT / "asl/scalar/sys/ACRE.asl").read_text(encoding="utf-8")
        enter_request = owner.split("func ExecuteACRE(", 1)[1]

        preflight = enter_request.index("TrapContextRecoverable")
        commit = enter_request.index("CompleteBundleAt")
        recover = enter_request.index("RecoverTrapContext")
        self.assertLess(preflight, commit)
        self.assertLess(commit, recover)
        self.assertIn("let recovery_context = _TrapContexts[[target]]", enter_request)
        self.assertIn("_TrapContexts[[target]] = recovery_context", enter_request)

    def test_terminal_sys_position_accepts_only_stop_or_new_start(self) -> None:
        top_level = (ROOT / "asl/block/model/dispatch/top-level.asl").read_text(
            encoding="utf-8"
        )

        terminal_check = top_level.index("_SystemBlockTerminalPending")
        operand_legality = top_level.index("CommandFormOperandsLegal")
        self.assertLess(terminal_check, operand_legality)
        self.assertIn("CommandHandler_ExecuteBundleStop", top_level)
        self.assertIn("CommandHandler_ExecuteBundleStart", top_level)


if __name__ == "__main__":
    unittest.main()
