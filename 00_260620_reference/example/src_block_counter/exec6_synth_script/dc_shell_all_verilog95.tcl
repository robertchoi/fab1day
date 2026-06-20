################################################################################
#  Title       : dc_shell_all_verilog95.tcl
#  Description : Batch Design Compiler synthesis for exec0_verilog_95/*.v
#                Reports: instance count, gate count (equiv. 2-input NAND), fmax
#  Usage       : export TSMC5N_LIB_ROOT=/path/to/tcbn05bwphvt_220a
#                dc_shell -64 -f dc_shell_all_verilog95.tcl | tee dc_all.log
################################################################################

################################################################################
# User configuration
################################################################################
set TSMC5N_LIB_ROOT   $env(TSMC5N_LIB_ROOT)
set TARGET_LIB_FILE   "${TSMC5N_LIB_ROOT}/db/tcbn05bwphvtbcwp_220a.db"
set EXTRA_LINK_LIBS   ""

set SCRIPT_DIR        [file dirname [info script]]
set RTL_DIR           "${SCRIPT_DIR}/../exec0_verilog_95"
set OUT_DIR           "${SCRIPT_DIR}/out_all"
set REPORT_DIR        "${OUT_DIR}/report"
set SUMMARY_CSV       "${OUT_DIR}/synthesis_summary.csv"

set CLK_PORT          "i_sys_clock"
if {[info exists env(DC_CLK_PERIOD_NS)] && [string length $env(DC_CLK_PERIOD_NS)] > 0} {
    set CLK_PERIOD_NS $env(DC_CLK_PERIOD_NS)
} else {
    set CLK_PERIOD_NS 1.0
}
set CLK_UNCERTAINTY   0.05
set INPUT_DELAY_NS    0.2
set OUTPUT_DELAY_NS   0.2

# {design_name {rtl_files...}}
# block_counter needs the full filelist; others use a single RTL file.
set DESIGN_LIST {
    counter_2bit     {counter_2bit.v}
    counter_3bit     {counter_3bit.v}
    counter_4bit     {counter_4bit.v}
    counter_8bit     {counter_8bit.v}
    counter_gray     {counter_gray.v}
    counter_onehot   {counter_onehot.v}
    counter_ring     {counter_ring.v}
    counter_updown   {counter_updown.v}
    sync_sig_gen     {sync_sig_gen.v}
    block_counter    {
        sync_sig_gen.v counter_2bit.v counter_3bit.v counter_4bit.v
        counter_8bit.v counter_gray.v counter_onehot.v counter_ring.v
        counter_updown.v block_counter.v
    }
}

################################################################################
# Helpers
################################################################################
proc apply_block_constraints {clk_port clk_period clk_uncertainty in_delay out_delay} {
    remove_clock -all
    remove_from_clock -all [all_inputs]

    create_clock -name $clk_port -period $clk_period [get_ports $clk_port]
    set_clock_uncertainty $clk_uncertainty [get_clocks $clk_port]

    if {[sizeof_collection [get_ports i_sys_reset_n -quiet]] > 0} {
        set_reset -type low [get_ports i_sys_reset_n]
    }

    set input_ports [remove_from_collection [all_inputs] \
        [get_ports "$clk_port i_sys_reset_n"]]
    set output_ports [all_outputs]

    if {[sizeof_collection $input_ports] > 0} {
        set_input_delay  -clock $clk_port -max $in_delay $input_ports
        set_input_delay  -clock $clk_port -min 0.0            $input_ports
    }
    if {[sizeof_collection $output_ports] > 0} {
        set_output_delay -clock $clk_port -max $out_delay $output_ports
        set_output_delay -clock $clk_port -min 0.0            $output_ports
    }

    set_fix_multiple_port_nets -all -buffer_constants [current_design]
}

proc find_nand2_area {} {
    set nand2 ""
    foreach pattern {*/ND2* */NAND2* */AN2* */INV*} {
        set cells [get_lib_cells -quiet $pattern]
        if {[sizeof_collection $cells] > 0} {
            set nand2 [get_object_name [index $cells 0]]
            break
        }
    }
    if {$nand2 eq ""} {
        return 0.0
    }
    return [get_attribute [get_lib_cells $nand2] area]
}

proc collect_synth_metrics {design_name clk_port target_period_ns nand2_area} {
    update_timing -full

    set leaf_cells [get_cells -hierarchical * -filter "is_hierarchical==false"]
    set inst_count [sizeof_collection $leaf_cells]

    set total_area 0.0
    foreach_in_collection cell $leaf_cells {
        set a [get_attribute $cell area]
        if {$a != ""} {
            set total_area [expr {$total_area + $a}]
        }
    }

    if {$nand2_area > 0.0} {
        set gate_count [expr {int(round($total_area / $nand2_area))}]
    } else {
        set gate_count $inst_count
    }

    set slack ""
    if {[sizeof_collection [get_clocks $clk_port -quiet]] > 0} {
        set paths [get_timing_paths -max_paths 1 -nworst 1]
        if {[sizeof_collection $paths] > 0} {
            set slack [get_attribute [index $paths 0] slack]
        }
    }
    if {$slack eq ""} {
        set slack 0.0
    }

    set cp_delay_ns [expr {$target_period_ns - $slack}]
    if {$cp_delay_ns <= 0.0} {
        set fmax_mhz "N/A"
    } else {
        set fmax_mhz [format "%.2f" [expr {1000.0 / $cp_delay_ns}]]
    }

    set slack_str [format "%.4f" $slack]
    set area_str  [format "%.6f" $total_area]

    return [list $design_name $inst_count $gate_count $area_str $slack_str $fmax_mhz]
}

proc synth_one_design {design_name rtl_files rtl_dir report_dir clk_port \
                       clk_period clk_uncertainty in_delay out_delay nand2_area} {

    echo ""
    echo "============================================================"
    echo "==> Synthesizing: $design_name"
    echo "============================================================"

    remove_design -all
    define_design_lib WORK -path ./WORK_${design_name}

    set rtl_paths {}
    foreach f $rtl_files {
        lappend rtl_paths [file normalize "${rtl_dir}/${f}"]
    }

    foreach p $rtl_paths {
        if {![file exists $p]} {
            echo "ERROR: RTL not found: $p"
            return {}
        }
    }

    analyze -format verilog $rtl_paths
    elaborate $design_name
    current_design $design_name
    link
    uniquify

    apply_block_constraints $clk_port $clk_period $clk_uncertainty $in_delay $out_delay

    compile_ultra -gate_clock -no_autoungroup

    file mkdir $report_dir
    report_area   -hierarchy > ${report_dir}/${design_name}.area.rpt
    report_timing -max_paths 10 > ${report_dir}/${design_name}.timing.rpt
    report_qor      > ${report_dir}/${design_name}.qor.rpt
    report_reference -hierarchy > ${report_dir}/${design_name}.reference.rpt

    return [collect_synth_metrics $design_name $clk_port $clk_period $nand2_area]
}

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

file mkdir $OUT_DIR
file mkdir $REPORT_DIR

set_app_var search_path       [list $TSMC5N_LIB_ROOT $SCRIPT_DIR]
set_app_var target_library    $TARGET_LIB_FILE
set_app_var link_library      [concat "*" $TARGET_LIB_FILE $EXTRA_LINK_LIBS]
set_app_var symbol_library    ""
set_app_var hdlin_keep_unconnected false
set_app_var verilogout_no_tri   true
set_app_var alib_library_analysis_path ${OUT_DIR}/alib

set NAND2_AREA [find_nand2_area]
if {$NAND2_AREA > 0.0} {
    echo "INFO: Using NAND2 reference area = $NAND2_AREA for equivalent gate count"
} else {
    echo "WARN: NAND2 reference cell not found; gate_count falls back to instance count"
}

################################################################################
# Batch synthesis
################################################################################
set summary_rows {}

foreach {design_name rtl_files} $DESIGN_LIST {
    set row [synth_one_design $design_name $rtl_files $RTL_DIR $REPORT_DIR \
        $CLK_PORT $CLK_PERIOD_NS $CLK_UNCERTAINTY $INPUT_DELAY_NS $OUTPUT_DELAY_NS \
        $NAND2_AREA]
    if {[llength $row] > 0} {
        lappend summary_rows $row
    }
}

################################################################################
# Summary table
################################################################################
set csv_fp [open $SUMMARY_CSV w]
puts $csv_fp "design,instance_count,gate_count_equiv_nand2,total_area_um2,slack_ns,fmax_mhz_target_${CLK_PERIOD_NS}ns"

echo ""
echo "================================================================================"
echo " Synthesis Summary (target clock = ${CLK_PERIOD_NS} ns)"
echo " gate_count = total_area / NAND2_area (approx. 2-input NAND equivalent gates)"
echo " fmax_mhz   = 1000 / (target_period - WNS)"
echo "================================================================================"
echo [format "%-18s %12s %12s %14s %10s %12s" \
    "Design" "Instances" "GateCount" "Area(um2)" "Slack(ns)" "Fmax(MHz)"]
echo "--------------------------------------------------------------------------------"

foreach row $summary_rows {
    foreach {d inst gates area slack fmax} $row { break }
    puts $csv_fp "$d,$inst,$gates,$area,$slack,$fmax"
    echo [format "%-18s %12s %12s %14s %10s %12s" \
        $d $inst $gates $area $slack $fmax]
}

echo "================================================================================"
close $csv_fp

echo ""
echo "Summary CSV : $SUMMARY_CSV"
echo "Detail reports: $REPORT_DIR/"
echo "Done."

exit
