// Multi-cycle control unit.
// The next state and every control signal are pure functions of the current state
// and the instruction, so there are no latches and no delays. Everything in the
// CPU is clocked on the same rising edge.
//
// The steps T0 to T7 are those in the ELEC 374 handouts. The one liberty, which the
// handout allows, is a separate PC incrementer: PC + 1 happens in T0, not through Z.
//
// This works with a synchronous RAM because the RAM takes its address (and, for st,
// its data) from the bus in the same cycle MAR (and MDR) load, so read data is ready
// in the very next step. mul and div hold T4 until their result is ready: one extra
// cycle for mul and 33 for div.
module Control_Unit (
	//External inputs
	input clock, reset, stop,

	//From instruction register
	input [31:0] IR,
	//Opcode in MDR, one step before it reaches IR
	input [4:0] fetched_op,

	//High in the cycle a MUL or DIV result is ready
	input ALU_done,

	//Branch condition, stored in T3
	input CON_FF,

	//External outputs
	output clear,
	output reg Run,

	//Datapath registers on to the bus
	output reg PC_select_c, MDR_select_c, InPort_select_c, HI_select_c,
	output reg LO_select_c, ZHI_select_c, ZLO_select_c,

	//Register File
	output reg Gra, Grb, Grc, Rin, Rout, BAout,

	//In conditions for registers
	output reg PC_select_c_write, MDR_select_c_write, MAR_select_c_write, InPort_select_c_write,
	output reg OutPort_select_c_write, HI_select_c_write, LO_select_c_write, ZHI_select_c_write,
	output reg ZLO_select_c_write, IR_select_c_write, RY_select_c_write,

	//ALU operations
	output AND_select_c, OR_select_c, ADD_select_c, SUB_select_c, MUL_select_c, DIV_select_c,
	output SHR_select_c, SHRA_select_c, SHL_select_c, ROR_select_c, ROL_select_c, NEG_select_c, NOT_select_c,
	output reg immediate_select_c,
	output reg ALU_start,

	//Memory
	output reg RAM_write, MDR_read,

	//Program counter
	output reg INCPC_select_c,

	//CON_FF
	output reg CON_enable
);

//Opcodes, IR[31:27]
localparam LD   = 5'b00000, LDI  = 5'b00001, ST   = 5'b00010, ADD  = 5'b00011, SUB  = 5'b00100;
localparam AND  = 5'b00101, OR   = 5'b00110, ROR  = 5'b00111, ROL  = 5'b01000, SHR  = 5'b01001;
localparam SHRA = 5'b01010, SHL  = 5'b01011, ADDI = 5'b01100, ANDI = 5'b01101, ORI  = 5'b01110;
localparam DIV  = 5'b01111, MUL  = 5'b10000, NEG  = 5'b10001, NOT  = 5'b10010, BR   = 5'b10011;
localparam JAL  = 5'b10100, JR   = 5'b10101, IN   = 5'b10110, OUT  = 5'b10111, MFLO = 5'b11000;
localparam MFHI = 5'b11001, NOP  = 5'b11010, HALT = 5'b11011;
//Undefined opcodes (above HALT) do nothing, like nop.

//The same steps as the original design
localparam T0 = 3'd0, T1 = 3'd1, T2 = 3'd2, T3 = 3'd3, T4 = 3'd4, T5 = 3'd5, T6 = 3'd6, T7 = 3'd7;

reg [2:0] present_state, next_state;
reg alu_busy; //high while T4 waits for mul or div
reg halt; //set by the halt instruction, or by stop between instructions
initial begin
	present_state = T0;
	Run = 1'b1;
	alu_busy = 1'b0;
end

always @(posedge clock) begin
	if (reset) begin
		present_state <= T0;
		Run <= 1'b1;
		alu_busy <= 1'b0;
	end
	else begin
		alu_busy <= ALU_start | (alu_busy & ~ALU_done);
		present_state <= next_state;
		if (halt) Run <= 1'b0;
	end
end

assign clear = reset;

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
	{ZLO_select_c_write, IR_select_c_write, RY_select_c_write} = 3'b0;
	{alu_enable, immediate_select_c, ALU_start} = 3'b0;
	{RAM_write, MDR_read, INCPC_select_c, CON_enable} = 4'b0;
	halt = 1'b0;
	next_state = T0; //the last step of every instruction returns to fetch

	case (present_state)
		//Instruction fetch
		T0: if (stop) halt = Run;
		    else if (Run) begin //PC -> MAR and RAM address, PC + 1
				PC_select_c = 1; MAR_select_c_write = 1; INCPC_select_c = 1;
				next_state = T1;
			end
		T1: begin MDR_read = 1; MDR_select_c_write = 1; next_state = T2; end
		T2: begin //MDR -> IR. nop ends here, so look at the opcode as it arrives.
			MDR_select_c = 1; IR_select_c_write = 1;
			next_state = (fetched_op > HALT || fetched_op == NOP) ? T0 : T3;
		end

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
				Grb = 1; Rout = 1; alu_enable = 1; ZLO_select_c_write = 1; next_state = T4;
			end
			BR:  begin Gra = 1; Rout = 1; CON_enable = 1; next_state = T4; end
			JAL: begin PC_select_c = 1; Grb = 1; Rin = 1; next_state = T4; end //the link register is Rb
			JR:  begin Gra = 1; Rout = 1; PC_select_c_write = 1; end
			IN:  begin InPort_select_c_write = 1; next_state = T4; end
			OUT: begin Gra = 1; Rout = 1; OutPort_select_c_write = 1; end
			MFLO: begin LO_select_c = 1; Gra = 1; Rin = 1; end
			MFHI: begin HI_select_c = 1; Gra = 1; Rin = 1; end
			default: halt = 1'b1; //HALT
		endcase

		T4: case (op)
			LD, LDI, ST, ADDI, ANDI, ORI: begin
				immediate_select_c = 1; alu_enable = 1; ZLO_select_c_write = 1; next_state = T5;
			end
			ADD, SUB, AND, OR, ROR, ROL, SHR, SHRA, SHL: begin
				Grc = 1; Rout = 1; alu_enable = 1; ZLO_select_c_write = 1; next_state = T5;
			end
			MUL, DIV: begin //start in the first cycle, then hold T4 until the result goes into Z
				Grb = 1; Rout = 1; alu_enable = 1;
				ALU_start = ~alu_busy;
				ZLO_select_c_write = ALU_done; ZHI_select_c_write = ALU_done;
				next_state = ALU_done ? T5 : T4;
			end
			BR:  begin PC_select_c = 1; RY_select_c_write = 1; next_state = T5; end
			JAL: begin Gra = 1; Rout = 1; PC_select_c_write = 1; end
			IN:  begin InPort_select_c = 1; Gra = 1; Rin = 1; end
			default: begin ZLO_select_c = 1; Gra = 1; Rin = 1; end //NEG, NOT
		endcase

		T5: case (op)
			LD:  begin ZLO_select_c = 1; MAR_select_c_write = 1; next_state = T6; end
			ST:  begin ZLO_select_c = 1; MAR_select_c_write = 1; next_state = T6; end
			MUL, DIV: begin ZLO_select_c = 1; LO_select_c_write = 1; next_state = T6; end
			BR:  begin //PC already points at the next instruction, so this is PC + 1 + C
				immediate_select_c = 1; alu_enable = 1; ZLO_select_c_write = 1; next_state = T6;
			end
			default: begin ZLO_select_c = 1; Gra = 1; Rin = 1; end
		endcase

		T6: case (op)
			LD:  begin MDR_read = 1; MDR_select_c_write = 1; next_state = T7; end
			ST:  begin Gra = 1; Rout = 1; MDR_select_c_write = 1; RAM_write = 1; end
			BR:  begin ZLO_select_c = 1; PC_select_c_write = CON_FF; end
			default: begin ZHI_select_c = 1; HI_select_c_write = 1; end //MUL, DIV
		endcase

		T7: begin MDR_select_c = 1; Gra = 1; Rin = 1; end //LD
	endcase
end
endmodule
