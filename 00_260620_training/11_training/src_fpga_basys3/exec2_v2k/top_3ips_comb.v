module top_3ips_comb
(
  input wire        clk,
  input wire        btnC,
  input wire        btnL,
  input wire        btnR,
  input wire  [15:0] sw,
  output wire [15:0] led,
  output wire [6:0] seg,
  output wire [3:0] an,
  output wire       dp
 );
 
wire [6:0] w_seg;
wire       w_watchrun;
wire       w_watchrst;
wire [3:0] w_cnt_h;

assign rstn = ~btnC;

//LED
assign led[3:0] = w_cnt_h[3:0];
assign led[7] = ~btnC;
assign led[14] = w_watchrst;
assign led[15] = w_watchrun;

//7-Segment
assign an = sw[15:12];
assign dp = sw[11];

assign seg[0] = ~w_seg[6];
assign seg[1] = ~w_seg[5];
assign seg[2] = ~w_seg[4];
assign seg[3] = ~w_seg[3];
assign seg[4] = ~w_seg[2];
assign seg[5] = ~w_seg[1];
assign seg[6] = ~w_seg[0];

//switch
wire [3:0] w_seg_sel = sw[4] ? sw[3:0] : w_cnt_h; 

counter uCNT (
   .clk     (clk  ),
   .rstn    (rstn ),
   .enable  (w_watchrun ),
   .count_m (        ),
   .count_h (w_cnt_h )
);


SEVEN_SEG uSEG (
   .i_clk      (clk      ),
   .i_sel      (w_seg_sel ),
   .o_segments (w_seg    )
);


FSM  uFSM (
   .Crystal      (clk         ),
   .nSysReset    (rstn        ),
   .Buttons      ({btnL,btnR} ),
   .WatchRunning (w_watchrun  ),
   .WatchReset   (w_watchrst  )
);

endmodule

