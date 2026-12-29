#!/usr/bin/env bash
set -euo pipefail

# Runs real-world OS X 10.10 test apps either directly (baseline on 10.10) or
# through osxfillins-run (KernelEx verification on OS X 10.9 Mavericks).
#
# Usage:
#   ./run-realworld-tests.sh --direct <apps-dir>
#   ./run-realworld-tests.sh --via-osxfillins <osxfillins-run> <apps-dir> [shims-dir] [lib-dir]

MODE="${1:-}"
if [ "$MODE" = "--direct" ]; then
    APPS_DIR="${2:?missing apps-dir}"
    RUNNER=()
elif [ "$MODE" = "--via-osxfillins" ]; then
    OSXFILLINS_RUN="${2:?missing osxfillins-run}"
    APPS_DIR="${3:?missing apps-dir}"
    SHIMS_DIR="${4:-./shims}"
    LIB_DIR="${5:-./build/lib}"
    RUNNER=("$OSXFILLINS_RUN" --patch-min-os --shims-dir "$SHIMS_DIR" --lib-dir "$LIB_DIR")
else
    echo "Usage:" >&2
    echo "  $0 --direct <apps-dir>" >&2
    echo "  $0 --via-osxfillins <osxfillins-run> <apps-dir> [shims-dir] [lib-dir]" >&2
    exit 2
fi

PASS=0
FAIL=0

run_one() {
    local label="$1"
    shift
    echo "=== Running $label ==="
    if [ "${#RUNNER[@]}" -gt 0 ]; then
        if "${RUNNER[@]}" "$@"; then
            echo "[PASS] $label"
            PASS=$((PASS + 1))
        else
            echo "[FAIL] $label"
            FAIL=$((FAIL + 1))
        fi
    else
        if "$@"; then
            echo "[PASS] $label"
            PASS=$((PASS + 1))
        else
            echo "[FAIL] $label"
            FAIL=$((FAIL + 1))
        fi
    fi
}

[ -x "$APPS_DIR/YosemiteCLI" ] && run_one "YosemiteCLI" "$APPS_DIR/YosemiteCLI"
[ -x "$APPS_DIR/YosemiteFoundationCLI" ] && run_one "YosemiteFoundationCLI" "$APPS_DIR/YosemiteFoundationCLI"
[ -d "$APPS_DIR/YosemiteNotes.app" ] && run_one "YosemiteNotes.app" "$APPS_DIR/YosemiteNotes.app" --self-test
[ -x "$APPS_DIR/YosemiteCppTool" ] && run_one "YosemiteCppTool" "$APPS_DIR/YosemiteCppTool"
[ -x "$APPS_DIR/YosemiteSwiftCLI" ] && run_one "YosemiteSwiftCLI" "$APPS_DIR/YosemiteSwiftCLI"
[ -d "$APPS_DIR/YosemiteSwiftApp.app" ] && run_one "YosemiteSwiftApp.app" "$APPS_DIR/YosemiteSwiftApp.app" --self-test

echo "Summary: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
