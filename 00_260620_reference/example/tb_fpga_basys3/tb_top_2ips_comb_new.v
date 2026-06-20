`timescale 1ns / 1ps

module tb_top_2ips_comb;

    // 100 MHz clock: period = 10 ns
    localparam real CLK_PERIOD = 10.0;

    reg        clk;
    reg        btnC;
    reg        btnL;
    reg        btnR;
    reg [15:0] sw;
    wire [15:0] led;
    wire [6:0]  seg;
    wire [3:0]  an;
    wire        dp;

    top_3ips_comb uut (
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

    initial begin
        clk   = 1'b0;
        btnC  = 1'b1; // assert reset (rstn = ~btnC)
        btnL  = 1'b0;
        btnR  = 1'b0;
        sw    = 16'h0000;
    end

    always #(CLK_PERIOD / 2.0) clk = ~clk;

    task press_btnL;
        input integer hold_cycles;
        begin
            btnL = 1'b1;
            repeat (hold_cycles) @(posedge clk);
            btnL = 1'b0;
        end
    endtask

    task press_btnR;
        input integer hold_cycles;
        begin
            btnR = 1'b1;
            repeat (hold_cycles) @(posedge clk);
            btnR = 1'b0;
        end
    endtask

    initial begin
        $dumpfile("tb_top_2ips_comb.vcd");
        $dumpvars(0, tb_top_2ips_comb);

        // Reset release after 100 ns
        #(100.0);
        btnC = 1'b0;
        @(posedge clk);

        // Configure 7-segment display controls
        sw[15:12] = 4'b1110;
        sw[11]    = 1'b0;
        sw[4]     = 1'b1;
        sw[3:0]   = 4'd3;

        // FSM: start watch (btnL press in Zero state)
        press_btnL(2);
        repeat (2) @(posedge clk);

        // Release buttons to enter Running
        repeat (4) @(posedge clk);

        // Run counter for a short interval
        repeat (20) @(posedge clk);

        // Stop watch (btnL press in Running state)
        press_btnL(2);
        repeat (2) @(posedge clk);
        repeat (4) @(posedge clk);

        // Reset watch (btnR press in Stopped state)
        press_btnR(2);
        repeat (2) @(posedge clk);
        repeat (4) @(posedge clk);

        $display("Simulation finished.");
        $display("led = %b, seg = %b, an = %b, dp = %b", led, seg, an, dp);
        $finish;
    end

endmodule
