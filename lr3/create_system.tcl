package require -exact qsys 13.0

if {![info exists has_apb]} { set has_apb 0 }
create_system nios_system
set_project_property DEVICE_FAMILY "Cyclone II"
set_project_property DEVICE EP2C20F484C7

add_instance clk clock_source
set_instance_parameter_value clk clockFrequency 50000000
set_instance_parameter_value clk clockFrequencyKnown true

add_instance cpu altera_nios2_qsys
set_instance_parameter_value cpu impl Tiny
set_instance_parameter_value cpu resetSlave memory.s1
set_instance_parameter_value cpu exceptionSlave memory.s1
set_instance_parameter_value cpu resetOffset 0
set_instance_parameter_value cpu exceptionOffset 32

add_instance memory altera_avalon_onchip_memory2
set_instance_parameter_value memory memorySize 16384
set_instance_parameter_value memory initMemContent true
add_instance uart altera_avalon_jtag_uart
add_instance switches altera_avalon_pio
set_instance_parameter_value switches width 8
set_instance_parameter_value switches direction Input
add_instance leds altera_avalon_pio
set_instance_parameter_value leds width 8
set_instance_parameter_value leds direction Output

add_connection clk.clk memory.clk1
add_connection clk.clk_reset memory.reset1
add_connection cpu.jtag_debug_module_reset memory.reset1
foreach device {uart switches leds} {
    add_connection clk.clk ${device}.clk
    add_connection clk.clk_reset ${device}.reset
    add_connection cpu.jtag_debug_module_reset ${device}.reset
}
add_connection clk.clk cpu.clk
add_connection clk.clk_reset cpu.reset_n
add_connection cpu.jtag_debug_module_reset cpu.reset_n

proc map_slave {master slave base} {
    add_connection $master $slave
    set_connection_parameter_value $master/$slave baseAddress $base
}
map_slave cpu.instruction_master memory.s1 0x00000000
map_slave cpu.data_master memory.s1 0x00000000
map_slave cpu.instruction_master cpu.jtag_debug_module 0x00010800
map_slave cpu.data_master cpu.jtag_debug_module 0x00010800
map_slave cpu.data_master uart.avalon_jtag_slave 0x00010000
map_slave cpu.data_master switches.s1 0x00010010
map_slave cpu.data_master leds.s1 0x00010020
add_connection cpu.d_irq uart.irq
set_connection_parameter_value cpu.d_irq/uart.irq irqNumber 0

if {$has_apb} {
    add_instance apb apb_peripheral
    add_connection clk.clk apb.clk
    add_connection clk.clk_reset apb.reset
    add_connection cpu.jtag_debug_module_reset apb.reset
    map_slave cpu.data_master apb.s0 0x00010100
}

foreach {name type direction export} {
    clk clock sink clk.clk_in
    reset reset sink clk.clk_in_reset
    switches_external conduit end switches.external_connection
    leds_external conduit end leds.external_connection
} {
    add_interface $name $type $direction
    set_interface_property $name EXPORT_OF $export
}
save_system nios_system.qsys
