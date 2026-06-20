////////////////////////////////////////////////////////////////////////////////
//  Title       : sync_sig_gen (Verilog-2005)
//  History     : <2026.06.16> Converted to Verilog-2005 ANSI port style
////////////////////////////////////////////////////////////////////////////////

module sync_sig_gen (
    input  wire               i_sys_clock,
    input  wire               i_sys_reset_n,
    input  wire               i_TM,
    input  wire               i_en_in,
    output wire               o_sync_reset_n,
    output wire               o_sync_en
);

reg sync_d1_reset_n;
reg sync_d2_reset_n;
reg sync_d1_enable;
reg sync_d2_enable;
wire sync_enable;

assign o_sync_reset_n = i_TM ? i_sys_reset_n : sync_d2_reset_n;

always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n) begin
    sync_d1_reset_n <= 1'b0;
    sync_d2_reset_n <= 1'b0;
  end else begin
    sync_d1_reset_n <= 1'b1;
    sync_d2_reset_n <= sync_d1_reset_n;
  end
end

assign sync_enable = sync_d2_enable;
assign o_sync_en   = sync_enable;

always @(posedge i_sys_clock or negedge o_sync_reset_n) begin
  if (!o_sync_reset_n) begin
    sync_d1_enable <= 1'b0;
    sync_d2_enable <= 1'b0;
  end else begin
    sync_d1_enable <= i_en_in;
    sync_d2_enable <= sync_d1_enable;
  end
end

endmodule
