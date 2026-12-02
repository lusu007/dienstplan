#!/usr/bin/env bash
set -euo pipefail

serial="${ANDROID_SERIAL:?Select the test emulator with ANDROID_SERIAL}"
if [[ "$serial" != emulator-* ]]; then
  printf '16 KB smoke test failed (reason=not_an_emulator, serial=%s)\n' "$serial" >&2
  exit 1
fi
pagesize="$(adb -s "$serial" shell getconf PAGE_SIZE | tr -d '\r')"
if [[ "$pagesize" != 16384 ]]; then
  printf '16 KB smoke test failed (reason=incorrect_page_size, pageSize=%s)\n' "$pagesize" >&2
  exit 1
fi
sdk="$(adb -s "$serial" shell getprop ro.build.version.sdk | tr -d '\r')"
if ! [[ "$sdk" =~ ^[0-9]+$ ]] || (( sdk < 35 )); then
  printf '16 KB smoke test failed (reason=unsupported_sdk, sdk=%s)\n' "$sdk" >&2
  exit 1
fi
fallback=unavailable
# Android 15 is strict already; backcompat was introduced in Android 16.
if (( sdk >= 36 )); then
  adb -s "$serial" shell setprop bionic.linker.16kb.app_compat.enabled false
  adb -s "$serial" shell setprop pm.16kb.app_compat.disabled true
  if [[ "$(adb -s "$serial" shell getprop bionic.linker.16kb.app_compat.enabled | tr -d '\r')" != false \
     || "$(adb -s "$serial" shell getprop pm.16kb.app_compat.disabled | tr -d '\r')" != true ]]; then
    printf '16 KB smoke test failed (reason=compatibility_fallback_not_disabled, sdk=%s)\n' "$sdk" >&2
    exit 1
  fi
  fallback=disabled
fi
printf '16 KB emulator configured (serial=%s, pageSize=%s, sdk=%s, compatibilityFallback=%s)\n' "$serial" "$pagesize" "$sdk" "$fallback"
adb -s "$serial" root
adb -s "$serial" wait-for-device
if [[ "$(adb -s "$serial" shell id -u | tr -d '\r')" != 0 ]]; then
  printf '16 KB smoke test failed (reason=emulator_root_unavailable, serial=%s)\n' "$serial" >&2
  exit 1
fi
mkdir -p build/16kb-smoke
trap 'adb -s "$serial" logcat -d > build/16kb-smoke/logcat.txt' EXIT
adb -s "$serial" logcat -c
adb -s "$serial" install -r "${1:?Pass the release APK path}"
# Keep the unchanged production SDK configuration isolated from production Sentry.
# UID rules leave the separate Maestro driver and its ADB transport usable.
app_uid="$(adb -s "$serial" shell cmd package list packages -U io.scelus.dienstplan \
  | tr -d '\r' | awk '$1 == "package:io.scelus.dienstplan" {sub(/^uid:/, "", $2); print $2}')"
if ! [[ "$app_uid" =~ ^[0-9]+$ ]]; then
  printf '16 KB smoke test failed (reason=invalid_app_uid, package=io.scelus.dienstplan)\n' >&2
  exit 1
fi
for firewall in iptables ip6tables; do
  adb -s "$serial" shell "$firewall" -I OUTPUT 1 -m owner --uid-owner "$app_uid" -j REJECT
  adb -s "$serial" shell "$firewall" -C OUTPUT -m owner --uid-owner "$app_uid" -j REJECT
done
printf 'App network blocked (package=io.scelus.dienstplan, uid=%s, ipv4=blocked, ipv6=blocked)\n' "$app_uid"
maestro --device "$serial" test --format junit --output build/16kb-smoke/results.xml \
  --debug-output build/16kb-smoke/debug .github/maestro/android-16kb.yaml
adb -s "$serial" shell pidof io.scelus.dienstplan
adb -s "$serial" logcat -b crash -d > build/16kb-smoke/crash.txt
if grep -q 'io.scelus.dienstplan' build/16kb-smoke/crash.txt; then
  printf '16 KB smoke test failed (reason=application_crash, package=io.scelus.dienstplan)\n' >&2
  exit 1
fi
# Read a consistent native SQLite snapshot after the tested process has exited.
adb -s "$serial" shell am force-stop io.scelus.dienstplan
mkdir -p build/16kb-smoke/native-state
adb -s "$serial" pull /data/user/0/io.scelus.dienstplan/databases build/16kb-smoke/native-state/
python3 - <<'PY'
from pathlib import Path
import sqlite3

path = Path('build/16kb-smoke/native-state/databases/dienstplan.db').resolve()
with sqlite3.connect(path.as_uri() + '?mode=ro', uri=True) as db:
    theme = db.execute('SELECT theme_mode FROM settings LIMIT 1').fetchone()
if theme != ('dark',):
    raise SystemExit('Native theme verification failed (package=io.scelus.dienstplan, expected=dark)')
print('Native theme verification passed (package=io.scelus.dienstplan, persistedTheme=dark)')
PY
printf '16 KB smoke test passed (package=io.scelus.dienstplan, pageSize=%s)\n' "$pagesize"
