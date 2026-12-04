#!/usr/bin/env python3
"""Regression tests for Reader-specific semantic gates."""

import sys
import unittest
from pathlib import Path


READER = Path(__file__).resolve().parent
sys.path.insert(0, str(READER))

from check_samples import check_acre_operation  # noqa: E402
from rebind_reconciliation import rebind_source  # noqa: E402
from review_lineage import canonical_page, sha256  # noqa: E402


class ReaderChecksTest(unittest.TestCase):
    ACRE_OPERATION = """
let ring = CurrentACR();
let saved = RecoveryContext[ring];
if !ValidRecoveryContext(ring) then
    RaiseTrap(Fault_ExecutionStateCheck, TPC);
    RecoveryContext[ring] = saved;
    return;
end;
if !CommitBlock(Block.sequential_pc) then return; end;
RestoreRecoveryContext(ring);
ArchitectureRequestEpoch = ArchitectureRequestEpoch + 1;
"""

    def test_acre_rejects_lost_trap_path(self):
        mutation = self.ACRE_OPERATION.replace(
            "    RaiseTrap(Fault_ExecutionStateCheck, TPC);\n", "")
        with self.assertRaisesRegex(ValueError, "ACRE must retain"):
            check_acre_operation(READER / "scalar/sys/ACRE.md", mutation)

    def test_acre_rejects_lost_restore_path(self):
        mutation = self.ACRE_OPERATION.replace("RestoreRecoveryContext(ring);\n", "")
        with self.assertRaisesRegex(ValueError, "ACRE must retain"):
            check_acre_operation(READER / "scalar/sys/ACRE.md", mutation)

    def test_acre_rejects_comment_decoys(self):
        mutation = """
let ring = CurrentACR();
// RaiseTrap(Fault_ExecutionStateCheck, TPC);
// RecoveryContext[ring] = saved;
// CommitBlock(Block.sequential_pc);
// RestoreRecoveryContext(ring);
// ArchitectureRequestEpoch = ArchitectureRequestEpoch + 1;
"""
        with self.assertRaisesRegex(ValueError, "ACRE must retain"):
            check_acre_operation(READER / "scalar/sys/ACRE.md", mutation)

    def test_lineage_body_ignores_only_audited_commit_pointers(self):
        first = (b"---\nbaseline_commit: " + b"a" * 40
                 + b"\nreconciliation_commit: " + b"c" * 40
                 + b"\nstatus: RECONCILED\n---\nbody\n")
        second = (b"---\nbaseline_commit: " + b"b" * 40
                  + b"\nreconciliation_commit: " + b"d" * 40
                  + b"\nstatus: RECONCILED\n---\nbody\n")
        changed = second.replace(b"body", b"changed")
        injected = second + (
            b"baseline_commit: " + b"e" * 40 + b" trailing visible text\n")
        self.assertEqual(sha256(canonical_page(first)), sha256(canonical_page(second)))
        self.assertNotEqual(sha256(canonical_page(first)), sha256(canonical_page(changed)))
        self.assertNotEqual(sha256(canonical_page(second)), sha256(canonical_page(injected)))

    def test_lineage_rejects_malformed_header_commit_pointer(self):
        malformed = (
            b"---\nbaseline_commit: " + b"a" * 40
            + b" trailing\nstatus: RECONCILED\n---\nbody\n")
        with self.assertRaisesRegex(ValueError, "invalid baseline_commit"):
            canonical_page(malformed)

    def test_rebind_changes_only_initial_header_pointer(self):
        source = (
            "---\nid: PTO-TEST\nbaseline_commit: " + "a" * 40
            + "\nstatus: RECONCILED\nreconciliation_commit: " + "b" * 40
            + "\n---\nbody\nreconciliation_commit: " + "c" * 40 + "\n")
        updated, rebound = rebind_source(source, "d" * 40, "test.md")
        self.assertTrue(rebound)
        self.assertIn("reconciliation_commit: " + "d" * 40 + "\n---\n", updated)
        self.assertTrue(updated.endswith(
            "body\nreconciliation_commit: " + "c" * 40 + "\n"))


if __name__ == "__main__":
    unittest.main()
