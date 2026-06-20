module top_3ips_comb (
    input  logic        clk,
    input  logic        btnC,
    input  logic        btnL,
    input  logic        btnR,
    input  logic [15:0] sw,
    output logic [15:0] led,
    output logic [6:0]  seg,
    output logic [3:0]  an,
    output logic        dp
);

    logic [6:0] w_seg;
    logic       w_watchrun;
    logic       w_watchrst;
    logic [3:0] w_cnt_h;
    logic       rstn;
    logic [3:0] w_seg_sel;

    assign rstn      = ~btnC;
    assign w_seg_sel = sw[4] ? sw[3:0] : w_cnt_h;

    // LED
    assign led[3:0] = w_cnt_h[3:0];
    assign led[7]   = ~btnC;
    assign led[14]  = w_watchrst;
    assign led[15]  = w_watchrun;

    // 7-Segment
    assign an = sw[15:12];
    assign dp = sw[11];

    assign seg[0] = ~w_seg[6];
    assign seg[1] = ~w_seg[5];
    assign seg[2] = ~w_seg[4];
    assign seg[3] = ~w_seg[3];
    assign seg[4] = ~w_seg[2];
    assign seg[5] = ~w_seg[1];
    assign seg[6] = ~w_seg[0];

    counter uCNT (
        .clk     (clk),
        .rstn    (rstn),
        .enable  (w_watchrun),
        .count_m (),
        .count_h (w_cnt_h)
    );

    SEVEN_SEG uSEG (
        .i_clk      (clk),
        .i_sel      (w_seg_sel),
        .o_segments (w_seg)
    );

    FSM uFSM (
        .Crystal      (clk),
        .nSysReset    (rstn),
        .Buttons      ({btnL, btnR}),
        .WatchRunning (w_watchrun),
        .WatchReset   (w_watchrst)
    );

endmodule
