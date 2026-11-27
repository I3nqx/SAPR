module apb_peripheral (
    input wire clk, reset_n,
    input wire [2:0] address,
    input wire read, write,
    input wire [31:0] writedata,
    output wire [31:0] readdata,
    output wire waitrequest,
    output wire [1:0] response
);
    typedef enum logic [1:0] {IDLE, SETUP, ACCESS} state_t;
    state_t state;
    logic [2:0] address_latched;
    logic [31:0] data_latched;
    logic write_latched;
    wire psel = state != IDLE;
    wire penable = state == ACCESS;
    wire pready, pslverr;

    assign waitrequest = !reset_n || !penable || !pready;
    assign response = pslverr ? 2'b10 : 2'b00;
    apb_slave device (
        .pclk(clk), .presetn(reset_n), .paddr({27'd0, address_latched, 2'b00}),
        .pwdata(data_latched), .psel(psel), .penable(penable), .pwrite(write_latched),
        .pready(pready), .pslverr(pslverr), .prdata(readdata)
    );

    always_ff @(posedge clk) begin
        if (!reset_n) begin
            state <= IDLE;
            address_latched <= 0;
            data_latched <= 0;
            write_latched <= 0;
        end else begin
            case (state)
                IDLE: if (read || write) begin
                    address_latched <= address;
                    data_latched <= writedata;
                    write_latched <= write;
                    state <= SETUP;
                end
                SETUP: state <= ACCESS;
                ACCESS: if (pready) state <= IDLE;
                default: state <= IDLE;
            endcase
        end
    end
endmodule
