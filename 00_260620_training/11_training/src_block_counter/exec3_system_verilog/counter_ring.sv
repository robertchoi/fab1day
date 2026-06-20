////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_ring (SystemVerilog)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : Ring counter - single logic-1 circulates through flip-flops
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.20> Converted to SystemVerilog format
//
////////////////////////////////////////////////////////////////////////////////

module counter_ring (
    input  logic               i_sys_clock,
    input  logic               i_sys_reset_n,
    input  logic               i_TM,
    input  logic               i_enable,
    output logic [7:0]         o_out
);

localparam int CNT_8_WIDTH = 8;
localparam logic [CNT_8_WIDTH-1:0] RING_INIT = 8'hFE;

logic [CNT_8_WIDTH-1:0] div_cnt;

always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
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
