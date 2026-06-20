#!/bin/bash
################################################################################
#  step2_vcs_run.sh
#  Step 2: Run VCS simulation (simv) for counter_2bit testbench
#
#  Usage:
#    ./step2_vcs_run.sh
#
#  Prerequisites:
#    Run step1_vcs_compile.sh first
################################################################################

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

OUT_DIR="${SCRIPT_DIR}/out"
LOG_DIR="${OUT_DIR}/log"
SIMV="${OUT_DIR}/simv"

if [[ ! -x "$SIMV" ]]; then
    echo "ERROR: simv not found: $SIMV"
    echo "       Run step1 first: ./step1_vcs_compile.sh"
    exit 1
fi

mkdir -p "$LOG_DIR" "${SCRIPT_DIR}/dumpout"

echo "========================================"
echo " Step 2: VCS simulation run"
echo " SIMV: $SIMV"
echo " Log  : ${LOG_DIR}/sim.log"
echo "========================================"

"$SIMV" -l "${LOG_DIR}/sim.log"

echo "==> Simulation finished."
echo "    Log file : ${LOG_DIR}/sim.log"
if [[ -f "${SCRIPT_DIR}/dumpout/counter_2bit.vcd" ]]; then
    echo "    VCD file : ${SCRIPT_DIR}/dumpout/counter_2bit.vcd"
fi
if [[ -f "${SCRIPT_DIR}/dumpout/counter_2bit.fsdb" ]]; then
    echo "    FSDB file: ${SCRIPT_DIR}/dumpout/counter_2bit.fsdb"
fi
