// Shifts of 32 or more give zero; rotates wrap modulo 32.
module left_shift (
	input wire [31:0] in,
	input wire [31:0] shift_amount,
	input wire mode, // 1 implies SHL, 0 implies ROL
	output wire [31:0] out
);
	wire [4:0] n = shift_amount[4:0];
	wire [63:0] rotated = {in, in} << n;
	assign out = !mode ? rotated[63:32] : (|shift_amount[31:5]) ? 32'b0 : in << n;
endmodule
