package require -exact qsys 13.0
set_module_property NAME apb_peripheral
set_module_property DISPLAY_NAME "APB identity registers"
set_module_property VERSION 1.0
set_module_property GROUP "Laboratory components"
set_module_property DESCRIPTION "Avalon-MM to APB bridge and identity registers"

foreach {fileset type} {synth QUARTUS_SYNTH sim SIM_VERILOG} {
    add_fileset $fileset $type "" ""
    set_fileset_property $fileset TOP_LEVEL apb_peripheral
    add_fileset_file apb_peripheral.sv SYSTEM_VERILOG PATH apb_peripheral.sv
    add_fileset_file apb_slave.sv SYSTEM_VERILOG PATH ../lr2/rtl/apb_slave.sv
}

add_interface clk clock sink
add_interface_port clk clk clk Input 1
add_interface reset reset sink
set_interface_property reset associatedClock clk
set_interface_property reset synchronousEdges DEASSERT
add_interface_port reset reset_n reset_n Input 1

add_interface s0 avalon slave
set_interface_property s0 addressUnits WORDS
set_interface_property s0 associatedClock clk
set_interface_property s0 associatedReset reset
set_interface_property s0 readLatency 0
set_interface_property s0 readWaitTime 0
set_interface_property s0 writeWaitTime 0
add_interface_port s0 address address Input 3
add_interface_port s0 read read Input 1
add_interface_port s0 write write Input 1
add_interface_port s0 writedata writedata Input 32
add_interface_port s0 readdata readdata Output 32
add_interface_port s0 waitrequest waitrequest Output 1
add_interface_port s0 response response Output 2
