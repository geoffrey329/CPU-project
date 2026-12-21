module CPU(

input clk, reset, stop, //add stop.

input [31:0] IO_data_in,
output [31:0] IO_data_out 

);
// Weird inputs
wire control_clear;
wire Run;
//Datapath RAM connection
wire [8:0] MAR_address_wire;
wire RAM_write_wire;
wire RAM_read_wire;
wire [31:0] MDR_d_RAM;
wire [31:0] RAM_data_MDR;
//Datapath Control Unit
	//select values
wire PC_select_wire, MDR_select_wire, InPort_select_wire,HI_select_wire,LO_select_wire,ZHI_select_wire,ZLO_select_wire,IR_select_wire;
	//select write values
wire PC_select_write_wire,MDR_select_write_wire,MAR_select_write_wire,InPort_select_write_wire,OutPort_select_write_wire,HI_select_write_wire,LO_select_write_wire;
wire ZHI_select_write_wire,ZLO_select_write_wire,IR_select_write_wire,RY_select_write_wire;
	//Alu operations
wire AND_select_wire,OR_select_wire,ADD_select_wire,SUB_select_wire,MUL_select_wire,DIV_select_wire,SHR_select_wire,SHRA_select_wire,SHL_select_wire,ROR_select_wire;
wire ROL_select_wire,NEG_select_wire,NOT_select_wire;
	//PC operations
wire INCPC_select_wire;
	//Datapath read/write
wire MDR_read_wire;
	//Immediate
wire immediate_select_wire,c_sign_select_wire;
	//IR
wire [31:0] IR_wire;
	//Select and encode
wire Gra_wire,Grb_wire,Grc_wire,Rin_wire,Rout_wire,BAout_wire;
	//Conff
wire CON_enable_wire;
wire CON_result;

RAM RAM(
	
	.clk(clk),
	
	.write_enable(RAM_write_wire),
	.read_enable(RAM_read_wire),
	.address(MAR_address_wire),
	
	.data_in(MDR_d_RAM),
	.data_out(RAM_data_MDR)

);

datapath datapath (//add run to datapath.

    .clk(clk), 
    .clr(control_clear), 
	 
	 .PC_select(PC_select_wire),
    .MDR_select(MDR_select_wire), 
    .InPort_select(InPort_select_wire), 
    .HI_select(HI_select_wire), 
    .LO_select(LO_select_wire), 
    .ZHI_select(ZHI_select_wire), 
    .ZLO_select(ZLO_select_wire), 
    .IR_select(IR_select_wire), 
	 
    .PC_select_write(PC_select_write_wire), 
    .MDR_select_write(MDR_select_write_wire), 
    .MAR_select_write(MAR_select_write_wire), 
    .InPort_select_write(InPort_select_write_wire), 
    .OutPort_select_write(OutPort_select_write_wire), 
    .HI_select_write(HI_select_write_wire), 
    .LO_select_write(LO_select_write_wire), 
    .ZHI_select_write(ZHI_select_write_wire), 
    .ZLO_select_write(ZLO_select_write_wire), 
    .IR_select_write(IR_select_write_wire), 
	 .RY_select_write(RY_select_write_wire), 
	 
    //.RF_enable(RF_enable), 
	 
    .AND_select(AND_select_wire), 
    .OR_select(OR_select_wire), 
    .ADD_select(ADD_select_wire), 
    .SUB_select(SUB_select_wire), 
    .MUL_select(MUL_select_wire), 
    .DIV_select(DIV_select_wire), 
    .SHR_select(SHR_select_wire), 
    .SHRA_select(SHRA_select_wire), 
    .SHL_select(SHL_select_wire), 
    .ROR_select(ROR_select_wire), 
    .ROL_select(ROL_select_wire), 
    .NEG_select(NEG_select_wire), 
    .NOT_select(NOT_select_wire), 
	 
	 .INCPC_select(INCPC_select_wire),

    .MDR_data_RAM(MDR_d_RAM), 
	 .RAM_data_MDR(RAM_data_MDR),
	 .MDR_read(MDR_read_wire),

	 
	 .MAR_address(MAR_address_wire),
	 


    .IO_data_in(IO_data_in), 
	 .IO_data_out(IO_data_out), 

	 .immediate_select(immediate_select_wire),
	 
	 .IR_out(IR_wire),
	 .c_sign_select(c_sign_select_wire),
	 .Gra(Gra_wire),
	 .Grb(Grb_wire),
	 .Grc(Grc_wire),
	 .Rin(Rin_wire),
	 .Rout(Rout_wire),
	 .BAout(BAout_wire),
	 
	 .RAM_write(RAM_write_wire),
	 .RAM_read(RAM_read_wire),
	 .CON_enable(CON_enable_wire),
	 .CON_FF(CON_result)
);
//Control Unit
Control_Unit Control_Unit(
	.clock(clk),
	.reset(reset),
	.stop(stop),
	
	.IR(IR_wire),
	
	.clear(control_clear),
	.Run(Run),
	.CON_FF(CON_result),
	
	.PC_select_c(PC_select_wire),
   .MDR_select_c(MDR_select_wire), 
   .InPort_select_c(InPort_select_wire), 
   .HI_select_c(HI_select_wire), 
   .LO_select_c(LO_select_wire), 
   .ZHI_select_c(ZHI_select_wire), 
   .ZLO_select_c(ZLO_select_wire), 
   .IR_select_c(IR_select_wire), 
	 
   .PC_select_c_write(PC_select_write_wire), 
   .MDR_select_c_write(MDR_select_write_wire), 
   .MAR_select_c_write(MAR_select_write_wire), 
   .InPort_select_c_write(InPort_select_write_wire), 
   .OutPort_select_c_write(OutPort_select_write_wire), 
   .HI_select_c_write(HI_select_write_wire), 
   .LO_select_c_write(LO_select_write_wire), 
   .ZHI_select_c_write(ZHI_select_write_wire), 
   .ZLO_select_c_write(ZLO_select_write_wire), 
   .IR_select_c_write(IR_select_write_wire), 
	.RY_select_c_write(RY_select_write_wire), 
	 
   .AND_select_c(AND_select_wire), 
   .OR_select_c(OR_select_wire), 
   .ADD_select_c(ADD_select_wire), 
   .SUB_select_c(SUB_select_wire), 
	.MUL_select_c(MUL_select_wire), 
	.DIV_select_c(DIV_select_wire), 
	.SHR_select_c(SHR_select_wire), 
	.SHRA_select_c(SHRA_select_wire), 
   .SHL_select_c(SHL_select_wire), 
   .ROR_select_c(ROR_select_wire), 
   .ROL_select_c(ROL_select_wire), 
   .NEG_select_c(NEG_select_wire), 
   .NOT_select_c(NOT_select_wire), 

	.immediate_select_c(immediate_select_wire),
	
	.Gra(Gra_wire),
	.Grb(Grb_wire),
	.Grc(Grc_wire),
	.Rin(Rin_wire),
	.Rout(Rout_wire),
	.BAout(BAout_wire),
	
	.RAM_write(RAM_write_wire),
	.RAM_read(RAM_read_wire),
	.MDR_read(MDR_read_wire),
	
	.INCPC_select_c(INCPC_select_wire), 
	
	.CON_enable(CON_enable_wire)
);
endmodule 