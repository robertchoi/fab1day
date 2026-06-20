////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_2bit (Verilog-2001)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : 2-bit synchronous counter (Verilog-2001 ANSI port style)
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.16> Converted to Verilog-2001 format
//
////////////////////////////////////////////////////////////////////////////////

////////////////////////////////////////////////////////////
`define CNT_8    8
`define CNT_4    4
`define CNT_3    3
`define CNT_2    2
////////////////////////////////////////////////////////////

module counter_2bit (
    input  wire               i_sys_clock,
    input  wire               i_sys_reset_n,

    input  wire               i_TM,
    input  wire               i_en,

    output wire               o_div_cnt
);

//----------------------------------------------------------
// Internal registers
//----------------------------------------------------------
reg [`CNT_2-1:0] div_cnt;


//----------------------------------------------------------
// Enable synchronizer (disabled in current design)
//----------------------------------------------------------
//reg    sync_d1_enable, sync_d2_enable;
//wire   sync_enable = sync_d2_enable;
//always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
//  if (!i_sys_reset_n) begin
//    sync_d1_enable <= 1'b0;
//    sync_d2_enable <= 1'b0;
//  end
//  else begin
//    sync_d1_enable <= i_en;
//    sync_d2_enable <= sync_d1_enable;
//  end
//end


//----------------------------------------------------------
// Counter logic
//----------------------------------------------------------
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= {`CNT_2{1'b0}};
  else if (i_en)
    div_cnt <= div_cnt + 1'b1;
  else
    div_cnt <= div_cnt;
end

assign o_div_cnt = |div_cnt;


endmodule

////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
