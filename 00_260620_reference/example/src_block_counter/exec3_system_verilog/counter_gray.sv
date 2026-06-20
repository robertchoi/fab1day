////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_gray (SystemVerilog)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : Gray counter - only one bit changes between adjacent states.
//                Useful for FSM and FIFO (e.g. 2-bit: 00 -> 01 -> 11 -> 10 -> 00)
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.16> Converted to SystemVerilog format
//
////////////////////////////////////////////////////////////////////////////////

module counter_gray (
    input  logic               i_sys_clock,
    input  logic               i_sys_reset_n,
    input  logic               i_TM,
    input  logic               i_enable,
    output logic [7:0]         o_out
);

localparam int CNT_8_WIDTH = 8;

logic [CNT_8_WIDTH-1:0] count;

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
    count <= '0;
  else if (i_enable)
    count <= count + 1'b1;
  else
    count <= count;
end

assign o_out = { count[7], (count[7] ^ count[6]),
                           (count[6] ^ count[5]),
                           (count[5] ^ count[4]),
                           (count[4] ^ count[3]),
                           (count[3] ^ count[2]),
                           (count[2] ^ count[1]),
                           (count[1] ^ count[0]) };

endmodule
