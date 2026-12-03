import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).parents[1] / "retry-maven-download.sh"
THROTTLED = """Could not resolve all files for configuration ':app:testRuntimeClasspath'.
Could not GET 'https://repo.maven.apache.org/maven2/org/robolectric/runtime.jar'.
Received status code 429 from server: Too Many Requests
"""


class MavenRetryTest(unittest.TestCase):
    def run_command(self, outcomes, tee_failure=False):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            scenario = root / "scenario.json"
            scenario.write_text(json.dumps({"attempts": 0, "outcomes": outcomes}))
            runner = root / "command.py"
            runner.write_text(
                "import json,sys\n"
                "from pathlib import Path\n"
                "p=Path(sys.argv[1]); data=json.loads(p.read_text())\n"
                "code,output=data['outcomes'][min(data['attempts'],len(data['outcomes'])-1)]\n"
                "data['attempts']+=1; data['args']=sys.argv[2:]\n"
                "p.write_text(json.dumps(data)); print(output); sys.exit(code)\n"
            )
            sleep_log = root / "sleep.log"
            sleep = root / "sleep"
            sleep.write_text(
                '#!/bin/sh\nprintf "%s\\n" "$1" >> "$RETRY_TEST_SLEEP_LOG"\n'
            )
            sleep.chmod(0o755)
            if tee_failure:
                tee = root / "tee"
                tee.write_text("#!/bin/sh\ncat\nexit 9\n")
                tee.chmod(0o755)
            result = subprocess.run(
                [
                    "bash",
                    str(SCRIPT),
                    sys.executable,
                    str(runner),
                    str(scenario),
                    "argument with spaces",
                ],
                env={
                    **os.environ,
                    "PATH": f"{root}:{os.environ['PATH']}",
                    "RETRY_TEST_SLEEP_LOG": str(sleep_log),
                },
                capture_output=True,
                text=True,
                timeout=10,
            )
            state = json.loads(scenario.read_text())
            delays = sleep_log.read_text().splitlines() if sleep_log.exists() else []
            return result, state, delays

    def test_success_runs_once_and_preserves_arguments(self):
        result, state, delays = self.run_command([[0, "BUILD SUCCESSFUL"]])
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(state["attempts"], 1)
        self.assertEqual(state["args"], ["argument with spaces"])
        self.assertEqual(delays, [])

    def test_maven_429_retries_then_succeeds(self):
        result, state, delays = self.run_command(
            [[7, THROTTLED], [0, "BUILD SUCCESSFUL"]]
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(state["attempts"], 2)
        self.assertEqual(delays, ["30"])
        self.assertIn("status=429", result.stdout + result.stderr)

    def test_persistent_maven_429_stops_after_three_attempts(self):
        result, state, delays = self.run_command([[7, THROTTLED]])
        self.assertEqual(result.returncode, 7)
        self.assertEqual(state["attempts"], 3)
        self.assertEqual(delays, ["30", "60"])

    def test_real_test_failure_is_not_retried_even_with_429_in_output(self):
        result, state, delays = self.run_command(
            [[1, THROTTLED + "There were failing tests."]]
        )
        self.assertEqual(result.returncode, 1)
        self.assertEqual(state["attempts"], 1)
        self.assertEqual(delays, [])

    def test_non_throttling_build_failure_is_not_retried(self):
        result, state, delays = self.run_command(
            [[2, "Compilation failed: unresolved reference"]]
        )
        self.assertEqual(result.returncode, 2)
        self.assertEqual(state["attempts"], 1)
        self.assertEqual(delays, [])

    def test_other_429_or_maven_404_is_not_retried(self):
        for output in [
            THROTTLED.replace("repo.maven.apache.org", "api.example.com"),
            THROTTLED.replace("429", "404"),
        ]:
            with self.subTest(output=output):
                result, state, delays = self.run_command([[3, output]])
                self.assertEqual(result.returncode, 3)
                self.assertEqual(state["attempts"], 1)
                self.assertEqual(delays, [])

    def test_mixed_central_404_and_plugin_portal_429_is_not_retried(self):
        output = THROTTLED.replace("429", "404") + THROTTLED.replace(
            "repo.maven.apache.org", "plugins.gradle.org"
        )
        result, state, delays = self.run_command(
            [[23, output], [0, "BUILD SUCCESSFUL"]]
        )
        self.assertEqual(result.returncode, 23)
        self.assertEqual(state["attempts"], 1)
        self.assertEqual(delays, [])

    def test_central_429_with_another_repository_failure_is_not_retried(self):
        output = THROTTLED + THROTTLED.replace(
            "repo.maven.apache.org", "plugins.gradle.org"
        ).replace("429", "404")
        result, state, delays = self.run_command(
            [[23, output], [0, "BUILD SUCCESSFUL"]]
        )
        self.assertEqual(result.returncode, 23)
        self.assertEqual(state["attempts"], 1)
        self.assertEqual(delays, [])

    def test_original_command_failure_wins_over_log_writer_failure(self):
        result, state, delays = self.run_command(
            [[137, "Command failed"]], tee_failure=True
        )
        self.assertEqual(result.returncode, 137)
        self.assertEqual(state["attempts"], 1)
        self.assertEqual(delays, [])

    def test_log_writer_failure_still_fails_successful_command(self):
        result, state, delays = self.run_command(
            [[0, "BUILD SUCCESSFUL"]], tee_failure=True
        )
        self.assertEqual(result.returncode, 9)
        self.assertEqual(state["attempts"], 1)
        self.assertEqual(delays, [])


if __name__ == "__main__":
    unittest.main()
