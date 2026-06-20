#!/bin/bash
################################################################################
#  step1_vcs_compile.sh
#  Step 1: Compile counter_2bit RTL and testbench with Synopsys VCS
#
#  Usage:
#    ./step1_vcs_compile.sh          # compile only (no VCD)
#    ./step1_vcs_compile.sh vcd      # compile with +define+dump_vcd
#    ./step1_vcs_compile.sh fsdb     # compile with +define+dump_fsdb (Verdi PLI)
################################################################################

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

RTL_FILE="${SCRIPT_DIR}/../exec0_verilog_95/counter_2bit.v"
TB_FILE="${SCRIPT_DIR}/../../tb_block_counter/tb_counter_2bit.v"
OUT_DIR="${SCRIPT_DIR}/out"
LOG_DIR="${OUT_DIR}/log"
SIMV="${OUT_DIR}/simv"

DUMP_MODE="${1:-none}"

mkdir -p "$LOG_DIR" "${SCRIPT_DIR}/dumpout"

if [[ ! -f "$RTL_FILE" ]]; then
    echo "ERROR: RTL not found: $RTL_FILE"
    exit 1
fi

if [[ ! -f "$TB_FILE" ]]; then
    echo "ERROR: Testbench not found: $TB_FILE"
    exit 1
fi

VCS_OPTS=(
    -full64
    +v2k
    -timescale=1ns/1ps
    -debug_access+all
    -o "$SIMV"
    -l "${LOG_DIR}/compile.log"
)

case "$DUMP_MODE" in
    vcd)
        VCS_OPTS+=(+define+dump_vcd)
        echo "==> Waveform: VCD enabled"
        ;;
    fsdb)
        if [[ -z "${VERDI_HOME:-}" ]]; then
            echo "ERROR: VERDI_HOME is not set (required for FSDB PLI)"
            exit 1
        fi
        VCS_OPTS+=(+define+dump_fsdb)
        VCS_OPTS+=(-P "${VERDI_HOME}/share/PLI/VCS/LINUX64/novas.tab")
        VCS_OPTS+=("${VERDI_HOME}/share/PLI/VCS/LINUX64/pli.a")
        echo "==> Waveform: FSDB enabled (Verdi PLI)"
        ;;
    none)
        echo "==> Waveform: disabled (use '$0 vcd' or '$0 fsdb')"
        ;;
    *)
        echo "ERROR: Unknown option '$DUMP_MODE' (use: vcd | fsdb | none)"
        exit 1
        ;;
esac

echo "========================================"
echo " Step 1: VCS compile"
echo " RTL : $RTL_FILE"
echo " TB  : $TB_FILE"
echo " SIMV: $SIMV"
echo "========================================"

vcs "${VCS_OPTS[@]}" "$RTL_FILE" "$TB_FILE"

echo "==> Compile complete. Run step2: ./step2_vcs_run.sh"
