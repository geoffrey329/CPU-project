`timescale 1ns/10ps
module Control_Unit (
	//Extrernal intputs
	input clock, reset, stop,
	
	//From instruction register
	input [31:0] IR,
	//For branch instruction.
	input CON_FF,
	//Extrernal outputs
	output reg clear, Run,
	
	//Datapath Registers
	output reg PC_select_c, MDR_select_c, InPort_select_c, HI_select_c,
	output reg LO_select_c, ZHI_select_c, ZLO_select_c, IR_select_c,
	
	//Register File
	output reg Gra, Grb, Grc, Rin, Rout, BAout,
	
	//In conditions for registers
	output reg PC_select_c_write, MDR_select_c_write, MAR_select_c_write, InPort_select_c_write,
	output reg OutPort_select_c_write, HI_select_c_write, LO_select_c_write, ZHI_select_c_write,
	output reg ZLO_select_c_write, IR_select_c_write, RY_select_c_write,
	
	//ALU operations
	output reg AND_select_c, OR_select_c, ADD_select_c, SUB_select_c, MUL_select_c, DIV_select_c,
	output reg SHR_select_c, SHRA_select_c, SHL_select_c, ROR_select_c, ROL_select_c, NEG_select_c, NOT_select_c,
	output reg immediate_select_c,
	
	//Read signals
	output reg RAM_read, RAM_write, MDR_read,
	
	//Increment
	output reg INCPC_select_c,
	
	//CON_FF
	output reg  CON_enable
);

parameter T0 = 3'b000, T1 = 3'b001, T2 = 3'b010, T3 = 3'b011 ,T4 = 3'b100, T5 = 3'b101, T6 = 3'b110, T7 = 3'b111;
//State parameters
parameter AND               = 13'b0000000000001;
parameter OR                = 13'b0000000000010;
parameter ADD               = 13'b0000000000100;
parameter SUB               = 13'b0000000001000;
parameter MUL               = 13'b0000000010000;
parameter DIV               = 13'b0000000100000;
parameter SHIFTRIGHTLOGIC   = 13'b0000001000000;
parameter SHIFTRIGHTARITH   = 13'b0000010000000;
parameter SHIFTLEFTLOGIC    = 13'b0000100000000;
parameter ROTATERIGHT       = 13'b0001000000000;
parameter ROTATELEFT        = 13'b0010000000000;
parameter NEG               = 13'b0100000000000;
parameter NOT               = 13'b1000000000000;

reg [2:0] present_state;

//Instruction reg
wire [31:0] IR_control;

assign IR_control = IR;

//Wire for halt detection

reg Halt_detected;

//initial state is at T0.
initial begin 
	present_state <= T0;
	RAM_read <= 1'b0;
	RAM_write <= 1'b0;
end

always @(posedge clock, posedge reset) begin
	if (reset == 1'b1) begin
		present_state <= T0;
		clear <= 1'b1;
		Run <= 1'b1;
	end
	else begin
		Run <= Run & ~(Halt_detected | stop);//check if stop or halt have been applied during previous stage.
		clear <= 1'b0;
		#2
		if (Run == 1'b1) begin
			case(present_state)
				//Instruction fetch in T0 to T2 always happens for all instructions
				
				T0: present_state <= T1;
				T1: present_state <= T2;
				T2: begin
					 case (IR_control[31:27])
						 //All but one instruction make it to T3.
						 5'b00000, 5'b00001, 5'b00010, 5'b00011, 5'b00100, 5'b00101, 
						 5'b00110, 5'b00111, 5'b01000, 5'b01001, 5'b01010, 5'b01011, 
						 5'b01100, 5'b01101, 5'b01110, 5'b01111, 5'b10000, 5'b10001, 
						 5'b10010, 5'b10011, 5'b10100, 5'b10101, 5'b10110, 5'b10111, 
						 5'b11000, 5'b11001, 5'b11011: present_state <= T3;
						 //Nop returns to T0 after T2.
						 5'b11010: present_state <= T0; 
						 //If incorrect opcode shows up go to 0 fetch next instruction.
						 default present_state <= T0;
					 endcase
					 end
				T3: begin
					 case (IR_control[31:27])
						 //Lose 2 more instructions. 
						 5'b00000, 5'b00001, 5'b00010, 5'b00011, 5'b00100, 5'b00101, 
						 5'b00110, 5'b00111, 5'b01000, 5'b01001, 5'b01010, 5'b01011, 
						 5'b01100, 5'b01101, 5'b01110, 5'b01111, 5'b10000, 5'b10001, 
						 5'b10010, 5'b10100, 5'b10110, 5'b10111 : present_state <= T4;
						 //jr,halt only make it to T3, return to T0 on the next state.
						 5'b10101, 5'b11011: present_state <= T0;
						 default: present_state <= T0;
					 endcase
					 end
				T4: begin
					 case (IR_control[31:27])
						 //Instructions that make it to T5
						 5'b00000, 5'b00001, 5'b00010, 5'b00011, 5'b00100, 5'b00101, 
						 5'b00110, 5'b00111, 5'b01000, 5'b01001, 5'b01010, 5'b01011, 
						 5'b01100, 5'b01101, 5'b01110, 5'b01111, 5'b10000: present_state <= T5;
						 //neg, not, jal, in, out, mfhi, mflo are 5 step make it to T4, return to T0 after.
						 5'b10001,5'b10010,5'b10100, 5'b10110, 5'b10111, 5'b11000, 5'b11001: present_state <= T0;
						 default: present_state <= T0;
					 endcase
					 end
				T5: begin
					 case (IR_control[31:27])
						 //Instructions that make it to T6
						 5'b00000, 5'b00010,  5'b01111, 5'b10000: present_state <= T6;
						 //ldi, add, sub, and, or, ror, rol, shr, shra, shl, addi, andi, ori
						 5'b00001,5'b00011, 5'b00100, 5'b00101, 5'b00110, 5'b00111, 
						 5'b01000, 5'b01001, 5'b01010, 5'b01011, 5'b01100, 5'b01101, 5'b01110: present_state <= T0;
						 default: present_state <= T0;
					 endcase
					 end
				T6: begin
					 case (IR_control[31:27])
						//Instructions that make it to T7
						5'b00000,5'b01111, 5'b10000: present_state <= T7;
						//mul,div,branch??
						5'b00010: present_state <= T0;
						default: present_state <= T0;
					 endcase
					 end
				T7:begin
					present_state <= T0;
					end
				default: present_state <= T0;
			endcase
		end
	end
end
	
// ... (Keep the existing module header and parameter definitions)

always @(present_state) begin
    // Default: Deassert all signals
	 {PC_select_c, MDR_select_c, InPort_select_c, HI_select_c, LO_select_c, ZHI_select_c, 
     ZLO_select_c, IR_select_c, Gra, Grb, Grc, Rin, Rout, PC_select_c_write, MDR_select_c_write, 
     MAR_select_c_write, InPort_select_c_write, OutPort_select_c_write, HI_select_c_write, 
     LO_select_c_write, ZHI_select_c_write, ZLO_select_c_write, IR_select_c_write, RY_select_c_write, 
     AND_select_c, OR_select_c, ADD_select_c, SUB_select_c, MUL_select_c, DIV_select_c, SHR_select_c, 
     SHRA_select_c, SHL_select_c, ROR_select_c, ROL_select_c, NEG_select_c, NOT_select_c, immediate_select_c, MDR_read, INCPC_select_c, CON_enable, BAout, Halt_detected} = 0; 
     /*RAM_read, RAM_write??*/ //Maybe remove RAM_write RAM_read here needs postive clock edge? Assert these to 0 seperately
    case(present_state)
        //Instruction Fetch T0-T2
        T0: begin // T0: PC -> MAR, Increment PC
            PC_select_c = 1; 
				MAR_select_c_write = 1;
				RAM_read = 1;
				//Increment PC counter with 1
				INCPC_select_c = 1; 
				PC_select_c_write = 1;
				RAM_write = 0;//Used for store purposes
        end

        T1: begin // T1: Read memory into MDR, update PC
            MDR_read = 1; 
				MDR_select_c_write = 1; 
				RAM_read = 0;//Ram uses pos edge to allow for stuff to be steady
				MDR_select_c = 1; 
				#7;

				IR_select_c_write = 1;//let MDR capture bus.
				#5;
        end

        T2: begin // T2: MDR -> IR
            /*MDR_select_c = 1; 
				IR_select_c_write = 1;//let MDR capture bus.*/ //do nothing here let state change.
        end

        //T3 up to possibly T7 are different for each instruction.
        T3: begin
            case(IR_control[31:27])
         // R-Format (add, sub, and, or, etc.)
					 5'b00000, 5'b00001,5'b00010: begin // ldi,st, has baout
                    Grb = 1; 
                    BAout = 1; //send all 0's to RY
                    RY_select_c_write = 1;
                end
                5'b00011,5'b00100,5'b00101,5'b00110,5'b00111,5'b01000,5'b01001,5'b01010,5'b01011,5'b01100,5'b01101,5'b01110: begin // ld,add,sub,and,or,ror,rol,shr,shra,shl,addi,andi,ori,
                    Grb = 1; 
                    Rout = 1; 
                    RY_select_c_write = 1; // Load Rb into Y
                end
					 5'b10000,5'b01111: begin //mul,div, has Gra first
                    Gra = 1; 
                    Rout = 1; 
                    RY_select_c_write = 1;
                end
			//Not and neg only need one plus ALU.
                5'b10001: begin //neg
                    Grb = 1; 
                    Rout = 1;
						  NEG_select_c = 1;
                    ZLO_select_c_write = 1;
                end
					 5'b10010: begin //not
                    Grb = 1; 
                    Rout = 1;
						  NOT_select_c = 1;
                    ZLO_select_c_write = 1;
                end
			//Jal and JR 
                5'b10100: begin//jal, use Gra PC_select_c_write ============= fix to find out how to select_c R8 without it in register.
						  PC_select_c = 1; //let PC capture the bus
                    Grb = 1; 
                    Rin = 1;

                end
					 
					 5'b10101: begin//jr, uses Gra Pc_select_c
                    Gra = 1; 
                    Rout = 1; 
                    PC_select_c_write = 1;
                end

         // Branch
                5'b10011: begin // brzr, brnz, etc.
                    Gra = 1; Rout = 1; CON_enable = 1; 
						  #2
						  if(CON_FF) begin
								PC_select_c_write = 1; INCPC_select_c = 1;
						  end
                end
			//IN, OUT, MFLO, MFHI
					 5'b10110: begin//in, has rin
                    InPort_select_c_write = 1;
						  Gra = 1;
						  Rin = 1;
                end
					 5'b10111: begin//out, has rout
						  Gra = 1;
						  Rout = 1; 
                    OutPort_select_c_write = 1;//delay to let Ra capture the bus.
						  
                end
					 5'b11000: begin//mflo, has lo_select_c 
                    LO_select_c = 1; 
						  Gra = 1; 
						  Rin = 1;
                end
					 5'b11001: begin//mfHI, has hi_select_c
                    HI_select_c = 1; 
						  Gra = 1;
						  Rin = 1;
                end
					 5'b11011: begin//HALT
                    Halt_detected = 1'b1;
                end
			//Halt sets run to 0. Control unit should stop here.
                default: Halt_detected = 1'b1; //Halt instruction
            endcase
        end

        T4: begin
            case(IR_control[31:27])
         //Address calculators plus load and store.   
                5'b00000, 5'b00001, 5'b00010, 5'b01100: begin //ldi, st, ld, addi, both have add and immediate.
                    immediate_select_c = 1; 
						  ADD_select_c = 1; 
						  ZLO_select_c_write = 1; 
						  ZHI_select_c_write = 1;
                end
         //R format plus some I format
                5'b00011: begin // ADD
                    Grc = 1; Rout = 1; ADD_select_c = 1; ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b00100: begin // SUB
                    Grc = 1; Rout = 1; SUB_select_c = 1; ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b00101: begin // AND
                    Grc = 1; Rout = 1; AND_select_c = 1; ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b00110: begin // OR
                    Grc = 1; Rout = 1;  OR_select_c = 1;  ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b00111: begin // ROR
                    Grc = 1; Rout = 1;  ROR_select_c = 1;  ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b01000: begin // ROL
                    Grc = 1; Rout = 1;  ROL_select_c = 1;  ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b01001: begin // SHR
                    Grc = 1; Rout = 1;  SHR_select_c = 1;  ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b01010: begin // SHRA
                    Grc = 1; Rout = 1;  SHRA_select_c = 1;  ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b01011: begin // SHL
                    Grc = 1; Rout = 1;  SHL_select_c = 1;  ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b01101: begin // ANDI
                    immediate_select_c = 1;  AND_select_c = 1;  ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b01110: begin // ORI
                    immediate_select_c = 1;  OR_select_c = 1;  ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
			//More I format
                5'b01111: begin // DIV
                    Grb = 1; Rout = 1;  DIV_select_c = 1; ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b10000: begin // MUL
                    Grb = 1; Rout = 1;  MUL_select_c = 1; ZLO_select_c_write = 1; ZHI_select_c_write = 1;
                end
					 5'b10001, 5'b10010: begin // NEG, not
                   ZLO_select_c = 1;  //let ZLO capture the bus. 
						 Gra = 1; 
						 Rin = 1; 
                end
			// Jal 	 
					 5'b10100: begin // JAL
                    Gra = 1; Rout = 1;  PC_select_c_write = 1;
                end
			// IN, OUT, MFHI, MFLO	 
					 5'b10110: begin // IN
                    Gra = 1; Rin = 1;InPort_select_c = 1;
                end
					 5'b10111: begin // OUT
                    Gra = 1; Rout = 1; OutPort_select_c_write = 1;
                end
					 default: Halt_detected = 1'b1;
            endcase
        end

        T5: begin
            case(IR_control[31:27])
		  //R-format
                5'b00001, 5'b00011, 5'b00100, 5'b00101, 5'b00110, 5'b00111, 5'b01000, 5'b01001, 5'b01010, 5'b01011, 5'b01100, 5'b01101, 5'b01110: begin // LDI,ADD,SUB,AND,OR,ROR,ROL,SHR,SHRA,SHL 
                    ZLO_select_c = 1; Gra = 1; Rin = 1;
                end
                5'b00000: begin // LD
                    ZLO_select_c = 1; MAR_select_c_write = 1; RAM_read = 1; //set to 0 in next step.
                end
                5'b00010: begin // ST
                    ZLO_select_c = 1; MAR_select_c_write = 1;
                end
		 //I format
                5'b01111,5'b10000: begin // MUL,DIV
                    ZLO_select_c = 1; MAR_select_c_write = 1;
                end
					 default: Halt_detected = 1'b1;
            endcase
        end

        T6: begin
            // Multi-cycle instructions (e.g., mul/div finalize HI/LO)
            case(IR_control[31:27])
                5'b00000: begin //LD
                    MDR_read = 1; MDR_select_c_write = 1; RAM_read = 0; //turn off ram from previous step.
                end
                5'b00010: begin //ST
                    Gra = 1; Rout = 1; MDR_select_c_write = 1; RAM_write = 1; //Will write at the rising edge of the next step.
                end
					 5'b01111,5'b10000: begin //DIV, MUL
                    ZHI_select_c = 1; HI_select_c_write = 1;
                end
					 default: Halt_detected = 1'b1;
            endcase
        end
		  
        T7: begin
		      case(IR_control[31:27])
				    5'b00000: begin //LD
                    MDR_select_c = 1; Gra = 1; Rin = 1; //turn off ram from previous step.
                end
             
				    5'b01111,5'b10000: begin //DIV, MUL
                    ZLO_select_c = 1; LO_select_c_write = 1;
                end
				    default: Halt_detected = 1'b1;
				endcase	 
        end
    endcase
end
endmodule


