#!/usr/bin/env bash
################################################################################
#  run_dc_all.sh
#  Run batch Design Compiler synthesis for exec0_verilog_95 and print summary.
#
#  Prerequisites:
#    - Synopsys Design Compiler (dc_shell) in PATH
#    - TSMC5N_LIB_ROOT pointing to N5 standard-cell library root
#
#  Usage:
#    export TSMC5N_LIB_ROOT=/tools/TSMC/N5/tcbn05bwphvt_220a
#    ./run_dc_all.sh
#    ./run_dc_all.sh 0.5          # optional: target clock period in ns
################################################################################

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLK_PERIOD="${1:-1.0}"
LOG_FILE="${SCRIPT_DIR}/out_all/dc_all.log"

if [[ -z "${TSMC5N_LIB_ROOT:-}" ]]; then
  echo "ERROR: TSMC5N_LIB_ROOT is not set."
  echo "Example: export TSMC5N_LIB_ROOT=/tools/TSMC/N5/tcbn05bwphvt_220a"
  exit 1
fi

if ! command -v dc_shell >/dev/null 2>&1; then
  echo "ERROR: dc_shell not found in PATH."
  exit 1
fi

mkdir -p "${SCRIPT_DIR}/out_all"

echo "==> Running Design Compiler (target period = ${CLK_PERIOD} ns)"
export DC_CLK_PERIOD_NS="${CLK_PERIOD}"
dc_shell -64 -f "${SCRIPT_DIR}/dc_shell_all_verilog95.tcl" | tee "${LOG_FILE}"

echo ""
echo "==> Summary CSV:"
cat "${SCRIPT_DIR}/out_all/synthesis_summary.csv"
