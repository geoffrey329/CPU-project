// Two-level carry lookahead adder. WIDTH must be a multiple of 16; each 16-bit
// block computes its carries by lookahead and blocks are chained.
module CLA #(parameter WIDTH = 32) (
	input wire [WIDTH-1:0] registerA,
	input wire [WIDTH-1:0] registerB,
	input wire carryIn,
	output wire [WIDTH-1:0] result,
	output wire carry_out
);
	wire [WIDTH/16:0] block_carry;
	assign block_carry[0] = carryIn;
	assign carry_out = block_carry[WIDTH/16];

	genvar i;
	generate
		for (i = 0; i < WIDTH/16; i = i + 1) begin: block
			CLA_16 adder (
				.A(registerA[16*i +: 16]), .B(registerB[16*i +: 16]),
				.carry_in(block_carry[i]),
				.result(result[16*i +: 16]), .carry_out(block_carry[i+1])
			);
		end
	endgenerate
endmodule

module CLA_16 (
	input wire [15:0] A, B,
	input wire carry_in,
	output wire [15:0] result,
	output wire carry_out
);
	wire [15:0] g = A & B;
	wire [15:0] p = A ^ B;
	wire [15:0] c;
	wire [3:0] group_g, group_p, group_c;
	wire block_g, block_p;

	lookahead_4 between_groups (group_g, group_p, carry_in, group_c, block_g, block_p);

	genvar i;
	generate
		for (i = 0; i < 4; i = i + 1) begin: group
			lookahead_4 bits (g[4*i +: 4], p[4*i +: 4], group_c[i], c[4*i +: 4], group_g[i], group_p[i]);
		end
	endgenerate

	assign result = p ^ c;
	assign carry_out = block_g | (block_p & carry_in);
endmodule

// Carries into four positions, plus the generate/propagate of the whole group.
module lookahead_4 (
	input wire [3:0] g, p,
	input wire cin,
	output wire [3:0] c,
	output wire gg, gp
);
	assign c[0] = cin;
	assign c[1] = g[0] | (p[0] & cin);
	assign c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & cin);
	assign c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & cin);
	assign gg = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]);
	assign gp = &p;
endmodule
