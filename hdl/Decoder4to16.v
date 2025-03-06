module Decoder4to16(
    input [3:0] sel,
    input enable,
    output reg [15:0] out
);
    integer i;
    always @(*) begin
        out = 16'b0;
        if (enable)
            out[sel] = 1'b1;
    end
endmodule
