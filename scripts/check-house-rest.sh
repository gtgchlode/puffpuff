#!/bin/bash
set -euo pipefail
puffpuff_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
puffpuff_checks="$(mktemp -d "${TMPDIR:-/tmp}/puffpuff-house-rest.XXXXXX")"
xcrun swiftc -module-cache-path "$puffpuff_checks/modules" \
  "$puffpuff_root/puffpuff/Art/ReefGuestSwim.swift" \
  "$puffpuff_root/Tests/HouseRest.swift" -o "$puffpuff_checks/HouseRest"
"$puffpuff_checks/HouseRest"
