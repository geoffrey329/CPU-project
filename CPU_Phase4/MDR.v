module MDR (
    input wire clk, clr, read, MDR_en,
    input wire [31:0] BusMuxOut,
    input wire [31:0] Mdatain,
    output wire [31:0] MDR_out
);

wire [31:0] MDR_input;
assign MDR_input = read ? Mdatain : BusMuxOut;
 
    register  MDR_register (clk, clr, MDR_en, MDR_input, MDR_out);
 
endmodule
