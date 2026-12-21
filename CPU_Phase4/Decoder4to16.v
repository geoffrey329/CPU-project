module Decoder4to16(
    input [3:0] sel,
    output reg [15:0] out
);
    integer i;
	 
    always @(*) begin
		  out = 16'b0;
        out[sel] = 1'b1;
    end
endmodule
