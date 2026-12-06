#!/usr/bin/env bash
set -uo pipefail

TARGET="${1:-AGENTS.md}"
PAT='^(I am done|I have finished)'

if [ ! -f "$TARGET" ]; then
  echo "UNKNOWN: $TARGET not found"
  exit 3
fi

grep -Eqi "$PAT" "$TARGET"
rc=$?
case "$rc" in
  0)
    echo "Closure prose found in $TARGET"
    exit 1
    ;;
  1)
    echo "Closure scan passed ($TARGET scanned)."
    exit 0
    ;;
  *)
    echo "UNKNOWN: grep failed with rc=$rc on $TARGET"
    exit 3
    ;;
esac
