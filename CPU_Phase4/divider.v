// Signed 32-bit restoring divider, one quotient bit per clock.
// Pulse start with the operands valid; done is high for one cycle, 33 cycles later.
// Truncates toward zero and the remainder takes the dividend's sign.
// Divide by zero gives quotient 0 and remainder 0, as before.
module divider (
	input clk, clr, start,
	input [31:0] dividend,
	input [31:0] divisor,
	output [31:0] quotient,
	output [31:0] remainder,
	output reg done
);
	reg [31:0] rem, quo, div;
	reg [5:0] count;
	reg neg_q, neg_r, by_zero;
	initial begin
		count = 6'd0;
		done = 1'b0;
	end

	wire [32:0] shifted = {rem, quo[31]};
	wire [32:0] diff = shifted - {1'b0, div};

	always @(posedge clk) begin
		done <= 1'b0;
		if (clr) begin
			count <= 6'd0;
		end else if (start) begin
			rem   <= 32'b0;
			quo   <= dividend[31] ? -dividend : dividend;
			div   <= divisor[31] ? -divisor : divisor;
			neg_q <= dividend[31] ^ divisor[31];
			neg_r <= dividend[31];
			by_zero <= (divisor == 32'b0);
			count <= 6'd32;
		end else if (count != 6'd0) begin
			rem   <= diff[32] ? shifted[31:0] : diff[31:0];
			quo   <= {quo[30:0], ~diff[32]};
			count <= count - 6'd1;
			done  <= (count == 6'd1);
		end
	end

	assign quotient  = by_zero ? 32'b0 : neg_q ? -quo : quo;
	assign remainder = by_zero ? 32'b0 : neg_r ? -rem : rem;
endmodule
