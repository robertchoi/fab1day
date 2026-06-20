////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_8bit (Verilog-2005)
//  History     : <2026.06.20> Converted to Verilog-2005 ANSI port style
////////////////////////////////////////////////////////////////////////////////

module counter_8bit (
    input  wire               i_sys_clock,
    input  wire               i_sys_reset_n,
    input  wire               i_TM,
    input  wire               i_en,
    output wire               o_div_cnt,
    output wire               o_cnt_100
);

localparam integer CNT_8_WIDTH = 8;
localparam [CNT_8_WIDTH-1:0] CNT_100_LIMIT = 8'd99;

reg [CNT_8_WIDTH-1:0] div_cnt;
reg [CNT_8_WIDTH-1:0] cnt_100;

always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= {CNT_8_WIDTH{1'b0}};
  else if (i_en)
    div_cnt <= div_cnt + 1'b1;
  else
    div_cnt <= div_cnt;
end

always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    cnt_100 <= {CNT_8_WIDTH{1'b0}};
  else if (i_en) begin
    if (cnt_100 == CNT_100_LIMIT)
      cnt_100 <= {CNT_8_WIDTH{1'b0}};
    else
      cnt_100 <= cnt_100 + 1'b1;
  end else
    cnt_100 <= cnt_100;
end

assign o_div_cnt  = &div_cnt;
assign o_cnt_100  = |cnt_100;

endmodule
