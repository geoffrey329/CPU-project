module carry_save_adder #(parameter WIDTH = 64) (
	input  [WIDTH-1:0] ppA,
	input  [WIDTH-1:0] ppB,
	input  [WIDTH-1:0] ppC,
	output wire [WIDTH-1:0] sum,
	output wire [WIDTH-1:0] carry // already shifted left to its true weight
);
	wire [WIDTH-1:0] cout;
	genvar i;
	generate
		for (i = 0; i < WIDTH; i = i + 1) begin: csa_generator
			full_adder fa (.A(ppA[i]), .B(ppB[i]), .Cin(ppC[i]), .sum(sum[i]), .Cout(cout[i]));
		end
	endgenerate
	assign carry = {cout[WIDTH-2:0], 1'b0};
endmodule
