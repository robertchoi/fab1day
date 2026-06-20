////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_onehot (SystemVerilog)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : One-hot counter: 0001 -> 0010 -> 0100 -> 1000 -> 0001 ...
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.16> Converted to SystemVerilog format
//
////////////////////////////////////////////////////////////////////////////////

module counter_onehot (
    input  logic               i_sys_clock,
    input  logic               i_sys_reset_n,
    input  logic               i_TM,
    input  logic               i_enable,
    output logic [7:0]         o_out
);

localparam int CNT_8_WIDTH = 8;
localparam logic [CNT_8_WIDTH-1:0] ONEHOT_INIT = 8'h01;

logic [CNT_8_WIDTH-1:0] div_cnt;

// Enable synchronizer (disabled in current design)
//logic sync_d1_enable, sync_d2_enable;
//logic sync_enable;
//always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
//  if (!i_sys_reset_n) begin
//    sync_d1_enable <= 1'b0;
//    sync_d2_enable <= 1'b0;
//  end else begin
//    sync_d1_enable <= i_enable;
//    sync_d2_enable <= sync_d1_enable;
//  end
//end

always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= ONEHOT_INIT;
  else if (i_enable)
    div_cnt <= { div_cnt[6], div_cnt[5], div_cnt[4], div_cnt[3],
                 div_cnt[2], div_cnt[1], div_cnt[0], div_cnt[7] };
  else
    div_cnt <= div_cnt;
end

assign o_out = div_cnt;

endmodule
