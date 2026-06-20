################################################################################
#  Title       : dc_shell_counter_2bit.tcl
#  Description : Simple Design Compiler synthesis script for counter_2bit
#                Target: TSMC 5nm (N5) standard-cell library
#  Usage       : dc_shell -f dc_shell_counter_2bit.tcl
#                  or: source dc_shell_counter_2bit.tcl
################################################################################

################################################################################
# User configuration - update library paths for your TSMC 5nm installation
################################################################################
# TSMC 5nm (N5) library root directory
# Example: /tools/TSMC/N5/tcbn05bwphvt_220a
set TSMC5N_LIB_ROOT   $env(TSMC5N_LIB_ROOT)

# Target standard-cell library (.db)
# Typical N5 HVT library naming; adjust to your PDK release
set TARGET_LIB_FILE   "${TSMC5N_LIB_ROOT}/db/tcbn05bwphvtbcwp_220a.db"

# Optional additional link libraries (e.g. SRAM, IO)
set EXTRA_LINK_LIBS   ""

# Design and file paths
set DESIGN_NAME       "counter_2bit"
set SCRIPT_DIR        [file dirname [info script]]
set RTL_FILE          "${SCRIPT_DIR}/../exec0_verilog_95/counter_2bit.v"
set OUT_DIR           "${SCRIPT_DIR}/out"
set REPORT_DIR        "${OUT_DIR}/report"

# Timing constraints
set CLK_PORT          "i_sys_clock"
set CLK_PERIOD_NS     1.0          ;# 1000 MHz target (adjust as needed)
set CLK_UNCERTAINTY   0.05         ;# ns
set INPUT_DELAY_NS    0.2          ;# ns
set OUTPUT_DELAY_NS   0.2          ;# ns

################################################################################
# Environment setup
################################################################################
if {![info exists TSMC5N_LIB_ROOT] || [string length $TSMC5N_LIB_ROOT] == 0} {
    echo "ERROR: Set TSMC5N_LIB_ROOT to your TSMC 5nm library root path."
    exit 1
}

if {![file exists $TARGET_LIB_FILE]} {
    echo "ERROR: Target library not found: $TARGET_LIB_FILE"
    exit 1
}

if {![file exists $RTL_FILE]} {
    echo "ERROR: RTL file not found: $RTL_FILE"
    exit 1
}

file mkdir $OUT_DIR
file mkdir $REPORT_DIR

set_app_var search_path       [list $TSMC5N_LIB_ROOT $SCRIPT_DIR]
set_app_var target_library    $TARGET_LIB_FILE
set_app_var link_library      [concat "*" $TARGET_LIB_FILE $EXTRA_LINK_LIBS]
set_app_var symbol_library    ""
set_app_var hdlin_keep_unconnected false
set_app_var verilogout_no_tri   true

define_design_lib WORK -path ${OUT_DIR}/WORK
set_app_var alib_library_analysis_path ${OUT_DIR}/alib

################################################################################
# Read design
################################################################################
echo "==> Reading RTL: $RTL_FILE"
analyze -format verilog $RTL_FILE
elaborate $DESIGN_NAME
current_design $DESIGN_NAME
link
check_design > ${REPORT_DIR}/${DESIGN_NAME}.check_design.rpt

################################################################################
# Constraints
################################################################################
echo "==> Applying constraints"

# Clock definition
create_clock -name ${CLK_PORT} -period $CLK_PERIOD_NS [get_ports $CLK_PORT]
set_clock_uncertainty $CLK_UNCERTAINTY [get_clocks ${CLK_PORT}]

# Async active-low reset (do not synthesize as synchronous reset)
set_reset -type low [get_ports i_sys_reset_n]

# Input / output delays (excluding clock and reset)
set INPUT_PORTS [remove_from_collection [all_inputs] [get_ports "$CLK_PORT i_sys_reset_n"]]
set OUTPUT_PORTS [all_outputs]

set_input_delay  -clock ${CLK_PORT} -max $INPUT_DELAY_NS $INPUT_PORTS
set_input_delay  -clock ${CLK_PORT} -min 0.0            $INPUT_PORTS
set_output_delay -clock ${CLK_PORT} -max $OUTPUT_DELAY_NS $OUTPUT_PORTS
set_output_delay -clock ${CLK_PORT} -min 0.0            $OUTPUT_PORTS

# Prevent optimization across I/O boundaries during block-level synthesis
set_fix_multiple_port_nets -all -buffer_constants [get_designs $DESIGN_NAME]

################################################################################
# Synthesis
################################################################################
echo "==> Compiling design: $DESIGN_NAME"
compile_ultra -gate_clock -no_autoungroup

################################################################################
# Reports
################################################################################
echo "==> Writing reports"
report_area   -hierarchy > ${REPORT_DIR}/${DESIGN_NAME}.area.rpt
report_power  -hierarchy > ${REPORT_DIR}/${DESIGN_NAME}.power.rpt
report_timing -max_paths 20 > ${REPORT_DIR}/${DESIGN_NAME}.timing.rpt
report_qor    > ${REPORT_DIR}/${DESIGN_NAME}.qor.rpt

################################################################################
# Output files
################################################################################
echo "==> Writing output netlist and constraints"
write -format verilog -hierarchy -output ${OUT_DIR}/${DESIGN_NAME}.syn.v
write -format ddc     -hierarchy -output ${OUT_DIR}/${DESIGN_NAME}.ddc
write_sdc ${OUT_DIR}/${DESIGN_NAME}.sdc

echo "==> Synthesis complete for $DESIGN_NAME"
echo "    Netlist : ${OUT_DIR}/${DESIGN_NAME}.syn.v"
echo "    SDC     : ${OUT_DIR}/${DESIGN_NAME}.sdc"
echo "    Reports : ${REPORT_DIR}/"

exit
