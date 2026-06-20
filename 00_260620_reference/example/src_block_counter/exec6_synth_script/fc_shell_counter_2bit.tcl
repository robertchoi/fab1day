################################################################################
#  Title       : fc_shell_counter_2bit.tcl
#  Description : Fusion Compiler synthesis script for counter_2bit
#                Target: TSMC 5nm (N5) standard-cell library
#  Usage       : fc_shell -f fc_shell_counter_2bit.tcl
#                  or: source fc_shell_counter_2bit.tcl
#
#  Flow        : create_lib -> read_verilog -> constraints -> init_design
#                -> compile_fusion (default: -to initial_map for block synthesis)
################################################################################

################################################################################
# User configuration - update library paths for your TSMC 5nm installation
################################################################################
# TSMC 5nm (N5) library root directory
# Example: /tools/TSMC/N5/tcbn05bwphvt_220a
set TSMC5N_LIB_ROOT   $env(TSMC5N_LIB_ROOT)

# Logical library (.db)
set TARGET_LIB_FILE   "${TSMC5N_LIB_ROOT}/db/tcbn05bwphvtbcwp_220a.db"

# Physical technology LEF (required for Fusion Compiler init_design)
# Example naming; adjust to your PDK release
set TECH_LEF_FILE     "${TSMC5N_LIB_ROOT}/lef/tcbn05bwphvtbcwp_220a.lef"

# Optional additional reference libraries
set EXTRA_LINK_LIBS   ""
set EXTRA_LEF_FILES   ""

# Design and file paths
set DESIGN_NAME       "counter_2bit"
set SCRIPT_DIR        [file dirname [info script]]
set RTL_FILE          "${SCRIPT_DIR}/../exec0_verilog_95/counter_2bit.v"
set OUT_DIR           "${SCRIPT_DIR}/out_fc"
set REPORT_DIR        "${OUT_DIR}/report"
set NDM_LIB_DIR       "${OUT_DIR}/ndm"
set NDM_LIB_NAME      "counter_2bit_lib"

# Fusion Compiler compile stage
#   initial_map  : RTL synthesis / technology mapping (block-level default)
#   logic_opto   : logic optimization without placement
#   final_opto   : full RTL-to-GDSII flow (requires floorplan for real designs)
set FC_COMPILE_TO     "initial_map"

# Timing constraints
set CLK_PORT          "i_sys_clock"
set CLK_PERIOD_NS     1.0          ;# 1000 MHz target (adjust as needed)
set CLK_UNCERTAINTY   0.05         ;# ns
set INPUT_DELAY_NS    0.2          ;# ns
set OUTPUT_DELAY_NS   0.2          ;# ns

################################################################################
# Helper: build reference library list
################################################################################
proc build_ref_libs {target_lib extra_libs} {
    set libs [list $target_lib]
    foreach lib $extra_libs {
        if {[string length $lib] > 0} {
            lappend libs $lib
        }
    }
    return $libs
}

################################################################################
# Environment checks
################################################################################
if {![info exists TSMC5N_LIB_ROOT] || [string length $TSMC5N_LIB_ROOT] == 0} {
    echo "ERROR: Set TSMC5N_LIB_ROOT to your TSMC 5nm library root path."
    exit 1
}

if {![file exists $TARGET_LIB_FILE]} {
    echo "ERROR: Target library not found: $TARGET_LIB_FILE"
    exit 1
}

if {![file exists $TECH_LEF_FILE]} {
    echo "ERROR: Technology LEF not found: $TECH_LEF_FILE"
    exit 1
}

if {![file exists $RTL_FILE]} {
    echo "ERROR: RTL file not found: $RTL_FILE"
    exit 1
}

file mkdir $OUT_DIR
file mkdir $REPORT_DIR
file mkdir $NDM_LIB_DIR

set REF_LIBS [build_ref_libs $TARGET_LIB_FILE $EXTRA_LINK_LIBS]

################################################################################
# Fusion Compiler application options
################################################################################
set_app_options -name time.enable_sps_arc_true_delay_annotation -value true
set_app_options -name compile.flow.enable_ccd                -value false
set_app_options -name compile.enable_auto_ungroup              -value false

set_app_var search_path            [list $TSMC5N_LIB_ROOT $SCRIPT_DIR]
set_app_var hdlin_keep_unconnected   false
set_app_var verilogout_no_tri        true
set_app_var alib_library_analysis_path ${OUT_DIR}/alib

################################################################################
# Create / open NDM library
################################################################################
echo "==> Creating NDM library: $NDM_LIB_NAME"
echo "    Technology LEF : $TECH_LEF_FILE"
echo "    Reference libs : $REF_LIBS"

if {[file exists ${NDM_LIB_DIR}/${NDM_LIB_NAME}]} {
    echo "==> Removing existing NDM library"
    remove_lib -directory ${NDM_LIB_DIR}/${NDM_LIB_NAME}
}

create_lib ${NDM_LIB_NAME} \
    -directory $NDM_LIB_DIR \
    -technology $TECH_LEF_FILE \
    -ref_libs $REF_LIBS

open_lib ${NDM_LIB_NAME}

if {[string length $EXTRA_LEF_FILES] > 0} {
    echo "==> Reading additional LEF files"
    read_lef $EXTRA_LEF_FILES
}

################################################################################
# Read design
################################################################################
echo "==> Reading RTL: $RTL_FILE"
read_verilog $RTL_FILE
current_design $DESIGN_NAME
link
check_design > ${REPORT_DIR}/${DESIGN_NAME}.check_design.rpt

################################################################################
# Constraints
################################################################################
echo "==> Applying constraints"

create_clock -name ${CLK_PORT} -period $CLK_PERIOD_NS [get_ports $CLK_PORT]
set_clock_uncertainty $CLK_UNCERTAINTY [get_clocks ${CLK_PORT}]

set_reset -type low [get_ports i_sys_reset_n]

set INPUT_PORTS  [remove_from_collection [all_inputs] [get_ports "$CLK_PORT i_sys_reset_n"]]
set OUTPUT_PORTS [all_outputs]

set_input_delay  -clock ${CLK_PORT} -max $INPUT_DELAY_NS $INPUT_PORTS
set_input_delay  -clock ${CLK_PORT} -min 0.0            $INPUT_PORTS
set_output_delay -clock ${CLK_PORT} -max $OUTPUT_DELAY_NS $OUTPUT_PORTS
set_output_delay -clock ${CLK_PORT} -min 0.0            $OUTPUT_PORTS

set_fix_multiple_port_nets -all -buffer_constants [get_designs $DESIGN_NAME]

################################################################################
# Initialize design and run Fusion Compiler synthesis
################################################################################
echo "==> Initializing design (init_design -setup)"
init_design -setup

echo "==> Running compile_fusion -to $FC_COMPILE_TO"
compile_fusion -to $FC_COMPILE_TO

################################################################################
# Reports
################################################################################
echo "==> Writing reports"
report_area   -hierarchy > ${REPORT_DIR}/${DESIGN_NAME}.area.rpt
report_power  -hierarchy > ${REPORT_DIR}/${DESIGN_NAME}.power.rpt
report_timing -max_paths 20 > ${REPORT_DIR}/${DESIGN_NAME}.timing.rpt
report_qor      > ${REPORT_DIR}/${DESIGN_NAME}.qor.rpt
report_clock_gating > ${REPORT_DIR}/${DESIGN_NAME}.clock_gating.rpt

################################################################################
# Output files
################################################################################
echo "==> Writing output netlist and constraints"
write_verilog -hierarchy -output ${OUT_DIR}/${DESIGN_NAME}.syn.v
write_sdc     -output ${OUT_DIR}/${DESIGN_NAME}.sdc

if {$FC_COMPILE_TO eq "initial_place" || $FC_COMPILE_TO eq "final_opto"} {
    write_def -output ${OUT_DIR}/${DESIGN_NAME}.def
    echo "    DEF     : ${OUT_DIR}/${DESIGN_NAME}.def"
}

save_lib -all

echo "==> Fusion Compiler synthesis complete for $DESIGN_NAME"
echo "    NDM lib : ${NDM_LIB_DIR}/${NDM_LIB_NAME}"
echo "    Netlist : ${OUT_DIR}/${DESIGN_NAME}.syn.v"
echo "    SDC     : ${OUT_DIR}/${DESIGN_NAME}.sdc"
echo "    Reports : ${REPORT_DIR}/"

exit
