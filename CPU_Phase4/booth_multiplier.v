// Signed 32x32 multiplier: bit-pair recoding, carry-save tree, 64-bit CLA.
// The tree is split by one set of registers. Pulse start with the operands valid;
// done is high in the next cycle, with product valid.
module booth_multiplier (
	input clk, clr, start,
	input [31:0] multiplicand,
	input [31:0] multiplier,
	output [63:0] product,
	output reg done
);
	initial done = 1'b0;
	always @(posedge clk) done <= start & ~clr;

	// Hold the inputs at zero unless starting, so bus traffic does not ripple
	// through the tree on every cycle.
	wire [31:0] m_in = multiplicand & {32{start}};
	wire [31:0] q_in = multiplier & {32{start}};

	// Partial product i is worth 4^i, so it is shifted left by 2*i.
	wire [32:0] q_ext = {q_in, 1'b0};
	wire [63:0] pp [0:15];
	genvar i;
	generate
		for (i = 0; i < 16; i = i + 1) begin: partial_products
			wire [33:0] raw;
			bit_pair_recoding recode (q_ext[2*i +: 3], m_in, raw);
			assign pp[i] = {{30{raw[33]}}, raw} << (2*i);
		end
	endgenerate

	// Level 0: 16 terms
	wire [63:0] s0_0, c0_0;
	carry_save_adder #(64) CSA_0_0 (pp[0], pp[1], pp[2], s0_0, c0_0);
	wire [63:0] s0_1, c0_1;
	carry_save_adder #(64) CSA_0_1 (pp[3], pp[4], pp[5], s0_1, c0_1);
	wire [63:0] s0_2, c0_2;
	carry_save_adder #(64) CSA_0_2 (pp[6], pp[7], pp[8], s0_2, c0_2);
	wire [63:0] s0_3, c0_3;
	carry_save_adder #(64) CSA_0_3 (pp[9], pp[10], pp[11], s0_3, c0_3);
	wire [63:0] s0_4, c0_4;
	carry_save_adder #(64) CSA_0_4 (pp[12], pp[13], pp[14], s0_4, c0_4);
	// Level 1: 11 terms
	wire [63:0] s1_0, c1_0;
	carry_save_adder #(64) CSA_1_0 (s0_0, c0_0, s0_1, s1_0, c1_0);
	wire [63:0] s1_1, c1_1;
	carry_save_adder #(64) CSA_1_1 (c0_1, s0_2, c0_2, s1_1, c1_1);
	wire [63:0] s1_2, c1_2;
	carry_save_adder #(64) CSA_1_2 (s0_3, c0_3, s0_4, s1_2, c1_2);
	// Level 2: 8 terms
	wire [63:0] s2_0, c2_0;
	carry_save_adder #(64) CSA_2_0 (s1_0, c1_0, s1_1, s2_0, c2_0);
	wire [63:0] s2_1, c2_1;
	carry_save_adder #(64) CSA_2_1 (c1_1, s1_2, c1_2, s2_1, c2_1);

	// Registers halfway down the tree
	reg [63:0] r0, r1, r2, r3, r4, r5;
	always @(posedge clk) begin
		r0 <= s2_0;
		r1 <= c2_0;
		r2 <= s2_1;
		r3 <= c2_1;
		r4 <= c0_4;
		r5 <= pp[15];
	end

	// Level 3: 6 terms
	wire [63:0] s3_0, c3_0;
	carry_save_adder #(64) CSA_3_0 (r0, r1, r2, s3_0, c3_0);
	wire [63:0] s3_1, c3_1;
	carry_save_adder #(64) CSA_3_1 (r3, r4, r5, s3_1, c3_1);
	// Level 4: 4 terms
	wire [63:0] s4_0, c4_0;
	carry_save_adder #(64) CSA_4_0 (s3_0, c3_0, s3_1, s4_0, c4_0);
	// Level 5: 3 terms
	wire [63:0] s5_0, c5_0;
	carry_save_adder #(64) CSA_5_0 (s4_0, c4_0, c3_1, s5_0, c5_0);

	CLA #(.WIDTH(64)) final_adder (
		.registerA(s5_0), .registerB(c5_0), .carryIn(1'b0), .result(product), .carry_out()
	);
endmodule
