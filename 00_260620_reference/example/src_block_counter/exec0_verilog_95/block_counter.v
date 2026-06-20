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

module block_counter (
    i_sys_clock,
    i_sys_reset_n,

    i_TM,

    i_enable,
    i_updown,

    o_out_2bit,
    o_out_3bit,
    o_out_4bit,
    o_out_8bit,
    o_cnt_5,
    o_cnt_10,
    o_cnt_100,

    o_out_gray,
    o_out_onehot,
    o_out_ring,
    o_out_updown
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
input  i_updown;

//----------------------------------------------------------
//-outputs
//----------------------------------------------------------
output o_out_2bit;
output o_out_3bit;
output o_out_4bit;
output o_out_8bit;

output o_cnt_5;
output o_cnt_10;
output o_cnt_100;

output [`CNT_8-1:0] o_out_gray;
output [`CNT_8-1:0] o_out_onehot;
output [`CNT_8-1:0] o_out_ring;
output [`CNT_4-1:0] o_out_updown;

//----------------------------------------------------------
//-internal variables (reg, wire)
//----------------------------------------------------------
wire   o_out_2bit;
wire   o_out_3bit;
wire   o_out_4bit;
wire   o_out_8bit;
wire   o_cnt_5;
wire   o_cnt_10;
wire   o_cnt_100;

wire   [`CNT_8-1:0] o_out_gray;
wire   [`CNT_8-1:0] o_out_onehot;
wire   [`CNT_8-1:0] o_out_ring;
wire   [`CNT_4-1:0] o_out_updown;

wire   sync_reset_n;
wire   sync_enable;

//----------------------------------------------------------
//-synchronizer
//----------------------------------------------------------
//-reset, enable
sync_sig_gen u_sync_sig_gen (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (i_sys_reset_n),
  .i_TM             (i_TM),
  .i_en_in          (i_enable),
  .o_sync_reset_n   (sync_reset_n),
  .o_sync_en        (sync_enable)
);

//----------------------------------------------------------
//-block instance
//----------------------------------------------------------
//-block instance counter_2bit
counter_2bit u_counter_2bit (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_en             (sync_enable),
  .o_div_cnt        (o_out_2bit)
);


//-block instance counter_3bit
counter_3bit u_counter_3bit (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_en             (sync_enable),
  .o_div_cnt        (o_out_3bit),
  .o_cnt_5          (o_cnt_5)
);

//-block instance counter_4bit
counter_4bit u_counter_4bit (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_en             (sync_enable),
  .o_div_cnt        (o_out_4bit),
  .o_cnt_10         (o_cnt_10)
);

//-block instance counter_8bit
counter_8bit u_counter_8bit (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_en             (sync_enable),
  .o_div_cnt        (o_out_8bit),
  .o_cnt_100        (o_cnt_100)
);

//-block instance counter_gray
counter_gray u_counter_gray (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_enable         (sync_enable),
  .o_out            (o_out_gray)
);

//-block instance counter_onehot
counter_onehot u_counter_onehot (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_enable         (sync_enable),
  .o_out            (o_out_onehot)
);

//-block instance counter_ring
counter_ring u_counter_ring (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  .i_enable         (sync_enable),
  .o_out            (o_out_ring)
);

//-----------------------------------------
//- vc_spyglass(vc_static_shell) : CDC Check,
//- Example without synchronization for "i_updown".
//-----------------------------------------
//-block instance counter_updown
counter_updown u_counter_updown (
  .i_sys_clock      (i_sys_clock),
  .i_sys_reset_n    (sync_reset_n),
  .i_TM             (i_TM),
  //.i_enable         (sync_enable),
  .i_updown         (i_updown),
  .o_out            (o_out_updown)
);

endmodule

////////////////////////////////////////////////////////////
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
