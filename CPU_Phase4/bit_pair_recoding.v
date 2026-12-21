// One Booth (bit-pair) partial product: 0, +-1 or +-2 times the multiplicand.
// 34 bits are needed: -2 * -2^31 = 2^32 does not fit in 33 signed bits.
module bit_pair_recoding (
	input [2:0] multiplier_bits,
	input [31:0] multiplicand,
	output reg [33:0] partial_product_out
);
	wire [33:0] m = {{2{multiplicand[31]}}, multiplicand};
	always @(*) begin
		case (multiplier_bits)
			3'b001, 3'b010: partial_product_out = m;
			3'b011:         partial_product_out = m << 1;
			3'b100:         partial_product_out = -(m << 1);
			3'b101, 3'b110: partial_product_out = -m;
			default:        partial_product_out = 34'b0;
		endcase
	end
endmodule
