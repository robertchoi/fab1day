////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : tb_counter_2bit
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : Testbench for counter_2bit module verification
//                Features:
//                - Reset and enable-controlled 2-bit counter test
//                - o_div_cnt (OR reduction) output observation
//                - VCD / FSDB waveform dump tasks
//                - Simulation stops at 1000ns
//  History     :
//      - <2026.06.16> Initial version
//
////////////////////////////////////////////////////////////////////////////////

//`timescale 1ns/10ps

////////////////////////////////////////////////////////////
`define CNT_8    8
`define CNT_4    4
`define CNT_3    3
`define CNT_2    2
////////////////////////////////////////////////////////////

module tb_counter_2bit();

//----------------------------------------------------------
// Testbench signals
//----------------------------------------------------------
reg    sys_clock;
reg    sys_reset_n;
reg    TM;
reg    enable;

wire   div_cnt_out;

//----------------------------------------------------------
// DUT instance
//----------------------------------------------------------
counter_2bit u_counter_2bit (
  .i_sys_clock      (sys_clock),
  .i_sys_reset_n    (sys_reset_n),
  .i_TM             (TM),
  .i_en             (enable),
  .o_div_cnt        (div_cnt_out)
);

//----------------------------------------------------------
// Clock generation (100MHz, period = 10ns)
//----------------------------------------------------------
always #5 sys_clock = ~sys_clock;

//----------------------------------------------------------
// Task: VCD waveform dump
//  dump_level : 0 = full hierarchy, 1 = one level below top
//----------------------------------------------------------
task dump_vcd;
  input integer dump_level;
  begin
    $dumpfile("./dumpout/counter_2bit.vcd");
    $dumpvars(dump_level, tb_counter_2bit);
    $display("[%0t] VCD dump started: ./dumpout/counter_2bit.vcd", $time);
  end
endtask

//----------------------------------------------------------
// Task: FSDB waveform dump (requires Verdi/Novas PLI)
//  dump_level : 0 = full hierarchy, 1 = one level below top
//----------------------------------------------------------
task dump_fsdb;
  input integer dump_level;
  begin
    $fsdbDumpfile("./dumpout/counter_2bit.fsdb");
    $fsdbDumpvars(dump_level, tb_counter_2bit);
    $fsdbDumpMDA();
    $display("[%0t] FSDB dump started: ./dumpout/counter_2bit.fsdb", $time);
  end
endtask

//----------------------------------------------------------
// Waveform dump control
//----------------------------------------------------------
initial begin
`ifdef dump_vcd
  dump_vcd(0);
`endif
end

initial begin
`ifdef dump_fsdb
  dump_fsdb(0);
`endif
end

//----------------------------------------------------------
// Test stimulus
//----------------------------------------------------------
initial begin
  // Initialize inputs
  sys_reset_n = 1'b1;
  sys_clock   = 1'b0;
  TM          = 1'b0;
  enable      = 1'b0;

  $display("========================================");
  $display(" counter_2bit testbench started");
  $display("========================================");

  // Active-low reset pulse
  #100 sys_reset_n = 1'b0;
  #100 sys_reset_n = 1'b1;

  // Enable counter after reset release
  #50  enable = 1'b1;

  // Disable counter mid-simulation to verify hold behavior
  #300 enable = 1'b0;

  // Re-enable counter
  #200 enable = 1'b1;

  // Second reset during operation
  #200 sys_reset_n = 1'b0;
  #50  sys_reset_n = 1'b1;
end

//----------------------------------------------------------
// Monitor key signals
//----------------------------------------------------------
initial begin
  $display("Simulation started...");
  $monitor("[%0t] reset_n=%b enable=%b div_cnt=%0d o_div_cnt=%b",
           $time, sys_reset_n, enable,
           u_counter_2bit.div_cnt, div_cnt_out);
end

//----------------------------------------------------------
// Stop simulation at 1000ns
//----------------------------------------------------------
initial begin
  #1000 $stop;
end

endmodule

////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
