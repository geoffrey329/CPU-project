module RAM(
	input clk,
	input write_enable,
	input read_enable,
	input [8:0] address,
	input [31:0]data_in,
	output reg [31:0] data_out
);
 
 
reg [31:0]ram_block[511:0];
integer i;

initial begin
		// Initialize all RAM to 0
		for (i = 0; i < 512; i = i + 1) begin
			  ram_block[i] = 32'h0;
		end
		//Program to run, first LDI's.
		ram_block[0]  = 32'h09800065;  // ldi   R3, 0x65
		ram_block[1]  = 32'h09980003;  // ldi   R3, 3(R3)
		ram_block[2]  = 32'h01000054;  // ld    R2, 0x54
		ram_block[3]  = 32'h09100001;  // ldi   R2, 1(R2)
		ram_block[4]  = 32'h0017FFFA;  // ld    R0, -6(R2)
		ram_block[5]  = 32'h08800003;  // ldi   R1, 3
		ram_block[6]  = 32'h09800057;  // ldi   R3, 0x57
		ram_block[7]  = 32'h99980003;  // brmi  R3, 3
		ram_block[8]  = 32'h09980003;  // ldi   R3, 3(R3)
		ram_block[9]  = 32'h021FFFFA;  // ld    R4, -6(R3)
		ram_block[10] = 32'hD0000000;  // nop
		ram_block[11] = 32'h9A100002;  // brpl  R4, 2
		

		// New instructions at @C and @D (will not execute)
		ram_block[12] = 32'h0B180007;  // ldi   R6, 7(R3)   ; this instruction will not execute
		ram_block[13] = 32'h0AB7FFFC;  // ldi   R5, -4(R6)  ; this instruction will not execute
		ram_block[14] = 32'h19988000;  // add   R3, R3, R1
		ram_block[15] = 32'h62200002;  // addi  R4, R4, 2
		ram_block[16] = 32'h8A200000;  // neg   R4, R4
		ram_block[17] = 32'h92200000;  // not   R4, R4
		ram_block[18] = 32'h6A20000F;  // andi  R4, R4, 0xF
		ram_block[19] = 32'h39008000;  // ror   R2, R0, R1
		ram_block[20] = 32'h72100007;  // ori   R4, R2, 7
		ram_block[21] = 32'h51208000;  // shra  R2, R4, R1
		ram_block[22] = 32'h49988000;  // shr   R3, R3, R1
		ram_block[23] = 32'h11800092;  // st    0x92, R3
		ram_block[24] = 32'h41808000;  // rol   R3, R0, R1
		ram_block[25] = 32'h32880000;  // or    R5, R1, R0
		ram_block[26] = 32'h29180000;  // and   R2, R3, R0
		ram_block[27] = 32'h12900054;  // st    0x54(R2), R5
		ram_block[28] = 32'h201A8000;  // sub   R0, R3, R5
		ram_block[29] = 32'h59188000;  // shl   R2, R3, R1
		ram_block[30] = 32'h0A800008;  // ldi   R5, 8
		ram_block[31] = 32'h0B000017;  // ldi   R6, 0x17
		ram_block[32] = 32'h83280000;  // mul   R6, R5
		ram_block[33] = 32'hCA000000;  // mfhi  R4
		ram_block[34] = 32'hC3800000;  // mflo  R7
		ram_block[35] = 32'h7B280000;  // div   R6, R5
		ram_block[36] = 32'h0D280001;  // ldi   R10, 1(R5)
		ram_block[37] = 32'h0DB7FFFD;  // ldi   R11, -3(R6)
		ram_block[38] = 32'h0E380001;  // ldi   R12, 1(R7)
		ram_block[39] = 32'h0EA00004;  // ldi   R13, 4(R4)
		ram_block[40] = 32'hA6400000;  // jal   R12
		ram_block[41] = 32'hB2000000;  // loop and display logic in R4
		ram_block[42] = 32'h12000055; //Phase 4 additions to count down 
		ram_block[43] = 32'h0880002E;
		ram_block[44] = 32'h0B800001;
		ram_block[45] = 32'h0A800028;
		ram_block[46] = 32'hBA000000;
		ram_block[47] = 32'h0AAFFFFF;
		ram_block[48] = 32'h9A800008;
		ram_block[49] = 32'h030000F0;
		ram_block[50] = 32'h0B37FFFF;
		ram_block[51] = 32'hD0000000;
		ram_block[52] = 32'h9B0FFFFD;
		ram_block[53] = 32'h4A238000;
		ram_block[54] = 32'h9A0FFFF7;
		ram_block[55] = 32'h02000055;
		ram_block[56] = 32'hA8800000;
		ram_block[57] = 32'h0A0000AA;
		ram_block[58] = 32'hBA000000;
		ram_block[59] = 32'hD8000000;


		// Data memory initialization
		ram_block[84]  = 32'h00000097;  // WORD  0x97 (Address 0x54)
		ram_block[146] = 32'h00000046;  // WORD  0x46 (Address 0x92)
		ram_block[240] = 32'h00000010;  // Count down

		// Subroutine subA
		ram_block[185] = 32'h1FD60000;  // add   R15, R10, R12
		ram_block[186] = 32'h275E8000;  // sub   R14, R11, R13
		ram_block[187] = 32'h27FF0000;  // sub   R15, R15, R14
		ram_block[188] = 32'hAC000000;  // jr    R8
		end
 
always @(posedge clk) begin
 
	if(write_enable)
		ram_block[address] <= data_in;
	else if(read_enable)
		data_out = ram_block[address];
end
 
endmodule

