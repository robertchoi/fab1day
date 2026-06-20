////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_8bit (SystemVerilog)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : 8-bit synchronous counter (SystemVerilog style)
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.16> Converted to SystemVerilog format
//
////////////////////////////////////////////////////////////////////////////////

module counter_8bit (
    input  logic               i_sys_clock,
    input  logic               i_sys_reset_n,
    input  logic               i_TM,
    input  logic               i_en,
    output logic               o_div_cnt,
    output logic               o_cnt_100
);

localparam int CNT_8_WIDTH = 8;
localparam logic [CNT_8_WIDTH-1:0] CNT_100_LIMIT = 99;

logic [CNT_8_WIDTH-1:0] div_cnt;
logic [CNT_8_WIDTH-1:0] cnt_100;

// Enable synchronizer (disabled in current design)
//logic sync_d1_enable, sync_d2_enable;
//logic sync_enable;
//always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
//  if (!i_sys_reset_n) begin
//    sync_d1_enable <= 1'b0;
//    sync_d2_enable <= 1'b0;
//  end else begin
//    sync_d1_enable <= i_en;
//    sync_d2_enable <= sync_d1_enable;
//  end
//end

always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= '0;
  else if (i_en)
    div_cnt <= div_cnt + 1'b1;
  else
    div_cnt <= div_cnt;
end

always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    cnt_100 <= '0;
  else if (i_en) begin
    if (cnt_100 == CNT_100_LIMIT)
      cnt_100 <= '0;
    else
      cnt_100 <= cnt_100 + 1'b1;
  end else
    cnt_100 <= cnt_100;
end

assign o_div_cnt  = &div_cnt;
assign o_cnt_100  = |cnt_100;

endmodule
