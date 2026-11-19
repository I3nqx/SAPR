`timescale 1ns/1ps
module tb;
    parameter integer GROUP_NUMBER = 3;
    localparam [31:0] BASE = 32'h7000_0000;
    localparam [31:0] DATE = 32'h0112_2026; // packed BCD: 01.12.2026
    localparam [31:0] SURNAME = 32'h4265_7a7a; // Bezz
    localparam [31:0] FIRST_NAME = 32'h4b6f_6e73; // Kons
    logic pclk = 0, presetn = 0;
    wire psel, penable, pwrite, pready, pslverr;
    wire [31:0] paddr, pwdata, prdata;

    always #10 pclk = ~pclk;
    apb_slave dut (.*);
    apb_master master (.*);

    initial begin
        repeat (3) @(negedge pclk);
        presetn = 1;
        master.transfer(1, BASE, 32'h1234_5678, 0, 0);
        master.transfer(0, BASE + 16, 0, 0, 32'haaaa_aaaa);
        repeat (5) @(negedge pclk);
        master.transfer(0, BASE + 16, 0, 0, 32'haaaa_aaaa);
        master.transfer(1, BASE, 1, 0, 0);
        master.transfer(0, BASE + 16, 0, 0, 32'h5555_5555);
        repeat (5) @(negedge pclk);
        master.transfer(0, BASE + 16, 0, 0, 32'h5555_5555);

        master.transfer(1, BASE, GROUP_NUMBER, 0, 0);
        master.transfer(1, BASE + 4, DATE, 0, 0);
        master.transfer(1, BASE + 8, SURNAME, 0, 0);
        master.transfer(1, BASE + 12, FIRST_NAME, 0, 0);
        master.transfer(0, BASE, 0, 0, GROUP_NUMBER);
        master.transfer(0, BASE + 4, 0, 0, DATE);
        master.transfer(0, BASE + 8, 0, 0, SURNAME);
        master.transfer(0, BASE + 12, 0, 0, FIRST_NAME);
        master.transfer(0, BASE + 20, 0, 1, 0);
        master.transfer(1, BASE + 16, 0, 1, 0);
        master.transfer(0, BASE + 4, 0, 0, DATE);
        $display("PASS: APB register operations and error recovery");
        $finish;
    end
endmodule
