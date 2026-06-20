////////////////////////////////////////////////////////////////////////////////
//  Title       : block_counter (Verilog-2005)
//  History     : <2026.06.16> Converted to Verilog-2005 ANSI port style
////////////////////////////////////////////////////////////////////////////////

module block_counter (
    input  wire               i_sys_clock,
    input  wire               i_sys_reset_n,
    input  wire               i_TM,
    input  wire               i_enable,
    input  wire               i_updown,
    output wire               o_out_2bit,
    output wire               o_out_3bit,
    output wire               o_out_4bit,
    output wire               o_out_8bit,
    output wire               o_cnt_5,
    output wire               o_cnt_10,
    output wire               o_cnt_100,
    output wire [7:0]         o_out_gray,
    output wire [7:0]         o_out_onehot,
    output wire [7:0]         o_out_ring,
    output wire [3:0]         o_out_updown
);

wire sync_reset_n;
wire sync_enable;

sync_sig_gen u_sync_sig_gen (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (i_sys_reset_n),
  .i_TM             (i_TM),
  .i_en_in          (i_enable),
  .o_sync_reset_n   (sync_reset_n),
  .o_sync_en        (sync_enable)
);

counter_2bit u_counter_2bit (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_en             (sync_enable),
  .o_div_cnt        (o_out_2bit)
);

counter_3bit u_counter_3bit (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_en             (sync_enable),
  .o_div_cnt        (o_out_3bit),
  .o_cnt_5          (o_cnt_5)
);

counter_4bit u_counter_4bit (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_en             (sync_enable),
  .o_div_cnt        (o_out_4bit),
  .o_cnt_10         (o_cnt_10)
);

counter_8bit u_counter_8bit (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_en             (sync_enable),
  .o_div_cnt        (o_out_8bit),
  .o_cnt_100        (o_cnt_100)
);

counter_gray u_counter_gray (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_enable         (sync_enable),
  .o_out            (o_out_gray)
);

counter_onehot u_counter_onehot (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_enable         (sync_enable),
  .o_out            (o_out_onehot)
);

counter_ring u_counter_ring (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_enable         (sync_enable),
  .o_out            (o_out_ring)
);

counter_updown u_counter_updown (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_updown         (i_updown),
  .o_out            (o_out_updown)
);

endmodule
