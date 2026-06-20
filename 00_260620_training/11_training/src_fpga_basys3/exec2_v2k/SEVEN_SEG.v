module SEVEN_SEG 
(   input   wire            i_clk       ,
    input   wire    [3:0]   i_sel       ,
    output  reg     [6:0]   o_segments  
);

always @(posedge i_clk) begin
    case (i_sel)
        4'b0000 :   o_segments <= 7'b1111110 ;
        4'b0001 :   o_segments <= 7'b0110000 ;
        4'b0010 :   o_segments <= 7'b1101101 ;
        4'b0011 :   o_segments <= 7'b1111001 ;
        4'b0100 :   o_segments <= 7'b0110011 ;
        4'b0101 :   o_segments <= 7'b1011011 ;
        4'b0110 :   o_segments <= 7'b1011111 ;
        4'b0111 :   o_segments <= 7'b1110000 ;
        4'b1000 :   o_segments <= 7'b1111111 ;
        4'b1001 :   o_segments <= 7'b1110011 ;
        default :   o_segments <= 7'b0000001 ;
    endcase
end
endmodule