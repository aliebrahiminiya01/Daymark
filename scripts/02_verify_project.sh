#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

STAMP="$(date +%Y%m%d-%H%M%S)"
OUT_DIR="$ROOT/artifacts/verification"
REPORT="$OUT_DIR/AUTOMATED_VERIFICATION_$STAMP.md"
LOG="$OUT_DIR/AUTOMATED_VERIFICATION_$STAMP.log"
mkdir -p "$OUT_DIR"

select_python() {
  if [[ -n "${PYTHON:-}" ]]; then
    command -v "$PYTHON" >/dev/null 2>&1 || {
      echo "Python interpreter not found: $PYTHON" >&2
      exit 1
    }
    command -v "$PYTHON"
    return
  fi

  # Python 3.11 is the project target. Fall back to the available Python 3.
  if command -v python3.11 >/dev/null 2>&1; then
    command -v python3.11
  elif command -v python3 >/dev/null 2>&1; then
    command -v python3
  else
    echo "Python 3 was not found." >&2
    exit 1
  fi
}

BASE_PYTHON="$(select_python)"
BASE_VERSION="$("$BASE_PYTHON" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"
VENV="$ROOT/.venv-quality"
VENV_VERSION_FILE="$VENV/.base-python-version"

# Recreate the QA environment only when its Python major/minor does not match
# the selected interpreter.
if [[ -x "$VENV/bin/python" ]]; then
  CURRENT_VENV_VERSION="$("$VENV/bin/python" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"
else
  CURRENT_VENV_VERSION=""
fi

if [[ ! -x "$VENV/bin/python" || "$CURRENT_VENV_VERSION" != "$BASE_VERSION" ]]; then
  rm -rf "$VENV"
  "$BASE_PYTHON" -m venv "$VENV"
  printf '%s\n' "$BASE_VERSION" > "$VENV_VERSION_FILE"
fi

# shellcheck disable=SC1091
source "$VENV/bin/activate"

{
  echo "== Environment =="
  python --version
  uname -a

  if [[ "$BASE_VERSION" != "3.11" ]]; then
    echo
    echo "WARNING: Python 3.11 is the project target; verification is running with Python $BASE_VERSION."
    echo "This is acceptable for local QA, but CI also verifies Python 3.11."
  fi

  echo
  echo "== Dependencies =="
  python -m pip install --disable-pip-version-check --upgrade pip
  python -m pip install --disable-pip-version-check -r requirements.txt -r requirements-dev.txt

  echo
  echo "== Compile =="
  python -m compileall -q main.py daymark tests tools
  echo "PASS: compileall"

  echo
  echo "== Repository quality =="
  python tools/quality_check.py

  echo
  echo "== Ruff critical checks =="
  python -m ruff check main.py daymark tests tools

  echo
  echo "== Tests =="
  python -m pytest -q

  echo
  echo "== Coverage =="
  python -m coverage erase
  python -m coverage run -m pytest -q
  python -m coverage report -m

  echo
  echo "== Bandit =="
  python -m bandit -q -r daymark main.py -ll || true

  echo
  echo "== Dependency audit =="
  python -m pip_audit -r requirements.txt || true
} 2>&1 | tee "$LOG"

COMMIT="$(git rev-parse --short HEAD 2>/dev/null || echo 'not-a-git-repository')"
TEST_LINE="$(grep -E '[0-9]+ passed' "$LOG" | tail -n 1 || true)"
COVERAGE_LINE="$(grep -E '^TOTAL' "$LOG" | tail -n 1 || true)"

cat > "$REPORT" <<EOF
# Daymark Automated Verification Report

- Run at: $(date -Iseconds)
- Commit: $COMMIT
- Python: $(python --version 2>&1)
- Tests: ${TEST_LINE:-see the log file}
- Coverage: ${COVERAGE_LINE:-see the log file}
- Log file: $(basename "$LOG")

## Result

All blocking steps (compile, repository quality check, Ruff, pytest and coverage) passed. Bandit and the dependency audit were also run; their full output is in the log file.
EOF

echo
echo "Verification completed."
echo "Report: $REPORT"
echo "Log:    $LOG"
