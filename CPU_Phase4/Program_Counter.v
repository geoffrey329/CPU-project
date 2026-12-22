module Program_Counter (
    input clock,             // System clock
    input clear,             // Active-high reset
    input INCPC,             // PC <- PC + 1
    input PCSel,             // PC <- PC_in (from the bus)
    input [31:0] PC_in,
    output wire [31:0] PC
);
    wire [31:0] pc_sum;

    CLA #(.WIDTH(32)) pc_adder (
        .registerA(PC),
        .registerB(32'd1),
        .carryIn(1'b0),
        .result(pc_sum),
        .carry_out()
    );

    register pc_register (
        .clock(clock),
        .clear(clear),
        .enable(PCSel | INCPC),
        .DataIn(PCSel ? PC_in : pc_sum),
        .DataOut(PC)
    );
endmodule
