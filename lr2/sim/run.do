onerror {quit -code 1}
if {![file isdirectory work]} {vlib work}
vlog -sv ../rtl/apb_slave.sv apb_master.sv tb.sv
set args [list]
if {[info exists env(GROUP_NUMBER)]} {
    lappend args -gGROUP_NUMBER=$env(GROUP_NUMBER)
}
eval vsim $args -onfinish stop -voptargs=+acc work.tb
add wave /tb/pclk /tb/presetn /tb/psel /tb/penable /tb/pwrite /tb/pready /tb/pslverr
add wave -radix hexadecimal /tb/paddr /tb/pwdata /tb/prdata /tb/dut/register_with_some_name
run -all
if {![batch_mode]} {wave zoom full}
