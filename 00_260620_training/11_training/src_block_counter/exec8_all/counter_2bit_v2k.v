////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_2bit (Verilog-2005)
//  History     : <2026.06.20> Converted to Verilog-2005 ANSI port style
////////////////////////////////////////////////////////////////////////////////

module counter_2bit (
    input  wire               i_sys_clock,
    input  wire               i_sys_reset_n,
    input  wire               i_TM,
    input  wire               i_en,
    output wire               o_div_cnt
);

localparam integer CNT_2_WIDTH = 2;

reg [CNT_2_WIDTH-1:0] div_cnt;

always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= {CNT_2_WIDTH{1'b0}};
  else if (i_en)
    div_cnt <= div_cnt + 1'b1;
  else
    div_cnt <= div_cnt;
end

assign o_div_cnt = |div_cnt;

endmodule
