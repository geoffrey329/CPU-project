// The shared 32-bit bus. Selects are one-hot; nothing selected gives zero.
// AND-OR form, so there is no long priority chain in the critical path.
module bus (
	input [31:0] R0_mux,
	input [31:0] R1_mux,
	input [31:0] R2_mux,
	input [31:0] R3_mux,
	input [31:0] R4_mux,
	input [31:0] R5_mux,
	input [31:0] R6_mux,
	input [31:0] R7_mux,
	input [31:0] R8_mux,
	input [31:0] R9_mux,
	input [31:0] R10_mux,
	input [31:0] R11_mux,
	input [31:0] R12_mux,
	input [31:0] R13_mux,
	input [31:0] R14_mux,
	input [31:0] R15_mux,
	input [31:0] PC_mux,
	input [31:0] MDR_mux,
	input [31:0] InPort_mux,
	input [31:0] HI_mux,
	input [31:0] LO_mux,
	input [31:0] ZHI_mux,
	input [31:0] ZLO_mux,
	input R0_select,
	input R1_select,
	input R2_select,
	input R3_select,
	input R4_select,
	input R5_select,
	input R6_select,
	input R7_select,
	input R8_select,
	input R9_select,
	input R10_select,
	input R11_select,
	input R12_select,
	input R13_select,
	input R14_select,
	input R15_select,
	input PC_select,
	input MDR_select,
	input InPort_select,
	input HI_select,
	input LO_select,
	input ZHI_select,
	input ZLO_select,
	output wire [31:0] Bus_Mux_out
);
	assign Bus_Mux_out =
		({32{R0_select}} & R0_mux) |
		({32{R1_select}} & R1_mux) |
		({32{R2_select}} & R2_mux) |
		({32{R3_select}} & R3_mux) |
		({32{R4_select}} & R4_mux) |
		({32{R5_select}} & R5_mux) |
		({32{R6_select}} & R6_mux) |
		({32{R7_select}} & R7_mux) |
		({32{R8_select}} & R8_mux) |
		({32{R9_select}} & R9_mux) |
		({32{R10_select}} & R10_mux) |
		({32{R11_select}} & R11_mux) |
		({32{R12_select}} & R12_mux) |
		({32{R13_select}} & R13_mux) |
		({32{R14_select}} & R14_mux) |
		({32{R15_select}} & R15_mux) |
		({32{PC_select}} & PC_mux) |
		({32{MDR_select}} & MDR_mux) |
		({32{InPort_select}} & InPort_mux) |
		({32{HI_select}} & HI_mux) |
		({32{LO_select}} & LO_mux) |
		({32{ZHI_select}} & ZHI_mux) |
		({32{ZLO_select}} & ZLO_mux);
endmodule
