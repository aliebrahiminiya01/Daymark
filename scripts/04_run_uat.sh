#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SECTION="${1:-all}"
cd "$ROOT"
python3 tools/uat_runner.py "$SECTION" --root "$ROOT"
