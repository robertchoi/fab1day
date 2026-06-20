////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_updown (Verilog-2005)
//  History     : <2026.06.16> Converted to Verilog-2005 ANSI port style
////////////////////////////////////////////////////////////////////////////////

module counter_updown (
    input  wire               i_sys_clock,
    input  wire               i_sys_reset_n,
    input  wire               i_TM,
    input  wire               i_updown,
    output wire [3:0]         o_out
);

localparam integer CNT_4_WIDTH = 4;

reg [CNT_4_WIDTH-1:0] count;
reg sync_d1_updown;
reg sync_d2_updown;
wire sync_updown;

always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n) begin
    sync_d1_updown <= 1'b0;
    sync_d2_updown <= 1'b0;
  end else begin
    sync_d1_updown <= i_updown;
    sync_d2_updown <= sync_d1_updown;
  end
end

assign sync_updown = sync_d2_updown;

always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    count <= {CNT_4_WIDTH{1'b0}};
  else if (sync_updown)
    count <= count + 1'b1;
  else if (!sync_updown)
    count <= count - 1'b1;
  else
    count <= {CNT_4_WIDTH{1'b0}};
end

assign o_out = count;

endmodule
