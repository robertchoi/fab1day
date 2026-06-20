////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description :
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

module counter_updown (
    i_sys_clock,
    i_sys_reset_n,

    i_TM,
    i_updown,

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
input  i_updown;

//----------------------------------------------------------
//-outputs
//----------------------------------------------------------
output [`CNT_4-1:0] o_out;

//----------------------------------------------------------
//-internal variables (reg, wire)
//----------------------------------------------------------
wire   [`CNT_4-1:0] o_out;
reg    [`CNT_4-1:0] count;


//----------------------------------------------------------
//-enable synchronizer
//----------------------------------------------------------
reg    sync_d1_updown,  sync_d2_updown;
wire   sync_updown = sync_d2_updown;
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n) begin
    sync_d1_updown <= 1'b0;
    sync_d2_updown <= 1'b0;
  end
  else begin
    sync_d1_updown <= i_updown;
    sync_d2_updown <= sync_d1_updown;
  end
end


//----------------------------------------------------------
//-counter
//----------------------------------------------------------
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    count <= `CNT_4'b0000;
  else if (sync_updown) begin
    count <= count + 1;
  end
  else if (!sync_updown) begin
    count <= count - 1;
  end
  else
    count <= `CNT_4'b0000;
end

assign o_out = count;

endmodule

////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
