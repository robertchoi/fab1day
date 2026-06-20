////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : tb_block_counter
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : Comprehensive testbench for block counter verification
//                Features:
//                - Basic counter operation tests
//                - Multiple counter type verification
//                - Reset and enable functionality
//                - Up/down counting verification
//                - Waveform dumping support for various tools
//  History     :
//      - <2025.03.01> Initial version
//
////////////////////////////////////////////////////////////////////////////////

//`timescale 1ns/10ps

// Counter width definitions
////////////////////////////////////////////////////////////
`define CNT_8    8
`define CNT_4    4
`define CNT_3    3
`define CNT_2    2
////////////////////////////////////////////////////////////
module tb_block_counter();

reg    sys_clock;
reg    sys_reset_n;

reg    TM;
reg    enable;
reg    updown;

wire   div_cnt;

//-block instance
block_counter u_block_counter (
  .i_sys_clock      (sys_clock),
  .i_sys_reset_n    (sys_reset_n),

  .i_TM             (TM),
  .i_enable         (enable),
  .i_updown         (updown),

  .o_out_2bit       (),
  .o_out_3bit       (),
  .o_out_4bit       (),
  .o_out_8bit       (),

  .o_cnt_5          (),
  .o_cnt_10         (),
  .o_cnt_100        (),

  .o_out_gray       (),
  .o_out_onehot     (),
  .o_out_ring       (),
  .o_out_updown     ()
);

//----------------------------------------------------------
// Clock and Reset Generation
//----------------------------------------------------------
// Clock generation (100MHz)
always #5 sys_clock = ~sys_clock;


//-Test Stimulus
initial begin
  sys_reset_n = 1'b1;
  sys_clock   = 1'b0;
  TM          = 1'b0;
  enable      = 1'b0;

  #100 sys_reset_n = 1'b0;
  #100 sys_reset_n = 1'b1;
  #50  enable      = 1'b1;
end

initial begin
  updown       = 1'b0;
  #500 updown  = 1'b1;
  #500 updown  = 1'b0;
  #500 updown  = 1'b1;
  #500 updown  = 1'b0;
end


//------------------
initial begin
    $display("Simulation started...");
  //$monitor ($time,  "sys_clock = %b, sys_reset_n = %b", sys_clock, sys_reset_n );
    $monitor ("[%0t]  sys_clock = %b, sys_reset_n = %b", $time, sys_clock, sys_reset_n );
end


initial begin
  //#10000 $stop;
  #10000 $finish;
end


//----------------------------------------------------------
// vcd dump variables
//----------------------------------------------------------
initial begin
`ifdef dump_vcd
    $dumpfile("./dumpout/block_counter.vcd");
    $dumpvars(0, tb_block_counter);
    //$dumpvars(0, tb_block_counter.u_block_counter);
    //$dumpvars(1, tb_block_counter.u_block_counter);  // dump block counter instance specifically
    #500  $dumpon;
    //$dumpall;   // force a dump of all variables
    #1000 $dumpoff;  // dump for remaining time
    $dumpflush;      // flush the dump file buffer
`endif
end


//----------------------------------------------------------
// fsdb dump variables
//----------------------------------------------------------
initial begin
`ifdef dump_fsdb
    $fsdbDumpfile ("./dumpout/block_counter.fsdb");
    $fsdbDumpvars(0,tb_block_counter);
    //$fsdbDumpvars(0,tb_block_counter.u_block_counter);
    //$fsdbDumpvars;
    $fsdbDumpMDA();
`endif
end

//----------------------------------------------------------
// SAIF dump variables
//----------------------------------------------------------
//integer saif_file;
initial begin
`ifdef dump_saif
    //-variable
    //saif_file = $system("date +%Y%m%d_%H%M%S");
    //saif_file = $fopen({"counter_saif_", saif_file, ".saif"}, "w");
    //-Start saif dump
    //$set_toggle_region(tb_block_counter.u_block_counter);
    //$toggle_start(saif_file);
    //-Stop saif dump
    //#8000
    //$toggle_stop(saif_file);
    //$toggle_report(saif_file, "counter_saif_report.txt", 1.0e-9, "tb_block_counter.u_block_counter");

    $set_gate_level_monitoring("on");
    $set_toggle_region(tb_block_counter.u_block_counter);
    //$set_toggle_region(tb_block_counter);
    #0 $toggle_start();
    #1000 $toggle_stop();
    //$toggle_report("./dumpout/counter_toggle.saif", 1e-9, tb_block_counter.u_block_counter);
    $toggle_report("./dumpout/counter_toggle.saif", 1e-9, tb_block_counter);
`endif
end


//----------------------------------------------------------
// shm dump variables
//----------------------------------------------------------
initial begin
`ifdef dump_shm
    $dumpfile("block_counter.shm");
    $shm_open("block_counter.shm");
    $shm_probe("AS");
    //$shm_probe(tb_block_counter, "AS");
    //$shm_probe(tb_block_counter, "A", tb_block_counter.u_block_counter, "AS");
`endif
end


//----------------------------------------------------------
// wlf dump variables
//----------------------------------------------------------
initial begin
`ifdef dump_wlf
    // Questa waveform logging
    $wlfdumpvars(0, tb_block_counter);        // dump all variables
    $wlfdumpvars(1, tb_block_counter.u_block_counter);  // specific instance dump
    $wlfdumpoff;                              // initially disable logging
    #0 $wlfdumpon;                           // enable after reset
    #10000 $wlfdumpoff;                        // disable at end
    $wlfdumpflush;                            // flush the dump file
`endif
end


endmodule

////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
