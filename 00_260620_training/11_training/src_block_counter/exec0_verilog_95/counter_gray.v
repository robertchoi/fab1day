////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : Gray counter is a counter that changes only one bit between
//                adjacent states. This is useful for FSM and FIFO design
//                because reduce bit transition minimize and reduce
//                metastable.  For example, 2bit Gary code order
//                00 -> 01 -> 11 -> 10 -> 00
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

module counter_gray (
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
reg    [`CNT_8-1:0] count;


//----------------------------------------------------------
//-enable synchronizer
//----------------------------------------------------------
//reg    sync_d1_enable, sync_d2_enable;
//wire   sync_enable = sync_d2_enable;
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
//-counter
//----------------------------------------------------------
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    count <= `CNT_8'h0;
  else if (i_enable) begin
    count <= count + 1;
  end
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

////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
