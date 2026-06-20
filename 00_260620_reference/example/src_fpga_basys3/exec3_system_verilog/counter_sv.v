module counter (
    output logic [31:0] count_m,
    output logic [3:0]  count_h,
    input  logic        enable,
    input  logic        clk,
    input  logic        rstn
);

    localparam logic [31:0] COUNT_MAX = 32'h5F5E100; // for 1s

    always_ff @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            count_m <= '0;
            count_h <= '0;
        end
        else if (!enable) begin
            count_m <= '0;
            count_h <= '0;
        end
        else if (count_m == COUNT_MAX) begin
            count_m <= '0;
            if (count_h == 4'd9) // 9s
                count_h <= '0;
            else
                count_h <= count_h + 4'd1;
        end
        else
            count_m <= count_m + 32'd1;
    end

endmodule
