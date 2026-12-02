import os
from pathlib import Path
import shutil
import sqlite3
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

    def test_smoke_test_never_launches_the_app_without_both_network_guards(self):
        adb = self.bin / "adb"
        adb.write_text("""#!/bin/sh
case "$*" in
  *"shell getconf PAGE_SIZE") echo 16384 ;;
  *"shell getprop ro.build.version.sdk") echo 35 ;;
  *"shell id -u") echo 0 ;;
  *"shell cmd package list packages -U io.scelus.dienstplan")
    echo 'package:io.scelus.dienstplan uid:10123' ;;
  *"shell ip6tables -C"*) exit 1 ;;
  *"shell iptables -C"*) exit "${IPV4_CHECK_RESULT:-0}" ;;
esac
""")
        marker = self.root / "app-was-launched"
        maestro = self.bin / "maestro"
        maestro.write_text('#!/bin/sh\ntouch "$LAUNCH_MARKER"\n')
        maestro.chmod(0o755)
        for ipv4_result in [0, 1]:
            with self.subTest(ipv4_result=ipv4_result):
                result = subprocess.run(
                    ["bash", str(SCRIPTS / "smoke-android-16kb.sh"), "unused.apk"],
                    cwd=self.root,
                    env={
                        **self.env,
                        "ANDROID_SERIAL": "emulator-5554",
                        "IPV4_CHECK_RESULT": str(ipv4_result),
                        "LAUNCH_MARKER": str(marker),
                    },
                    capture_output=True,
                    text=True,
                )
                self.assertNotEqual(result.returncode, 0)
                self.assertFalse(marker.exists())

    def _runtime_stub(self, sdk, theme):
        adb = self.bin / "adb"
        adb.write_text("""#!/bin/sh
printf '%s\\n' "$*" >> "$ADB_CALLS"
case "$*" in
  *"shell getconf PAGE_SIZE") echo 16384 ;;
  *"shell getprop ro.build.version.sdk") echo "$TEST_SDK" ;;
  *"shell setprop"*) test "$TEST_SDK" -ge 36 ;;
  *"shell getprop bionic.linker.16kb.app_compat.enabled") echo true ;;
  *"shell getprop pm.16kb.app_compat.disabled") echo false ;;
  *"shell id -u") echo 0 ;;
  *"shell cmd package list packages -U io.scelus.dienstplan")
    echo 'package:io.scelus.dienstplan uid:10123' ;;
  *"shell pidof io.scelus.dienstplan") echo 123 ;;
  *"pull /data/user/0/io.scelus.dienstplan/databases"*)
    mkdir -p build/16kb-smoke/native-state/databases
    cp "$TEST_DB" build/16kb-smoke/native-state/databases/dienstplan.db ;;
esac
""")
        marker = self.root / "app-was-launched"
        maestro = self.bin / "maestro"
        maestro.write_text('#!/bin/sh\ntouch "$LAUNCH_MARKER"\n')
        maestro.chmod(0o755)
        db = self.root / "source.db"
        with sqlite3.connect(db) as connection:
            connection.execute("CREATE TABLE settings (theme_mode TEXT)")
            connection.execute("INSERT INTO settings VALUES (?)", (theme,))
        result = subprocess.run(
            ["bash", str(SCRIPTS / "smoke-android-16kb.sh"), "unused.apk"],
            cwd=self.root,
            env={
                **self.env,
                "ANDROID_SERIAL": "emulator-5554",
                "LAUNCH_MARKER": str(marker),
                "TEST_DB": str(db),
                "TEST_SDK": str(sdk),
            },
            capture_output=True,
            text=True,
        )
        return result, marker

    def test_api_35_needs_no_newer_compatibility_properties(self):
        result, marker = self._runtime_stub(35, "dark")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(marker.exists())
        self.assertNotIn("setprop", self.calls.read_text())

    def test_api_36_rejects_unconfirmed_compatibility_settings_before_launch(self):
        result, marker = self._runtime_stub(36, "dark")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(marker.exists())

    def test_smoke_test_rejects_missing_native_theme_persistence(self):
        result, marker = self._runtime_stub(35, "light")
        self.assertNotEqual(result.returncode, 0)
        self.assertTrue(marker.exists())
        self.assertIn("theme", result.stderr.lower())

    def test_ci_build_preserves_a_dangling_keystore_symlink(self):
        scripts = self.root / ".github/scripts"
        scripts.mkdir(parents=True)
        script = scripts / "build-android-ci-release.sh"
        shutil.copy2(SCRIPTS / script.name, script)
        key = self.root / "android/app/keystore.jks"
        key.parent.mkdir(parents=True)
        key.symlink_to(self.root / "unmounted-secrets/key.jks")
        result = subprocess.run(
            ["bash", str(script), "unused.jar"], capture_output=True, text=True
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertTrue(key.is_symlink())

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
