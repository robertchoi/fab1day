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

module counter_3bit (
    i_sys_clock,
    i_sys_reset_n,

    i_TM,
    i_en,

    o_div_cnt,
    o_cnt_5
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
output o_cnt_5;

//----------------------------------------------------------
//-internal variables (reg, wire)
//----------------------------------------------------------
wire   o_div_cnt;
reg    [`CNT_3-1:0] div_cnt, cnt_5;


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
//    sync_d1_enable <= i_en;
//    sync_d2_enable <= sync_d1_enable;
//  end
//end


//----------------------------------------------------------
//-expression(counter)
//----------------------------------------------------------
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= `CNT_3'd0;
  else if (i_en)
    div_cnt <= div_cnt + 1;
  else
    div_cnt <= div_cnt;
end

//-counter 5
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    cnt_5 <= `CNT_3'd0;
  else if (i_en) begin
    if (cnt_5 == `CNT_3'd5)            //upto 5
      cnt_5 <= `CNT_3'b000;            //initialize
    else 
      cnt_5 <= cnt_5 + 1;
  end
  else
    cnt_5 <= cnt_5;
end

assign o_div_cnt = &div_cnt;
assign o_cnt_5   = |cnt_5;

endmodule

////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
