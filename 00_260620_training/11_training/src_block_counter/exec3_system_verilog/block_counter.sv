////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : block_counter (SystemVerilog)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : Top-level block integrating all counter modules
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.06.20> Converted to SystemVerilog format
//
////////////////////////////////////////////////////////////////////////////////

module block_counter (
    input  logic               i_sys_clock,
    input  logic               i_sys_reset_n,
    input  logic               i_TM,
    input  logic               i_enable,
    input  logic               i_updown,
    output logic               o_out_2bit,
    output logic               o_out_3bit,
    output logic               o_out_4bit,
    output logic               o_out_8bit,
    output logic               o_cnt_5,
    output logic               o_cnt_10,
    output logic               o_cnt_100,
    output logic [7:0]         o_out_gray,
    output logic [7:0]         o_out_onehot,
    output logic [7:0]         o_out_ring,
    output logic [3:0]         o_out_updown
);

logic sync_reset_n;
logic sync_enable;

// reset / enable synchronizer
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

// vc_spyglass(vc_static_shell) : CDC Check
// Example without synchronization for "i_updown"
counter_updown u_counter_updown (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_updown         (i_updown),
  .o_out            (o_out_updown)
);

endmodule
