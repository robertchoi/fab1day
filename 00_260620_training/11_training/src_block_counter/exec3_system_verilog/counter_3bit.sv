////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_3bit (SystemVerilog)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : 3-bit synchronous counter (SystemVerilog style)
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.20> Converted to SystemVerilog format
//
////////////////////////////////////////////////////////////////////////////////

module counter_3bit (
    input  logic               i_sys_clock,
    input  logic               i_sys_reset_n,
    input  logic               i_TM,
    input  logic               i_en,
    output logic               o_div_cnt,
    output logic               o_cnt_5
);

localparam int CNT_3_WIDTH = 3;
localparam logic [CNT_3_WIDTH-1:0] CNT_5_LIMIT = 5;

logic [CNT_3_WIDTH-1:0] div_cnt;
logic [CNT_3_WIDTH-1:0] cnt_5;

always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= '0;
  else if (i_en)
    div_cnt <= div_cnt + 1'b1;
  else
    div_cnt <= div_cnt;
end

// counter 5
always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    cnt_5 <= '0;
  else if (i_en) begin
    if (cnt_5 == CNT_5_LIMIT)      // upto 5
      cnt_5 <= '0;                 // initialize
    else
      cnt_5 <= cnt_5 + 1'b1;
  end else
    cnt_5 <= cnt_5;
end

assign o_div_cnt = &div_cnt;
assign o_cnt_5   = |cnt_5;

endmodule
