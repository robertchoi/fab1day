////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_ring (Verilog-2005)
//  History     : <2026.06.16> Converted to Verilog-2005 ANSI port style
////////////////////////////////////////////////////////////////////////////////

module counter_ring (
    input  wire               i_sys_clock,
    input  wire               i_sys_reset_n,
    input  wire               i_TM,
    input  wire               i_enable,
    output wire [7:0]         o_out
);

localparam integer CNT_8_WIDTH = 8;
localparam [CNT_8_WIDTH-1:0] RING_INIT = 8'b1111_1110;

reg [CNT_8_WIDTH-1:0] div_cnt;

always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= RING_INIT;
  else if (i_enable)
    div_cnt <= { div_cnt[6], div_cnt[5], div_cnt[4], div_cnt[3],
                 div_cnt[2], div_cnt[1], div_cnt[0], div_cnt[7] };
  else
    div_cnt <= div_cnt;
end

assign o_out = div_cnt;

endmodule
