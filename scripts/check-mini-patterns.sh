#!/bin/bash
set -euo pipefail
puffpuff_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
puffpuff_tests="$(mktemp -d "${TMPDIR:-/tmp}/puffpuff-mini-pattern-check.XXXXXX")"
xcrun swiftc -O -D DEBUG -module-cache-path "$puffpuff_tests/modules" \
  "$puffpuff_root/puffpuff/Game/CoralPuzzle.swift" \
  "$puffpuff_root/puffpuff/Game/FirstReef.swift" \
  "$puffpuff_root/puffpuff/Game/ReefMiniChallenge.swift" \
  "$puffpuff_root/puffpuff/Game/ReefCove.swift" \
  "$puffpuff_root/puffpuff/Game/ReefSaveFile.swift" \
  "$puffpuff_root/puffpuff/Game/ReefStore.swift" \
  "$puffpuff_root/Tests/MiniPatterns.swift" -o "$puffpuff_tests/MiniPatterns"
cp "$puffpuff_root/puffpuff/Resources/BloomLevels.json" "$puffpuff_tests/BloomLevels.json"
cp "$puffpuff_root/Tests/LegacyMiniLevels.json" "$puffpuff_tests/LegacyMiniLevels.json"
"$puffpuff_tests/MiniPatterns" "$puffpuff_tests/fixtures"
printf 'Isolated mini-pattern checks retained in %s\n' "$puffpuff_tests"
