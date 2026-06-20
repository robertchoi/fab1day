////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : Ring Counter is a type of one-hot counter,
//                where a single logic "1" circulates through a set of
//                flip-flops in a ring-like fashion.
//                At any given time, only one flip-flop is set to "1",
//                and all others are "0".  Each clock pulse shifts
//                the "1" to the next flip-flop, forming a continuous loop.
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//
////////////////////////////////////////////////////////////////////////////////

////////////////////////////////////////////////////////////
`define CNT_8    8
`define CNT_4    4
`define CNT_3    3
`define CNT_2    2
////////////////////////////////////////////////////////////

module counter_ring (
    i_sys_clock,
    i_sys_reset_n,

    i_TM,
    i_enable,

    o_out
);

//----------------------------------------------------------
//-clock / reset
//----------------------------------------------------------
input  i_sys_clock;
input  i_sys_reset_n;

//----------------------------------------------------------
//-inputs
//----------------------------------------------------------
input  i_TM;
input  i_enable;

//----------------------------------------------------------
//-outputs
//----------------------------------------------------------
output [`CNT_8-1:0] o_out;

//----------------------------------------------------------
//-internal variables (reg, wire)
//----------------------------------------------------------
wire   [`CNT_8-1:0] o_out;
reg    [`CNT_8-1:0] div_cnt;


//----------------------------------------------------------
//-enable synchronizer
//----------------------------------------------------------
//reg    sync_d1_enable, sync_d2_enable;
//wire   sync_enable = sync_d2_enable;
//
//always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
//  if (!i_sys_reset_n) begin
//    sync_d1_enable <= 1'b0;
//    sync_d2_enable <= 1'b0;
//  end
//  else begin
//    sync_d1_enable <= i_enable;
//    sync_d2_enable <= sync_d1_enable;
//  end
//end


//----------------------------------------------------------
//-expression(counter)
//----------------------------------------------------------
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= `CNT_8'b1111_1110;
  else if (i_enable) begin
    div_cnt <= { div_cnt[6], div_cnt[5], div_cnt[4], div_cnt[3],
                 div_cnt[2], div_cnt[1], div_cnt[0], div_cnt[7]};
  end
  else
    div_cnt <= div_cnt;
end

assign o_out = div_cnt;

endmodule

////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
