from __future__ import annotations

import shlex
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
CHECK_UI = ROOT / "scripts/check-ui"


class CheckUiTest(unittest.TestCase):
    def run_bash(self, body: str, marker: Path) -> subprocess.CompletedProcess[str]:
        script = (
            f"source {shlex.quote(str(CHECK_UI))}\n"
            f"marker={shlex.quote(str(marker))}\n"
            'check_ui_begin "check-ui regression"\n'
            + body
        )
        return subprocess.run(
            ["bash", "-c", script],
            cwd=ROOT,
            text=True,
            capture_output=True,
            check=False,
        )

    def test_failure_stops_function_tail_and_propagates_with_errexit(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            marker = Path(directory) / "marker"
            result = self.run_bash(
                """set -e
failing_step() {
    printf 'function-head\n' >>"$marker"
    false
    printf 'function-tail\n' >>"$marker"
}
check_ui_step "failing step" failing_step
printf 'caller-tail\n' >>"$marker"
""",
                marker,
            )

            self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
            self.assertEqual(marker.read_text(), "function-head\n")
            self.assertIn("failing step", result.stderr)
            self.assertIn("FAIL", result.stderr)

    def test_failure_is_capturable_without_enabling_caller_errexit(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            marker = Path(directory) / "marker"
            result = self.run_bash(
                """set +e
failing_step() {
    printf 'function-head\n' >>"$marker"
    false
    printf 'function-tail\n' >>"$marker"
}
check_ui_step "failing step" failing_step
status=$?
[[ $status -eq 1 ]] || exit 71
case $- in *e*) exit 72;; esac
printf 'caller-continued\n' >>"$marker"
""",
                marker,
            )

            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertEqual(
                marker.read_text(),
                "function-head\ncaller-continued\n",
            )

    def test_success_preserves_enabled_caller_errexit(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            marker = Path(directory) / "marker"
            result = self.run_bash(
                """set -e
successful_step() {
    printf 'function-head\n' >>"$marker"
    true
    printf 'function-tail\n' >>"$marker"
}
check_ui_step "successful step" successful_step
case $- in *e*) ;; *) exit 73;; esac
printf 'caller-continued\n' >>"$marker"
""",
                marker,
            )

            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertEqual(
                marker.read_text(),
                "function-head\nfunction-tail\ncaller-continued\n",
            )
            self.assertIn("successful step", result.stdout)
            self.assertIn("PASS", result.stdout)


if __name__ == "__main__":
    unittest.main()
