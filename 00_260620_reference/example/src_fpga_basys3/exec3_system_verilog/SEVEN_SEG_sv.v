module SEVEN_SEG (
    input  logic       i_clk,
    input  logic [3:0] i_sel,
    output logic [6:0] o_segments
);

    always_ff @(posedge i_clk) begin
        unique case (i_sel)
            4'd0: o_segments <= 7'b1111110;
            4'd1: o_segments <= 7'b0110000;
            4'd2: o_segments <= 7'b1101101;
            4'd3: o_segments <= 7'b1111001;
            4'd4: o_segments <= 7'b0110011;
            4'd5: o_segments <= 7'b1011011;
            4'd6: o_segments <= 7'b1011111;
            4'd7: o_segments <= 7'b1110000;
            4'd8: o_segments <= 7'b1111111;
            4'd9: o_segments <= 7'b1110011;
            default: o_segments <= 7'b0000001;
        endcase
    end

endmodule
