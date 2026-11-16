vsim work.project1_tb
add wave -noupdate -divider {inputs}
add wave -noupdate -format logic /project1_tb/C
add wave -noupdate -divider {counter}
add wave -noupdate -radix binary /project1_tb/Q
add wave -noupdate -divider {distributor}
add wave -noupdate -radix binary /project1_tb/Y
run -all
