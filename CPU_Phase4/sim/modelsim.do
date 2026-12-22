# ModelSim / Questa. From the ModelSim console:
#   cd <path to>/CPU_Phase4/sim
#   do modelsim.do              (whole CPU, with waves)
#   do modelsim.do ALU_TB       (ALU only)
# Without the GUI: vsim -c -do "do modelsim.do; quit -f"
if {$argc > 0} { set tb $1 } else { set tb CPU_TB }
if {[file exists work]} { vdel -all }
vlib work
eval vlog -quiet -timescale 1ns/10ps [glob ../*.v] ../tb/$tb.v
vsim -onfinish stop -voptargs=+acc work.$tb
if {$tb eq "CPU_TB"} {
    add wave clk reset stop Run
    add wave -radix hex IO_data_in IO_data_out
    add wave -radix unsigned uut/Control_Unit/present_state uut/datapath/PC_bus
    add wave -radix hex uut/datapath/IR_bus uut/datapath/bus_out
    add wave -radix hex uut/datapath/RY_ALU_A uut/datapath/Mux_ALU_B uut/datapath/ZHI_bus uut/datapath/ZLO_bus
    add wave -radix hex uut/MAR_address_wire uut/RAM_data_MDR uut/MDR_d_RAM uut/RAM_write_wire
    for {set i 0} {$i < 16} {incr i} { add wave -radix hex uut/datapath/R${i}_bus }
}
run -all
