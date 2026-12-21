// Shifts of 32 or more give all zeros (or all sign bits); rotates wrap modulo 32.
module right_shift (
	input wire [31:0] in,
	input wire [31:0] shift_amount,
	input wire [3:0] mode, // 0001 logical, 0010 arithmetic, 1000 rotate right
	output reg [31:0] out
);
	wire too_far = |shift_amount[31:5];
	wire [4:0] n = shift_amount[4:0];
	wire signed [31:0] arith = $signed(in) >>> (too_far ? 5'd31 : n);
	wire [63:0] rotated = {in, in} >> n;

	always @(*) begin
		case (mode)
			4'b0001: out = too_far ? 32'b0 : in >> n;
			4'b0010: out = arith;
			4'b1000: out = rotated[31:0];
			default: out = in;
		endcase
	end
endmodule
