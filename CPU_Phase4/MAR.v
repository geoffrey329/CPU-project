module MAR(
	input clk, clr, enable,
	input [31:0] data_in,
	output reg [8:0] data_out,
	output [8:0] next_address //for the RAM, which registers its own address
);
 
 
assign next_address = enable ? data_in[8:0] : data_out;

always @ (posedge clk) begin
 
	if(clr)begin
		data_out <= 9'b0;
	end else if(enable) begin
		data_out <= data_in[8:0];
	end	
end
endmodule
