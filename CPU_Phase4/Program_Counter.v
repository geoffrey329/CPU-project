module Program_Counter (
    input clock,         // System clock
    input clear,         // Active-high reset
    input INCPC,         // Increment PC signal
    input PCSel,         // Select source: 0 = increment, 1 = load from bus
    input [31:0] PC_in, 
	 input [31:0] immediate,
	 input Conff_result,// Data from external bus
    output wire [31:0] PC // Program counter output
);

    reg [31:0] pc_next;  // Next PC value
    wire carry_out;       // Carry output (unused but required for CLA)
    wire [31:0] pc_current; // Current PC value
    wire [31:0] pc_incremented; // PC + 1 result

    // Constant value of 1 for incrementing the PC;
    wire [31:0] one = 32'h00000001;
	 wire [31:0] increment;
	 
	 assign increment = Conff_result ? immediate : one;
    // Register to store PC value
    register pc_register (
        .clock(clock),
        .clear(clear),
        .enable(PCSel), //PC_sel
        .DataIn(pc_next),
        .DataOut(pc_current)
    );

    // Carry Lookahead Adder (CLA) to compute PC + 1
    CLA #(.WIDTH(32)) pc_incrementer (
        .registerA(pc_current),
        .registerB(increment),
        .carryIn(1'b0),       // No carry-in for incrementing
        .result(pc_incremented),
        .carry_out(carry_out)  // Unused
    );

    // Multiplexer for selecting PC source
	 always @(*) begin
		 if(PCSel && INCPC) begin
			pc_next = pc_incremented;
		 end 
		 else if (PCSel) begin
			pc_next = PC_in;
		 end 
		 else begin
			pc_next = pc_current;
		 end
		 // Output the current PC value
	 end
	 assign PC = pc_current;
endmodule
