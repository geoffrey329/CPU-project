module select_and_encode(
	input [31:0] IR,
	input Gra,
	input Grb,
	input Grc,
	input Rin,
	input Rout,
	input BAout,
	output reg [15:0] RX_in, //Select signals for writing to reg
	output reg [15:0] RX_out, //Output of registers files
	output reg [31:0] C_sign //Sign extended immediate.
);

	wire [3:0] RA;
	wire [3:0] RB;
	wire [3:0] RC;

	wire[3:0] decoder_in;
	wire[15:0] decoder_out;

	assign RA = IR[26:23];
	assign RB = IR[22:19];
	assign RC = IR[18:15];

	assign decoder_in = (Gra) ? RA : (Grb) ? RB : (Grc) ? RC : 4'b0000;

	Decoder4to16 decoder(
		.sel(decoder_in),
		.out(decoder_out)
	);
	always @(*) begin
		RX_in = decoder_out & {16{Rin}}; //sent to register file
		RX_out = decoder_out & {16{Rout | BAout}};//Decocder_out gets enabled when either Rout or BAout happens sent to Bus
		C_sign = {{14{IR[18]}},IR[17:0]};
	end

endmodule



