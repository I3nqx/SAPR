# Run from a separate ModelSim working directory. Set lab to the Quartus
# project directory and test to mirror, traffic_fast, or apb_demo before do.
onerror {quit -force -code 1}
set QSYS_SIMDIR [file normalize [file join $lab nios_system simulation]]
set software [file normalize [file join $lab software_build]]
source [file join $QSYS_SIMDIR mentor msim_setup.tcl]
com
file copy -force [file join $software $test.hex] nios_system_memory.hex
file copy -force [file join $software $test.dat] nios_system_memory.ver
elab
add wave clk_clk reset_reset_n
add wave -radix hexadecimal switches_external_export leds_external_export
force clk_clk 0 0ns, 1 10ns -repeat 20ns
force reset_reset_n 0
force switches_external_export 16#5A
run 200 ns
force reset_reset_n 1
proc check_led {expected} {
    set actual [string tolower [examine -radix hex leds_external_export]]
    echo "Expected LED=$expected, observed $actual"
    if {![string equal $actual $expected]} {error "LED mismatch"}
}
switch -- $test {
    mirror {
        run 75 us
        check_led 5a
        force switches_external_export 16#A5
        run 15 us
        check_led a5
    }
    traffic_fast {
        set expected {21 22 24 0c 14 24 21}
        set observed {}
        set previous 00
        for {set tick 0} {$tick < 4000 && [llength $observed] < 7} {incr tick} {
            run 250 ns
            set lamps [string tolower [examine -radix hex leds_external_export]]
            if {![string equal $lamps $previous]} {
                lappend observed $lamps
                set previous $lamps
                echo "Traffic LED=$lamps sampled at [expr {200 + ($tick + 1) * 250}] ns"
            }
        }
        if {![string equal $expected $observed]} {error "Expected $expected, observed $observed"}
    }
    apb_demo {
        run 150 us
        check_led 55
    }
    default {error "Unknown program: $test"}
}
echo "PASS: Nios II program $test"
if {[batch_mode]} {quit -force -code 0}
wave zoom full
