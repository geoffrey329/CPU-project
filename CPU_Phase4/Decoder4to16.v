module Decoder4to16(
    input [3:0] sel,
    output [15:0] out
);
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin: line
            assign out[i] = (sel == i);
        end
    endgenerate
endmodule
