////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_gray (Verilog-2005)
//  History     : <2026.06.20> Converted to Verilog-2005 ANSI port style
////////////////////////////////////////////////////////////////////////////////

module counter_gray (
    input  wire               i_sys_clock,
    input  wire               i_sys_reset_n,
    input  wire               i_TM,
    input  wire               i_enable,
    output wire [7:0]         o_out
);

localparam integer CNT_8_WIDTH = 8;

reg [CNT_8_WIDTH-1:0] count;

always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    count <= {CNT_8_WIDTH{1'b0}};
  else if (i_enable)
    count <= count + 1'b1;
  else
    count <= count;
end

assign o_out = { count[7], (count[7] ^ count[6]),
                           (count[6] ^ count[5]),
                           (count[5] ^ count[4]),
                           (count[4] ^ count[3]),
                           (count[3] ^ count[2]),
                           (count[2] ^ count[1]),
                           (count[1] ^ count[0]) };

endmodule
