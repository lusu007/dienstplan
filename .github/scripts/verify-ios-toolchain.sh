#!/usr/bin/env bash
set -euo pipefail

verify_version() {
  local tool="$1"
  local version="$2"
  local major

  if ! [[ "$version" =~ ^[0-9]+(\.[0-9]+)*$ ]]; then
    printf 'iOS toolchain verification failed (tool=%s, version=%s, reason=invalid_version)\n' "$tool" "$version" >&2
    exit 1
  fi

  major="${version%%.*}"
  if (( 10#$major < 27 )); then
    printf 'iOS toolchain verification failed (tool=%s, version=%s, minimumMajor=27)\n' "$tool" "$version" >&2
    exit 1
  fi
}

xcode_version="$(xcodebuild -version | awk '$1 == "Xcode" {print $2}')"
verify_version Xcode "$xcode_version"
sdk_version="$(xcrun --sdk iphoneos --show-sdk-version)"
verify_version iPhoneOSSDK "$sdk_version"
printf 'iOS toolchain verification succeeded (xcodeVersion=%s, sdkVersion=%s, minimumMajor=27)\n' "$xcode_version" "$sdk_version"
