module counter (
  count_m,
  count_h,
  enable,
  clk,
  rstn
);

output [31:0] count_m;
output [3:0]  count_h;
reg    [31:0] count_m;
reg    [3:0]  count_h;

input enable;
input clk;
input rstn;

always @(posedge clk or negedge rstn)
    if (!rstn) begin
        count_m <= 0;
        count_h <= 0;
    end
    else if (!enable) begin
        count_m <= 0;
        count_h <= 0;
    end
    else if (count_m == 32'h5F5E100) begin //for 1s
        count_m <= 0;
        if (count_h == 9) //9s
            count_h <= 0;
        else
            count_h <= count_h + 1;
    end
    else
        count_m <= count_m + 1;

endmodule
