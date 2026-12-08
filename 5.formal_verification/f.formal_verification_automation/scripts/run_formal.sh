
#!/usr/bin/env bash

set -u

# Resolve project directories.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
AUTOMATION_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd -- "$AUTOMATION_DIR/../.." && pwd)"

PROJECT_DIR="$REPO_ROOT/5.formal_verification/e.assertions_and_properties"
REPORT_DIR="$AUTOMATION_DIR/reports"

mkdir -p "$REPORT_DIR"

run_formal() {
    local config="$1"
    local log_file="$2"

    echo "[INFO] Running $config..."

    if (cd "$PROJECT_DIR" && sby -f "$config") > "$log_file" 2>&1; then
        echo "PASS"
        return 0
    else
        echo "FAIL"
        return 1
    fi
}

echo "======================================"
echo " Formal Verification Automation"
echo "======================================"
echo "[INFO] Repository: $REPO_ROOT"

ASSERTIONS_RESULT="FAIL"
COVER_RESULT="FAIL"
OVERALL_RESULT="PASS"

run_formal "assertions.sby" "$REPORT_DIR/assertions.log" \
    && ASSERTIONS_RESULT="PASS" || OVERALL_RESULT="FAIL"

run_formal "assertions_cover.sby" "$REPORT_DIR/cover.log" \
    && COVER_RESULT="PASS" || OVERALL_RESULT="FAIL"

# Generate summary report.
{
    echo "Formal Verification Summary"
    echo "============================"
    echo "Assertions: $ASSERTIONS_RESULT"
    echo "Cover:      $COVER_RESULT"
    echo "Overall:    $OVERALL_RESULT"
    echo "Date:       $(date)"
} > "$REPORT_DIR/formal_status.txt"

echo
echo "========== RESULTS =========="
echo "Assertions: $ASSERTIONS_RESULT"
echo "Cover:      $COVER_RESULT"
echo "Overall:    $OVERALL_RESULT"
echo
echo "[INFO] Reports saved in: $REPORT_DIR"

if [[ "$OVERALL_RESULT" == "PASS" ]]; then
    exit 0
else
    exit 1
fi
