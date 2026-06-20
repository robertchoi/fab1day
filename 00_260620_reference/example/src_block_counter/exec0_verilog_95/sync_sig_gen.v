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
//
////////////////////////////////////////////////////////////////////////////////

////////////////////////////////////////////////////////////
`define CNT_8    8
`define CNT_4    4
`define CNT_3    3
`define CNT_2    2
////////////////////////////////////////////////////////////

module sync_sig_gen (
    i_sys_clock,
    i_sys_reset_n,

    i_TM,
    i_en_in,

    o_sync_reset_n,
    o_sync_en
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
input  i_en_in;
//----------------------------------------------------------
//-outputs
//----------------------------------------------------------
output o_sync_reset_n;
output o_sync_en;


//----------------------------------------------------------
//-reset synchronizer
//----------------------------------------------------------
reg    sync_d1_reset_n, sync_d2_reset_n;
wire   o_sync_reset_n = i_TM ? i_sys_reset_n : sync_d2_reset_n;
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n) begin
    sync_d1_reset_n <= 1'b0;
    sync_d2_reset_n <= 1'b0;
  end
  else begin
    //sync_d1_reset_n <= i_sys_reset_n;
    sync_d1_reset_n <= 1'b1;
    sync_d2_reset_n <= sync_d1_reset_n;
  end
end

//----------------------------------------------------------
//-enable synchronizer
//----------------------------------------------------------
reg    sync_d1_enable, sync_d2_enable;
wire   o_sync_enable = sync_d2_enable;
wire   o_sync_en = o_sync_enable;

always @(posedge i_sys_clock or negedge o_sync_reset_n) begin
  //if (!i_sys_reset_n) begin
  if (!o_sync_reset_n) begin
    sync_d1_enable <= 1'b0;
    sync_d2_enable <= 1'b0;
  end
  else begin
    sync_d1_enable <= i_en_in;
    sync_d2_enable <= sync_d1_enable;
  end
end

endmodule
////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
