//Removed wr_enable, along with added 15 input write signals.
module register_file (
  input clk, clr,
  //input wr_enable,
  input BAout,
  //input [3:0] wr_address,
  input [31:0] bus_data_in,
  
  input     R0_in,
  input     R1_in,
  input     R2_in,
  input     R3_in,
  input     R4_in,
  input     R5_in,
  input     R6_in,
  input     R7_in,
  input    R8_in,
  input    R9_in,
  input    R10_in,
  input    R11_in,
  input    R12_in,
  input    R13_in,
  input   R14_in,
  input   R15_in,
  
  output wire [31:0] R0_out,
  output wire [31:0] R1_out,
  output wire [31:0] R2_out,
  output wire [31:0] R3_out,
  output wire [31:0] R4_out,
  output wire [31:0] R5_out,
  output wire [31:0] R6_out,
  output wire [31:0] R7_out,
  output wire [31:0] R8_out,
  output wire [31:0] R9_out,
  output wire [31:0] R10_out,
  output wire [31:0] R11_out,
  output wire [31:0] R12_out,
  output wire [31:0] R13_out,
  output wire [31:0] R14_out,
  output wire [31:0] R15_out
);
/*
wire [15:0] wr_en;
assign wr_en = wr_enable ? (16'b1 << wr_address) : 16'b0;
*/

wire [31:0] BAout_masked_R0_out; // Intermediate signal for BAout logic

// Instantiating the registers
register R0 (clk, clr, R0_in, bus_data_in, BAout_masked_R0_out);
register R1 (clk, clr, R1_in,  bus_data_in, R1_out);
register R2 (clk, clr, R2_in,  bus_data_in, R2_out);
register R3 (clk, clr, R3_in,  bus_data_in, R3_out);
register R4 (clk, clr, R4_in,  bus_data_in, R4_out);
register R5 (clk, clr, R5_in,  bus_data_in, R5_out);
register R6 (clk, clr, R6_in,  bus_data_in, R6_out);
register R7 (clk, clr, R7_in,  bus_data_in, R7_out);
register R8 (clk, clr, R8_in,  bus_data_in, R8_out);
register R9 (clk, clr, R9_in,  bus_data_in, R9_out);
register R10(clk, clr, R10_in, bus_data_in, R10_out);
register R11(clk, clr, R11_in, bus_data_in, R11_out);
register R12(clk, clr, R12_in, bus_data_in, R12_out);
register R13(clk, clr, R13_in, bus_data_in, R13_out);
register R14(clk, clr, R14_in, bus_data_in, R14_out);
register R15(clk, clr, R15_in, bus_data_in, R15_out);

// Special handling for R0 with BAout
assign R0_out = {32{~BAout}} & BAout_masked_R0_out;

 
endmodule
