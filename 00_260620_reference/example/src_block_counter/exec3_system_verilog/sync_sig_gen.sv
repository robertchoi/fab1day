////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : sync_sig_gen (SystemVerilog)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : Reset and enable synchronizer generator
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.06.16> Converted to SystemVerilog format
//
////////////////////////////////////////////////////////////////////////////////

module sync_sig_gen (
    input  logic               i_sys_clock,
    input  logic               i_sys_reset_n,
    input  logic               i_TM,
    input  logic               i_en_in,
    output logic               o_sync_reset_n,
    output logic               o_sync_en
);

logic sync_d1_reset_n;
logic sync_d2_reset_n;
logic sync_d1_enable;
logic sync_d2_enable;
logic sync_enable;

assign o_sync_reset_n = i_TM ? i_sys_reset_n : sync_d2_reset_n;

always_ff @(posedge i_sys_clock or negedge i_sys_reset_n) begin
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

always_ff @(posedge i_sys_clock or negedge o_sync_reset_n) begin
  if (!o_sync_reset_n) begin
    sync_d1_enable <= 1'b0;
    sync_d2_enable <= 1'b0;
  end else begin
    sync_d1_enable <= i_en_in;
    sync_d2_enable <= sync_d1_enable;
  end
end

endmodule
