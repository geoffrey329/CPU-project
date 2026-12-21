module datapath(

input clk, clr,


//REGISTERS

	//Writing data from registers on to the bus (select)
input PC_select,
input MDR_select,
input InPort_select,
input HI_select,
input LO_select,
input ZHI_select,
input ZLO_select,
input IR_select,

	//Writing data to register from the bus (select)
input PC_select_write,
input MDR_select_write,
input MAR_select_write,
input InPort_select_write,
input OutPort_select_write,
input HI_select_write,
input LO_select_write,
input ZHI_select_write,
input ZLO_select_write,
input IR_select_write,
input RY_select_write,

	//Enable signal to allow data to be written to the Register File (select)
//input RF_enable,


//ALU

	//ALU operations (select)
input AND_select,
input OR_select,
input ADD_select,
input SUB_select,
input MUL_select,
input DIV_select,
input SHR_select,
input SHRA_select,
input SHL_select,
input ROR_select,
input ROL_select,
input NEG_select,
input NOT_select,


//PC

	//Control of incrementing PC (select)
input INCPC_select,


//DATA INPUTS AND OUTPUTS

	//Data from I/O (data)
input [31:0] IO_data_in,
output wire [31:0] IO_data_out,

	//Data from RAM and to MDR (data)
input [31:0] RAM_data_MDR,
output wire [31:0] MDR_data_RAM,

	//Address for RAM storage (address)
output wire [8:0] MAR_address, 

	//Enabling a read from MDR (select)
input MDR_read,

//IMMEDIATES

	//Input to multiplexer choosing between bus data or immediate data for ALU (select)
input immediate_select,

	//Immediate being used for ALU operations if chosen (data)

output wire [31:0] IR_out,
//selectEncode 

	//C sign extend signal to put on the bus (select)
input c_sign_select,

	//selectEncode logic (select)
input Gra,
input Grb,
input Grc,
input Rin,
input Rout,
input BAout,

//RAM
input RAM_write,
input RAM_read,
//Conff
input CON_enable,
output CON_FF
);

//INTERNAL WIRES

	//WIRES FOR selectEncode MODULE

		//Select and Encode internal wire back to the bus (data)
wire [31:0] selectEncode_bus;

		//Interal wires for Register File to place data on the bus (select)
wire R0_select, R1_select, R2_select, R3_select, R4_select, R5_select, R6_select, R7_select, R8_select;
wire R9_select, R10_select, R11_select, R12_select, R13_select, R14_select, R15_select;

		//Output Wires from Register File going to the Bus Module (data)
wire [31:0] R0_bus, R1_bus, R2_bus, R3_bus, R4_bus, R5_bus, R6_bus, R7_bus;
wire [31:0] R8_bus, R9_bus, R10_bus, R11_bus, R12_bus, R13_bus, R14_bus, R15_bus;

wire R0_write, R1_write, R2_write, R3_write, R4_write, R5_write, R6_write, R7_write;
wire R8_write, R9_write, R10_write, R11_write, R12_write, R13_write, R14_write, R15_write;

		//Interal wires for register file selecting what register to write to (address)
wire [3:0] RF_write;


	//WIRES FOR ALU MODULE
	
		//Data wires as inputs to ALU (data)
wire [31:0] bus_RY, RY_ALU_A, Mux_ALU_B;

		//Data wires as outputs from ALU (data)
wire [31:0] ALU_C_ZHI, ALU_C_ZLO;

wire ALU_carry;


	//WIRES FOR REGISTER OUTPUTS (data)
wire [31:0] PC_bus, MDR_out, HI_bus, LO_bus, ZHI_bus, ZLO_bus, IR_bus, InPort_bus;


	//WIRE FROM BUS TO OTHER MODULES (data)
wire [31:0] bus_out;

	//WIRES FOR RAM MODULE
	
		//RAM data out



//IMMEDIATE BEHAVIORAL
wire [31:0] immediate_data;

	//2-1 Multiplexing immediate data and bus data
	
reg [31:0] temp_b;
always @(*) begin
	temp_b = 32'b0;
	temp_b = (immediate_select == 1'b1) ? immediate_data : bus_out;
end
assign Mux_ALU_B = temp_b;


//BAout on R0, send out 0's if R0 is high.

//CONFF
wire CONFF_result;
assign CON_FF = CONFF_result;
//Control unit
assign IR_out = IR_bus;
//MODULES

	//REGISTERS removed RF_enable
register_file register_file(

clk, clr, BAout, bus_out, R0_write, R1_write, R2_write, R3_write, R4_write, R5_write, R6_write, R7_write,
 R8_write, R9_write, R10_write, R11_write, R12_write, R13_write, R14_write, R15_write, 
  R0_bus, R1_bus, R2_bus, R3_bus, R4_bus, R5_bus,
 R6_bus, R7_bus, R8_bus, R9_bus, R10_bus, R11_bus, R12_bus, R13_bus, R14_bus, R15_bus

);

Program_Counter PC(

.clock(clk), .clear(clr), .INCPC(INCPC_select), .PCSel(PC_select_write), 
.PC_in(bus_out), .PC(PC_bus),.immediate(immediate_data),.Conff_result(CONFF_result)

);

MDR mdr(

.clk(clk), .clr(clr), .read(MDR_read), .MDR_en(MDR_select_write), 
.BusMuxOut(bus_out), .Mdatain(RAM_data_MDR), .MDR_out(MDR_data_RAM)

);

MAR MAR(

	.clk(clk),
	.clr(clr),
	
	.enable(MAR_select_write),
	
	.data_in(bus_out),
	.data_out(MAR_address)

);


register InPort(clk, clr, InPort_select_write, IO_data_in, InPort_bus);

//OUTPORT BUS IS NOTHING
register OutPort(clk, clr, OutPort_select_write, bus_out, IO_data_out);

register HI(clk, clr, HI_select_write, bus_out, HI_bus);
register LO(clk, clr, LO_select_write, bus_out, LO_bus);
register ZHI(clk, clr, ZHI_select_write, ALU_C_ZHI, ZHI_bus);
register ZLO(clk, clr, ZLO_select_write, ALU_C_ZLO, ZLO_bus);
register RY(clk, clr, RY_select_write, bus_out, RY_ALU_A);
register IR(clk, clr, IR_select_write, bus_out, IR_bus);


	//BUS
bus bus(

.clk(clk),
.clr(clr),

.R0_mux(R0_bus),
.R1_mux(R1_bus),
.R2_mux(R2_bus),
.R3_mux(R3_bus),
.R4_mux(R4_bus),
.R5_mux(R5_bus),
.R6_mux(R6_bus),
.R7_mux(R7_bus),
.R8_mux(R8_bus),
.R9_mux(R9_bus), 
.R10_mux(R10_bus), 
.R11_mux(R11_bus),
.R12_mux(R12_bus),
.R13_mux(R13_bus), 
.R14_mux(R14_bus), 
.R15_mux(R15_bus), 

.R0_select(R0_select),
.R1_select(R1_select),
.R2_select(R2_select),
.R3_select(R3_select),
.R4_select(R4_select),
.R5_select(R5_select),
.R6_select(R6_select),
.R7_select(R7_select),
.R8_select(R8_select),
.R9_select(R9_select),
.R10_select(R10_select),
.R11_select(R11_select),
.R12_select(R12_select),
.R13_select(R13_select),
.R14_select(R14_select),
.R15_select(R15_select),

.PC_mux(PC_bus), 
.MDR_mux(RAM_data_MDR), 
.InPort_mux(InPort_bus), 
.HI_mux(HI_bus), 
.LO_mux(LO_bus), 
.ZHI_mux(ZHI_bus), 
.ZLO_mux(ZLO_bus),
.IR_mux(IR_bus),

.PC_select(PC_select),
.MDR_select(MDR_select), 
.InPort_select(InPort_select), 
.HI_select(HI_select), 
.LO_select(LO_select), 
.ZHI_select(ZHI_select), 
.ZLO_select(ZLO_select), 
.IR_select(IR_select),

.selectEncode_mux(selectEncode_bus),
.c_sign_select(c_sign_select),

.Bus_Mux_out(bus_out)

);

	//selectEncode
select_and_encode selectEncode(

.IR(IR_bus),

.Gra(Gra),
.Grb(Grb),
.Grc(Grc),
.Rin(Rin),
.Rout(Rout),
.BAout(BAout),
.RX_in({
	R15_write, R14_write, R13_write, R12_write, 
	R11_write, R10_write, R9_write, R8_write, 
	R7_write, R6_write, R5_write, R4_write,
	R3_write, R2_write, R1_write, R0_write
}),
.RX_out({
	R15_select, R14_select, R13_select, R12_select, 
	R11_select, R10_select, R9_select, R8_select, 
	R7_select, R6_select, R5_select, R4_select,
	R3_select, R2_select, R1_select, R0_select
}),

.C_sign(immediate_data)

);

	//ALU
ALU #(.WIDTH(32))alu_datapath (

.registerA(RY_ALU_A),
.registerB(Mux_ALU_B),

.ALU_instruc({
   NOT_select, NEG_select, ROL_select, ROR_select, SHL_select, SHRA_select, SHR_select, DIV_select, 
	MUL_select, SUB_select, ADD_select, OR_select, AND_select
}),

.result(ALU_C_ZLO),
.result_hi(ALU_C_ZHI),
.carryOut(ALU_carry)

);

 //CONFF block
CON_FF_Logic CONFF(
.bus(bus_out),
.ir(IR_bus),
.CONin(CON_enable),
.Q(CONFF_result)//May need to change this, trying to get PC to incrament by correct amount when high.
);
endmodule

