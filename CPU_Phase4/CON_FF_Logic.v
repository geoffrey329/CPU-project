module CON_FF_Logic(
    input [31:0] bus,
    input [31:0] ir,
    input CONin,
    output reg Q
);

    reg out; // Declare out as reg because we will assign it in always block
	 
	 initial begin
		Q = 1'b0;
	 end
    always @(*) begin
	     if (CONin == 1'b0) begin
				out = 1'b0;
		  end
		  else begin
			  case (ir[20:19]) // Don't need all 4 bits of C2, just first two for mini SRC
					2'b00: begin
						 out = ~|bus; // NOR all bits to see if it's 0
					end
					2'b01: begin
						 out = |bus; // OR all bits to see if it's not 0
					end
					2'b10: begin
						 out = ~bus[31]; // NOT the first bit to see if positive (0 -> 1)
					end
					2'b11: begin
						 out = bus[31]; // If first bit is 1, then it's negative and true
					end
			  endcase
		  end
    end

    always @(*) begin
		Q <= out;  // Update Q when CONin goes high
	 end
endmodule
