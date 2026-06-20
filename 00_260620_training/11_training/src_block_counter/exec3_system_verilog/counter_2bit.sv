////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_2bit (SystemVerilog)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : 2-bit synchronous counter (SystemVerilog style)
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.20> Converted to SystemVerilog format
//
////////////////////////////////////////////////////////////////////////////////

module counter_2bit (
    input  logic               i_sys_clock,
    input  logic               i_sys_reset_n,
    input  logic               i_TM,
    input  logic               i_en,
    output logic               o_div_cnt
);

localparam int CNT_2_WIDTH = 2;

logic [CNT_2_WIDTH-1:0] div_cnt;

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
//assign sync_enable = sync_d2_enable;

always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= '0;
  else if (i_en)
    div_cnt <= div_cnt + 1'b1;
  else
    div_cnt <= div_cnt;
end

assign o_div_cnt = |div_cnt;

endmodule
