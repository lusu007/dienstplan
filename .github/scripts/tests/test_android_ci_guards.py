import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

SCRIPTS = Path(__file__).parents[1]


class AndroidCiGuardsTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.bin = self.root / "bin"
        self.bin.mkdir()
        self.calls = self.root / "adb-calls"
        adb = self.bin / "adb"
        adb.write_text(
            '#!/bin/sh\nprintf "%s\\n" "$*" >> "$ADB_CALLS"\nprintf "4096\\n"\n'
        )
        adb.chmod(0o755)
        self.env = {
            **os.environ,
            "PATH": str(self.bin) + os.pathsep + os.environ["PATH"],
            "ADB_CALLS": str(self.calls),
        }

    def test_smoke_test_rejects_a_physical_device_without_contacting_adb(self):
        result = subprocess.run(
            ["bash", str(SCRIPTS / "smoke-android-16kb.sh"), "unused.apk"],
            env={**self.env, "ANDROID_SERIAL": "physical-device"},
            capture_output=True,
            text=True,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("not_an_emulator", result.stderr)
        self.assertFalse(self.calls.exists())

    def test_smoke_test_rejects_four_kb_before_installing_or_clearing_data(self):
        result = subprocess.run(
            ["bash", str(SCRIPTS / "smoke-android-16kb.sh"), "unused.apk"],
            env={**self.env, "ANDROID_SERIAL": "emulator-5554"},
            capture_output=True,
            text=True,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("incorrect_page_size", result.stderr)
        self.assertEqual(
            self.calls.read_text().strip(), "-s emulator-5554 shell getconf PAGE_SIZE"
        )

    def test_ci_build_refuses_to_replace_or_remove_an_existing_keystore(self):
        scripts = self.root / ".github/scripts"
        scripts.mkdir(parents=True)
        script = scripts / "build-android-ci-release.sh"
        shutil.copy2(SCRIPTS / script.name, script)
        key = self.root / "android/app/keystore.jks"
        key.parent.mkdir(parents=True)
        key.write_bytes(b"existing key must survive")
        result = subprocess.run(
            ["bash", str(script), "unused.jar"], capture_output=True, text=True
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("existing_keystore", result.stderr)
        self.assertEqual(key.read_bytes(), b"existing key must survive")


if __name__ == "__main__":
    unittest.main()
