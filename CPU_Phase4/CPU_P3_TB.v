`timescale 1ns/10ps

module CPU_P3_TB;

    // Inputs
    reg clk;
    reg reset;
    reg stop;
    reg [31:0] IO_data_in;
    
    // Outputs
    wire [31:0] IO_data_out;
    
    // Instantiate the CPU
    CPU uut (
        .clk(clk),
        .reset(reset),
        .stop(stop),
        .IO_data_in(IO_data_in),
        .IO_data_out(IO_data_out)
    );
    
    // Clock generation
    initial begin
        clk = 1;
		  repeat(100000) #10 clk = ~clk; // 50 MHz clock
    end
    
    // Test procedure
    initial begin
        // Initialize inputs
        reset = 0;
        stop = 1;
        IO_data_in = 32'h000000C0;   
		  reset = 1;
		  #15
		  reset = 0;
		  stop = 0;

    end

endmodule