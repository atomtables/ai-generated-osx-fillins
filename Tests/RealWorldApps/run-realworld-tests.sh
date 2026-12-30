#!/usr/bin/env bash
set -euo pipefail

# Runs real-world OS X 10.10 test apps either directly (baseline on 10.10) or
# through osxfillins-run (KernelEx verification on OS X 10.9 Mavericks).
#
# Usage:
#   ./run-realworld-tests.sh [--interactive] --direct <apps-dir>
#   ./run-realworld-tests.sh [--interactive] --via-osxfillins <osxfillins-run> <apps-dir> [shims-dir] [lib-dir]

INTERACTIVE=0
POSITIONAL=()
for arg in "$@"; do
    if [ "$arg" = "--interactive" ]; then
        INTERACTIVE=1
    else
        POSITIONAL+=("$arg")
    fi
done

MODE="${POSITIONAL[0]:-}"
if [ "$MODE" = "--direct" ]; then
    APPS_DIR="${POSITIONAL[1]:?missing apps-dir}"
    RUNNER=()
elif [ "$MODE" = "--via-osxfillins" ]; then
    OSXFILLINS_RUN="${POSITIONAL[1]:?missing osxfillins-run}"
    APPS_DIR="${POSITIONAL[2]:?missing apps-dir}"
    SHIMS_DIR="${POSITIONAL[3]:-./shims}"
    LIB_DIR="${POSITIONAL[4]:-./build/lib}"
    RUNNER=("$OSXFILLINS_RUN" --patch-min-os --shims-dir "$SHIMS_DIR" --lib-dir "$LIB_DIR")
else
    echo "Usage:" >&2
    echo "  $0 [--interactive] --direct <apps-dir>" >&2
    echo "  $0 [--interactive] --via-osxfillins <osxfillins-run> <apps-dir> [shims-dir] [lib-dir]" >&2
    exit 2
fi

PASS=0
FAIL=0

run_one() {
    local label="$1"
    shift
    local base_name="${label%.app}"
    local crash_dir="${HOME:-}/Library/Logs/DiagnosticReports"
    local marker=""
    if [ -d "$crash_dir" ]; then
        marker="$(mktemp /tmp/osxfillins_crash_marker.XXXXXX)"
    fi

    echo "=== Running $label ==="
    local rc=0
    if [ "${#RUNNER[@]}" -gt 0 ]; then
        "${RUNNER[@]}" "$@" || rc=$?
    else
        "$@" || rc=$?
    fi

    local new_crashes=""
    if [ -n "$marker" ]; then
        case "$label" in
            *.app) sleep 1 ;;
        esac
        new_crashes="$(find "$crash_dir" -maxdepth 1 -name "${base_name}*.crash" -newer "$marker" 2>/dev/null || true)"
        unlink "$marker" 2>/dev/null || true
    fi

    if [ "$rc" -ne 0 ]; then
        echo "[FAIL] $label (exit code $rc)"
        FAIL=$((FAIL + 1))
    elif [ -n "$new_crashes" ]; then
        echo "[FAIL] $label (crash report detected!)"
        local cf
        for cf in $new_crashes; do
            echo "  Crash report: $cf"
            grep -E "^(Path:|Exception Type:|  Library not loaded:|  Reason:|  Referenced from:)" "$cf" 2>/dev/null | sed 's/^/    /' || true
        done
        FAIL=$((FAIL + 1))
    else
        echo "[PASS] $label"
        PASS=$((PASS + 1))
    fi
}

run_gui_app() {
    local label="$1"
    local app_path="$2"
    if [ "$INTERACTIVE" -eq 1 ]; then
        echo "  [Interactive mode] Launching $label GUI (press Cmd+Q or Ctrl+C when done)..."
        run_one "$label" "$app_path"
    else
        run_one "$label" "$app_path" --self-test
    fi
}

[ -x "$APPS_DIR/YosemiteCLI" ] && run_one "YosemiteCLI" "$APPS_DIR/YosemiteCLI"
[ -x "$APPS_DIR/YosemiteFoundationCLI" ] && run_one "YosemiteFoundationCLI" "$APPS_DIR/YosemiteFoundationCLI"
[ -d "$APPS_DIR/YosemiteNotes.app" ] && run_gui_app "YosemiteNotes.app" "$APPS_DIR/YosemiteNotes.app"
[ -x "$APPS_DIR/YosemiteCppTool" ] && run_one "YosemiteCppTool" "$APPS_DIR/YosemiteCppTool"
[ -x "$APPS_DIR/YosemiteCppProbe" ] && run_one "YosemiteCppProbe" "$APPS_DIR/YosemiteCppProbe"
[ -x "$APPS_DIR/YosemiteSwiftRuntimeProbe" ] && run_one "YosemiteSwiftRuntimeProbe" "$APPS_DIR/YosemiteSwiftRuntimeProbe"
[ -x "$APPS_DIR/YosemiteSwiftCLI" ] && run_one "YosemiteSwiftCLI" "$APPS_DIR/YosemiteSwiftCLI"
[ -d "$APPS_DIR/YosemiteSwiftApp.app" ] && run_gui_app "YosemiteSwiftApp.app" "$APPS_DIR/YosemiteSwiftApp.app"

echo "Summary: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
