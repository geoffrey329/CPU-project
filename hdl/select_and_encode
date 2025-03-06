module select_and_encode(
	input [31:0] IR,
	input Gra,
	input Grb,
	input Grc,
	input Rin,
	input Rout,
	input BAout,
	input enable,
	output reg [3:0] RX_in, //Decoding done inside the register file already.
	output reg [15:0] RX_out,
	output reg [31:0] C_sign
);

	wire RA;
	wire RB;
	wire RC;

	wire[3:0] decoder_in;
	wire[15:0] decoder_out;

	assign RA = IR[26:23];
	assign RB = IR[22:19];
	assign RC = IR[18:15];

	assign decoder_in = (Gra) ? RA : (Grb) ? RB : (Grc) ? RC : 4'b0000;

	Decoder4to16 decoder(
		.sel(decoder_in),
		.enable(enable),
		.out(decoder_out)
	);
	always @(*) begin
		RX_in = decoder_in & {4{Rin}};//Decoding done by Register file already so send only the 4 bits.
		RX_out = decoder_out & {16{Rout | BAout}};//Decocder_out gets enabled when either Rout or BAout happens
		C_sign = {{14{IR[18]}},IR[17:0]};
	end

endmodule



