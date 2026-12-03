#!/usr/bin/env bash
set -uo pipefail

if [[ "$#" -eq 0 ]]; then
  printf 'CI command rejected (reason=missing_command)\n' >&2
  exit 64
fi

retry_log="$(mktemp)" || exit 1
trap 'rm -f "$retry_log"' EXIT
for attempt in 1 2 3; do
  "$@" 2>&1 | tee "$retry_log"
  command_status=("${PIPESTATUS[@]}")
  status="${command_status[0]}"
  if [[ "${command_status[1]}" -ne 0 ]]; then
    if [[ "$status" -eq 0 ]]; then
      status="${command_status[1]}"
    fi
    exit "$status"
  fi
  if [[ "$status" -eq 0 ]]; then
    exit 0
  fi

  # Only retry a Maven Central dependency-resolution throttle. A failed test
  # must remain a failure even if its output also mentions a download error.
  if [[ "$attempt" -eq 3 ]] ||
    grep -Fq 'There were failing tests' "$retry_log" ||
    ! awk '
      /Could not (GET|HEAD) / {
        if (pending) other_failure = 1
        pending = 1
        central = /https:\/\/(repo\.maven\.apache\.org|repo1\.maven\.org)\/maven2\//
        next
      }
      pending && NF {
        if (central && /Received status code 429 from server/) throttled = 1
        else other_failure = 1
        pending = 0
      }
      END { exit !(throttled && !other_failure && !pending) }
    ' "$retry_log"; then
    exit "$status"
  fi

  retry_delay="$((attempt * 30))"
  printf '::warning::Maven dependency download throttled (status=429, attempt=%s, retryInSeconds=%s)\n' \
    "$attempt" "$retry_delay"
  sleep "$retry_delay"
done
