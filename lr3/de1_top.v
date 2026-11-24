module de1_top (
    input wire CLOCK_50,
    input wire KEY0_N,
    input wire [7:0] SW,
    output wire [7:0] LEDG
);
    nios_system cpu_system (
        .clk_clk(CLOCK_50),
        .reset_reset_n(KEY0_N),
        .switches_external_export(SW),
        .leds_external_export(LEDG)
    );
endmodule
