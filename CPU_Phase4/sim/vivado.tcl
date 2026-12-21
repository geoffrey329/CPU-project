# Vivado simulation (needs a full Vivado install; Lab Edition has no simulator).
#   vivado -source vivado.tcl                              (opens the GUI with waves)
#   vivado -mode batch -source vivado.tcl -tclargs ALU_TB  (text only, ALU test)
set here [file dirname [file normalize [info script]]]
set tb [expr {$argc > 0 ? [lindex $argv 0] : "CPU_TB"}]
create_project -force cpu_sim $here/vivado_project
add_files [glob $here/../*.v]
set_property top CPU [current_fileset]
add_files -fileset sim_1 [glob $here/../tb/*.v]
set_property top $tb [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
launch_simulation
