module apb_slave (
    input wire pclk,
    input wire presetn,
    input wire [31:0] paddr,
    input wire [31:0] pwdata,
    input wire psel,
    input wire penable,
    input wire pwrite,
    output logic pready,
    output logic pslverr,
    output logic [31:0] prdata
);
    logic [31:0] register_with_some_name;
    logic [31:0] identity [0:3];
    logic [31:0] index;

    // Offset 0 keeps the legacy write action and also stores the raw group number.
    // Offset 16 exposes the transformed legacy register for readback.
    assign index = {24'd0, paddr[7:0]} >> 2;
    always_comb begin
        pready = presetn && psel && penable;
        pslverr = 1'b0;
        prdata = 32'd0;
        if (pready) begin
            case (paddr[7:0])
                8'h00, 8'h04, 8'h08, 8'h0c: prdata = identity[index[1:0]];
                8'h10: begin
                    prdata = register_with_some_name;
                    pslverr = pwrite;
                end
                default: pslverr = 1'b1;
            endcase
        end
    end

    always_ff @(posedge pclk) begin
        if (!presetn) begin
            register_with_some_name <= 32'd0;
            identity[0] <= 32'd0;
            identity[1] <= 32'd0;
            identity[2] <= 32'd0;
            identity[3] <= 32'd0;
        end else if (pready && pwrite && !pslverr) begin
            identity[index[1:0]] <= pwdata;
            if (paddr[7:0] == 8'h00)
                register_with_some_name <= pwdata[0] ? 32'h5555_5555 : 32'haaaa_aaaa;
        end
    end

    // synthesis translate_off
    always @(posedge pclk)
        if (pready) begin
            if (pslverr)
                $display("APB ERROR addr=%08h write=%b", paddr, pwrite);
            else if (pwrite)
                $display("APB WRITE addr=%08h data=%08h", paddr, pwdata);
            else
                $display("APB READ  addr=%08h data=%08h", paddr, prdata);
        end
    // synthesis translate_on
endmodule
