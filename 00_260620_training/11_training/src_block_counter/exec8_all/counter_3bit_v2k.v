////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_3bit (Verilog-2005)
//  History     : <2026.06.20> Converted to Verilog-2005 ANSI port style
////////////////////////////////////////////////////////////////////////////////

module counter_3bit (
    input  wire               i_sys_clock,
    input  wire               i_sys_reset_n,
    input  wire               i_TM,
    input  wire               i_en,
    output wire               o_div_cnt,
    output wire               o_cnt_5
);

localparam integer CNT_3_WIDTH = 3;
localparam [CNT_3_WIDTH-1:0] CNT_5_LIMIT = 3'd5;

reg [CNT_3_WIDTH-1:0] div_cnt;
reg [CNT_3_WIDTH-1:0] cnt_5;

always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= {CNT_3_WIDTH{1'b0}};
  else if (i_en)
    div_cnt <= div_cnt + 1'b1;
  else
    div_cnt <= div_cnt;
end

always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    cnt_5 <= {CNT_3_WIDTH{1'b0}};
  else if (i_en) begin
    if (cnt_5 == CNT_5_LIMIT)
      cnt_5 <= {CNT_3_WIDTH{1'b0}};
    else
      cnt_5 <= cnt_5 + 1'b1;
  end else
    cnt_5 <= cnt_5;
end

assign o_div_cnt = &div_cnt;
assign o_cnt_5   = |cnt_5;

endmodule
