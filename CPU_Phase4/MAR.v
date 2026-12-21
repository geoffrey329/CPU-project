module MAR(
	input clk, clr, enable,
	input [31:0] data_in,
	output reg [8:0] data_out
);
 
 
always @ (negedge clk) begin
 
	if(clr)begin
		data_out <= 9'b0;
	end else if(enable) begin
		data_out <= data_in[8:0];
	end	
end
endmodule
