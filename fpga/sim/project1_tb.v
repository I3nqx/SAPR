`timescale 1 ns / 1 ps
// Тестовый файл для функционального моделирования устройства (вариант 3)
// Имитирует 10 нажатий кнопки KEY[3]: тактовый вход C, выходы Y[2..0]

module project1_tb;

    reg         C;
    wire [3:0]  Q;
    wire [2:0]  Y;

    integer i;

    cnt_johnson u_cnt (.C(C), .Q(Q));
    rsp         u_rsp (.Q(Q), .Y(Y));

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, project1_tb);

        C = 1'b0;
        $display("---------------------------------------------");
        $display(" press |   Q    | Y2Y1Y0 | y");
        $display("---------------------------------------------");
        #5;
        $display("  %2d   | %b |  %b  | %0d", 0, Q, Y, y_value(Y));
        #10;

        for (i = 0; i < 10; i = i + 1) begin
            #10 C = 1'b1;          // нажатие кнопки
            #1;
            $display("  %2d   | %b |  %b  | %0d", i + 1, Q, Y, y_value(Y));
            #9 C = 1'b0;           // отпускание кнопки
        end

        $display("---------------------------------------------");
        $finish;
    end

    // Декодирование унитарного кода Y[2..0] в значение y
    function integer y_value;
        input [2:0] code;
        begin
            case (code)
                3'b001:  y_value = 1;
                3'b010:  y_value = 2;
                3'b100:  y_value = 3;
                default: y_value = 0;
            endcase
        end
    endfunction

endmodule
