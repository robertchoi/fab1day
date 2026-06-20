`timescale 1ns/1ps

module TB_top_3ips_comb;

    reg         clk;
    reg         btnC;
    reg         btnL;
    reg         btnR;
    reg  [15:0] sw;

    wire [15:0] led;
    wire [6:0]  seg;
    wire [3:0]  an;
    wire        dp;

    //--------------------------------------------------
    // DUT
    //--------------------------------------------------
    top_3ips_comb dut (
        .clk  (clk),
        .btnC (btnC),
        .btnL (btnL),
        .btnR (btnR),
        .sw   (sw),
        .led  (led),
        .seg  (seg),
        .an   (an),
        .dp   (dp)
    );

    //--------------------------------------------------
    // 100MHz Clock
    //--------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;    // 10ns period
    end

    //--------------------------------------------------
    // Stimulus
    //--------------------------------------------------
    initial begin

        // Initial values
        btnC = 1'b1;      // reset active
        btnL = 1'b0;
        btnR = 1'b0;
        sw   = 16'h0000;

        // Reset release
        #100;
        btnC = 1'b0;

        // Display counter value on 7-seg
        sw[4] = 1'b0;

        // Start stopwatch
        #100;
        btnR = 1'b1;
        #20;
        btnR = 1'b0;

        // Run for a while
        #5000;

        // Stop stopwatch
        btnR = 1'b1;
        #20;
        btnR = 1'b0;

        #1000;

        // Reset stopwatch
        btnL = 1'b1;
        #20;
        btnL = 1'b0;

        #1000;

        $finish;
    end

    //--------------------------------------------------
    // Monitor
    //--------------------------------------------------
    initial begin
        $display("Time\tReset\tRunLED\tCntLED");
        $monitor("%0t\t%b\t%b\t%h",
                 $time,
                 btnC,
                 led[15],
                 led[3:0]);
    end

endmodule

