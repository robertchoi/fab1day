////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_updown (SystemVerilog)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : Up/down counter with synchronized direction input
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.20> Converted to SystemVerilog format
//
////////////////////////////////////////////////////////////////////////////////

module counter_updown (
    input  logic               i_sys_clock,
    input  logic               i_sys_reset_n,
    input  logic               i_TM,
    input  logic               i_updown,
    output logic [3:0]         o_out
);

localparam int CNT_4_WIDTH = 4;

logic [CNT_4_WIDTH-1:0] count;
logic sync_d1_updown;
logic sync_d2_updown;
logic sync_updown;

// direction input synchronizer
always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n) begin
    sync_d1_updown <= 1'b0;
    sync_d2_updown <= 1'b0;
  end else begin
    sync_d1_updown <= i_updown;
    sync_d2_updown <= sync_d1_updown;
  end
end

assign sync_updown = sync_d2_updown;

always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    count <= '0;
  else if (sync_updown)
    count <= count + 1'b1;
  else if (!sync_updown)
    count <= count - 1'b1;
  else
    count <= '0;
end

assign o_out = count;

endmodule
