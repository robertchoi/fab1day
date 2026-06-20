////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_2bit (VCS encrypted)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : 2-bit counter with VCS IP protection pragmas.
//                Module port names and port declarations remain in plain text.
//                Internal implementation is enclosed in `pragma protect region
//                for encryption by VCS (vencrypt / -protect128 flow).
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.16> VCS pragma partial encryption (ports exposed)
//
////////////////////////////////////////////////////////////////////////////////

module counter_2bit (
    i_sys_clock,
    i_sys_reset_n,

    i_TM,
    i_en,

    o_div_cnt
);

//----------------------------------------------------------
// Port declarations (plain text - not encrypted)
//----------------------------------------------------------
input  i_sys_clock;
input  i_sys_reset_n;

input  i_TM;
input  i_en;

output o_div_cnt;

//----------------------------------------------------------
// Protected region: internal implementation only
// Port names above are excluded from encryption envelope.
// Encrypt with VCS: vencrypt counter_2bit_enc.v
//   or: vcs -putprotect128 <out_dir> -protect128 counter_2bit_enc.v
//----------------------------------------------------------
`pragma protect begin

////////////////////////////////////////////////////////////
`define CNT_8    8
`define CNT_4    4
`define CNT_3    3
`define CNT_2    2
////////////////////////////////////////////////////////////

//----------------------------------------------------------
// Internal variables (reg, wire)
//----------------------------------------------------------
wire   o_div_cnt;
reg    [`CNT_2-1:0] div_cnt;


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
    div_cnt <= `CNT_2'h0;
  else if (i_en)
    div_cnt <= div_cnt + 1;
  else
    div_cnt <= div_cnt;
end

assign o_div_cnt = |div_cnt;

////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////

`pragma protect end

endmodule
