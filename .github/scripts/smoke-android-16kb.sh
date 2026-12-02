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
# Reject compatibility fallback instead of letting it mask a broken release.
adb -s "$serial" shell setprop bionic.linker.16kb.app_compat.enabled false
adb -s "$serial" shell setprop pm.16kb.app_compat.disabled true
printf '16 KB emulator configured (serial=%s, pageSize=%s, compatibilityFallback=disabled)\n' "$serial" "$pagesize"
mkdir -p build/16kb-smoke
trap 'adb -s "$serial" logcat -d > build/16kb-smoke/logcat.txt' EXIT
adb -s "$serial" logcat -c
adb -s "$serial" install -r "${1:?Pass the release APK path}"
maestro --device "$serial" test --format junit --output build/16kb-smoke/results.xml \
  --debug-output build/16kb-smoke/debug .github/maestro/android-16kb.yaml
adb -s "$serial" shell pidof io.scelus.dienstplan
adb -s "$serial" logcat -b crash -d > build/16kb-smoke/crash.txt
if grep -q 'io.scelus.dienstplan' build/16kb-smoke/crash.txt; then
  printf '16 KB smoke test failed (reason=application_crash, package=io.scelus.dienstplan)\n' >&2
  exit 1
fi
printf '16 KB smoke test passed (package=io.scelus.dienstplan, pageSize=%s)\n' "$pagesize"
