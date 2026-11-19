`timescale 1ns/1ps
module apb_master (
    input wire pclk,
    output logic psel = 0,
    output logic penable = 0,
    output logic pwrite = 0,
    output logic [31:0] paddr = 0,
    output logic [31:0] pwdata = 0,
    input wire [31:0] prdata,
    input wire pready,
    input wire pslverr
);
    task automatic transfer(
        input bit write,
        input [31:0] address, data,
        input bit expected_error,
        input [31:0] expected_data
    );
        integer cycles;
        begin
            @(negedge pclk);
            psel = 1;
            pwrite = write;
            paddr = address;
            pwdata = data;
            @(negedge pclk);
            penable = 1;
            @(posedge pclk);
            cycles = 0;
            while (pready !== 1'b1 && cycles < 8) begin
                @(posedge pclk);
                cycles = cycles + 1;
            end
            if (pready !== 1'b1)
                $fatal(1, "APB timeout at %08h", address);
            if (pslverr !== expected_error)
                $fatal(1, "Unexpected PSLVERR at %08h", address);
            if (!write && !expected_error && prdata !== expected_data)
                $fatal(1, "APB readback %08h expected %08h at %08h",
                       prdata, expected_data, address);
            @(negedge pclk);
            psel = 0;
            penable = 0;
        end
    endtask
endmodule
