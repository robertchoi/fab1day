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

module counter_4bit (
    i_sys_clock,
    i_sys_reset_n,

    i_TM,
    i_en,

    o_div_cnt,
    o_cnt_10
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
input  i_en;

//----------------------------------------------------------
//-outputs
//----------------------------------------------------------
output o_div_cnt;
output o_cnt_10;

//----------------------------------------------------------
//-internal variables (reg, wire)
//----------------------------------------------------------
wire   o_div_cnt;
wire   o_cnt_10;
reg    [`CNT_4-1:0] div_cnt, cnt_10;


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
//    sync_d1_enable <= i_en;
//    sync_d2_enable <= sync_d1_enable;
//  end
//end


//----------------------------------------------------------
//-expression(counter)
//----------------------------------------------------------
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= `CNT_4'd0;
  else if (i_en)
    div_cnt <= div_cnt + 1;
  else
    div_cnt <= div_cnt;
end

//-counter 10
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    cnt_10 <= `CNT_4'd0;
  else if (i_en) begin
    if (cnt_10 == `CNT_4'b1010)          //upto 10
      cnt_10 <= `CNT_4'b0000;            //initialize
    else 
      cnt_10 <= cnt_10 + 1;
  end
  else
    cnt_10 <= cnt_10;
end

assign o_div_cnt = &div_cnt;
assign o_cnt_10  = |cnt_10;


endmodule

////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
