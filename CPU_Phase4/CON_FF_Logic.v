// Branch condition flip-flop: tests the bus when CONin is high.
module CON_FF_Logic(
    input clk, clr,
    input [31:0] bus,
    input [31:0] ir,
    input CONin,
    output reg Q
);
    reg out;
    initial Q = 1'b0;

    always @(*) begin
        case (ir[20:19]) // Don't need all 4 bits of C2, just first two for mini SRC
            2'b00: out = ~|bus;    // brzr: zero
            2'b01: out = |bus;     // brnz: not zero
            2'b10: out = ~bus[31]; // brpl: positive or zero
            2'b11: out = bus[31];  // brmi: negative
        endcase
    end

    always @(posedge clk) begin
        if (clr) Q <= 1'b0;
        else if (CONin) Q <= out;
    end
endmodule
