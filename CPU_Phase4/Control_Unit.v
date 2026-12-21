// Multi-cycle control unit.
// The next state and every control signal are pure functions of the current state
// and the instruction, so there are no latches and no delays. Everything in the
// CPU is clocked on the same rising edge.
//
// The RAM is synchronous: MAR loads at the end of one cycle, the RAM reads during
// the next (T0W, T5W), and MDR loads at the end of the one after that.
//
// The ALU works from registers: Y holds operand A and RB operand B, and T4E is the
// cycle the ALU gets to itself. The bus and the ALU are never in one timing path.
module Control_Unit (
	//External inputs
	input clock, reset, stop,

	//From instruction register
	input [31:0] IR,

	//High in the cycle a MUL or DIV result is ready
	input ALU_done,

	//External outputs
	output clear, Run,

	//Datapath registers on to the bus
	output reg PC_select_c, MDR_select_c, InPort_select_c, HI_select_c,
	output reg LO_select_c, ZHI_select_c, ZLO_select_c,

	//Register File
	output reg Gra, Grb, Grc, Rin, Rout, BAout,

	//In conditions for registers
	output reg PC_select_c_write, MDR_select_c_write, MAR_select_c_write, InPort_select_c_write,
	output reg OutPort_select_c_write, HI_select_c_write, LO_select_c_write, ZHI_select_c_write,
	output reg ZLO_select_c_write, IR_select_c_write, RY_select_c_write, RB_select_c_write,

	//ALU operations
	output AND_select_c, OR_select_c, ADD_select_c, SUB_select_c, MUL_select_c, DIV_select_c,
	output SHR_select_c, SHRA_select_c, SHL_select_c, ROR_select_c, ROL_select_c, NEG_select_c, NOT_select_c,
	output reg immediate_select_c,
	output reg ALU_start,

	//Memory
	output reg RAM_write, MDR_read,

	//Program counter
	output reg INCPC_select_c, branch_select_c,

	//CON_FF
	output reg CON_enable
);

//Opcodes, IR[31:27]
localparam LD   = 5'b00000, LDI  = 5'b00001, ST   = 5'b00010, ADD  = 5'b00011, SUB  = 5'b00100;
localparam AND  = 5'b00101, OR   = 5'b00110, ROR  = 5'b00111, ROL  = 5'b01000, SHR  = 5'b01001;
localparam SHRA = 5'b01010, SHL  = 5'b01011, ADDI = 5'b01100, ANDI = 5'b01101, ORI  = 5'b01110;
localparam DIV  = 5'b01111, MUL  = 5'b10000, NEG  = 5'b10001, NOT  = 5'b10010, BR   = 5'b10011;
localparam JAL  = 5'b10100, JR   = 5'b10101, IN   = 5'b10110, OUT  = 5'b10111, MFLO = 5'b11000;
localparam MFHI = 5'b11001, HALT = 5'b11011; //nop is 5'b11010; undefined opcodes also do nothing

//States
localparam T0 = 4'd0, T0W = 4'd1, T1 = 4'd2, T2 = 4'd3, T3 = 4'd4, T4 = 4'd5, T4E = 4'd6;
localparam T5 = 4'd7, T5W = 4'd8, T6 = 4'd9, T7 = 4'd10, HALTED = 4'd11, T4W = 4'd12;

reg [3:0] present_state, next_state;
initial present_state = T0;

always @(posedge clock) begin
	if (reset) present_state <= T0;
	else present_state <= next_state;
end

assign clear = reset;
assign Run = (present_state != HALTED);

wire [4:0] op = IR[31:27];

//The one-hot ALU operation of the current instruction, gated on by alu_enable
reg [12:0] alu_op;
reg alu_enable;
always @(*) begin
	case (op)
		AND, ANDI: alu_op = 13'b0000000000001;
		OR, ORI:   alu_op = 13'b0000000000010;
		SUB:       alu_op = 13'b0000000001000;
		MUL:       alu_op = 13'b0000000010000;
		DIV:       alu_op = 13'b0000000100000;
		SHR:       alu_op = 13'b0000001000000;
		SHRA:      alu_op = 13'b0000010000000;
		SHL:       alu_op = 13'b0000100000000;
		ROR:       alu_op = 13'b0001000000000;
		ROL:       alu_op = 13'b0010000000000;
		NEG:       alu_op = 13'b0100000000000;
		NOT:       alu_op = 13'b1000000000000;
		default:   alu_op = 13'b0000000000100; //add, addi and address calculation
	endcase
end
assign {NOT_select_c, NEG_select_c, ROL_select_c, ROR_select_c, SHL_select_c, SHRA_select_c, SHR_select_c,
        DIV_select_c, MUL_select_c, SUB_select_c, ADD_select_c, OR_select_c, AND_select_c} = alu_op & {13{alu_enable}};

always @(*) begin
	// Default: Deassert all signals
	{PC_select_c, MDR_select_c, InPort_select_c, HI_select_c, LO_select_c, ZHI_select_c, ZLO_select_c} = 7'b0;
	{Gra, Grb, Grc, Rin, Rout, BAout} = 6'b0;
	{PC_select_c_write, MDR_select_c_write, MAR_select_c_write, InPort_select_c_write} = 4'b0;
	{OutPort_select_c_write, HI_select_c_write, LO_select_c_write, ZHI_select_c_write} = 4'b0;
	{ZLO_select_c_write, IR_select_c_write, RY_select_c_write, RB_select_c_write} = 4'b0;
	{alu_enable, immediate_select_c, ALU_start} = 3'b0;
	{RAM_write, MDR_read, INCPC_select_c, branch_select_c, CON_enable} = 5'b0;
	next_state = T0; //the last step of every instruction returns to fetch

	case (present_state)
		//Instruction fetch
		T0: begin //PC -> MAR, PC + 1. stop takes effect here, between instructions.
			if (stop) next_state = HALTED;
			else begin
				PC_select_c = 1; MAR_select_c_write = 1; INCPC_select_c = 1;
				next_state = T0W;
			end
		end
		T0W: next_state = T1;
		T1: begin MDR_read = 1; MDR_select_c_write = 1; next_state = T2; end
		T2: begin MDR_select_c = 1; IR_select_c_write = 1; next_state = T3; end

		//T3 up to possibly T7 are different for each instruction.
		T3: case (op)
			LD, LDI, ST: begin //base register -> Y; R0 as base means 0
				Grb = 1; BAout = 1; RY_select_c_write = 1; next_state = T4;
			end
			ADD, SUB, AND, OR, ROR, ROL, SHR, SHRA, SHL, ADDI, ANDI, ORI: begin //Rb -> Y
				Grb = 1; Rout = 1; RY_select_c_write = 1; next_state = T4;
			end
			MUL, DIV: begin //Ra -> Y
				Gra = 1; Rout = 1; RY_select_c_write = 1; next_state = T4;
			end
			NEG, NOT: begin //these need only one operand
				Grb = 1; Rout = 1; RB_select_c_write = 1; next_state = T4E;
			end
			BR:  begin Gra = 1; Rout = 1; CON_enable = 1; next_state = T4; end
			JAL: begin PC_select_c = 1; Grb = 1; Rin = 1; next_state = T4; end //the link register is Rb
			JR:  begin Gra = 1; Rout = 1; PC_select_c_write = 1; end
			IN:  begin InPort_select_c_write = 1; next_state = T4; end
			OUT: begin Gra = 1; Rout = 1; OutPort_select_c_write = 1; end
			MFLO: begin LO_select_c = 1; Gra = 1; Rin = 1; end
			MFHI: begin HI_select_c = 1; Gra = 1; Rin = 1; end
			HALT: next_state = HALTED;
			default: ;
		endcase

		T4: case (op)
			LD, LDI, ST, ADDI, ANDI, ORI: begin
				immediate_select_c = 1; RB_select_c_write = 1; next_state = T4E;
			end
			ADD, SUB, AND, OR, ROR, ROL, SHR, SHRA, SHL: begin
				Grc = 1; Rout = 1; RB_select_c_write = 1; next_state = T4E;
			end
			MUL, DIV: begin
				Grb = 1; Rout = 1; RB_select_c_write = 1; next_state = T4E;
			end
			BR:  branch_select_c = 1; //taken only if CON_FF is set
			JAL: begin Gra = 1; Rout = 1; PC_select_c_write = 1; end
			IN:  begin InPort_select_c = 1; Gra = 1; Rin = 1; end
			default: ;
		endcase

		T4E: begin
			alu_enable = 1;
			if (op == MUL || op == DIV) begin ALU_start = 1; next_state = T4W; end
			else begin ZLO_select_c_write = 1; next_state = T5; end
		end

		T4W: begin //wait for the multiplier or divider
			alu_enable = 1;
			ZLO_select_c_write = ALU_done; ZHI_select_c_write = ALU_done;
			next_state = ALU_done ? T5 : T4W;
		end

		T5: case (op)
			LD:  begin ZLO_select_c = 1; MAR_select_c_write = 1; next_state = T5W; end
			ST:  begin ZLO_select_c = 1; MAR_select_c_write = 1; next_state = T6; end
			MUL, DIV: begin ZLO_select_c = 1; LO_select_c_write = 1; next_state = T6; end
			default: begin ZLO_select_c = 1; Gra = 1; Rin = 1; end
		endcase

		T5W: next_state = T6;

		T6: case (op)
			LD:  begin MDR_read = 1; MDR_select_c_write = 1; next_state = T7; end
			ST:  begin Gra = 1; Rout = 1; MDR_select_c_write = 1; next_state = T7; end
			default: begin ZHI_select_c = 1; HI_select_c_write = 1; end //MUL, DIV
		endcase

		T7: if (op == ST) RAM_write = 1;
		    else begin MDR_select_c = 1; Gra = 1; Rin = 1; end //LD

		HALTED: next_state = HALTED;
		default: ;
	endcase
end
endmodule
