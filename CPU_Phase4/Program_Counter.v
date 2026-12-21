module Program_Counter (
    input clock,             // System clock
    input clear,             // Active-high reset
    input INCPC,             // PC <- PC + 1
    input branch,            // PC <- PC + immediate
    input PCSel,             // PC <- PC_in (from the bus)
    input [31:0] PC_in,
    input [31:0] immediate,
    output wire [31:0] PC
);
    wire [31:0] pc_sum;

    // One adder serves both the increment and the branch target
    CLA #(.WIDTH(32)) pc_adder (
        .registerA(PC),
        .registerB(branch ? immediate : 32'd1),
        .carryIn(1'b0),
        .result(pc_sum),
        .carry_out()
    );

    register pc_register (
        .clock(clock),
        .clear(clear),
        .enable(PCSel | INCPC | branch),
        .DataIn(PCSel ? PC_in : pc_sum),
        .DataOut(PC)
    );
endmodule
