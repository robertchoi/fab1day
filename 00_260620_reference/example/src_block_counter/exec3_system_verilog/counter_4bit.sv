////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_4bit (SystemVerilog)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : 4-bit synchronous counter (SystemVerilog style)
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.16> Converted to SystemVerilog format
//
////////////////////////////////////////////////////////////////////////////////

module counter_4bit (
    input  logic               i_sys_clock,
    input  logic               i_sys_reset_n,
    input  logic               i_TM,
    input  logic               i_en,
    output logic               o_div_cnt,
    output logic               o_cnt_10
);

localparam int CNT_4_WIDTH = 4;
localparam logic [CNT_4_WIDTH-1:0] CNT_10_LIMIT = 10;

logic [CNT_4_WIDTH-1:0] div_cnt;
logic [CNT_4_WIDTH-1:0] cnt_10;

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
    cnt_10 <= '0;
  else if (i_en) begin
    if (cnt_10 == CNT_10_LIMIT)
      cnt_10 <= '0;
    else
      cnt_10 <= cnt_10 + 1'b1;
  end else
    cnt_10 <= cnt_10;
end

assign o_div_cnt = &div_cnt;
assign o_cnt_10  = |cnt_10;

endmodule
