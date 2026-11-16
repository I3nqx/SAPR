`timescale 1 ns / 1 ps
// Тестовый файл для временного моделирования (с учётом задержек)
// Подаёт на вход C последовательность из 10 импульсов, как при нажатиях KEY[3]

module project1_tb_gate;

    reg         C;
    wire [2:0]  Y;

    integer i;

    project1 uut (.C(C), .Y(Y));

    initial begin
        $dumpfile("wave_gate.vcd");
        $dumpvars(0, project1_tb_gate);

        C = 1'b0;
        $display("---------------------------------------");
        $display(" press | C | Y2Y1Y0 | y | time");
        $display("---------------------------------------");
        #5;
        $display("  %2d   | %b |  %b  | %0d | %0t", 0, C, Y, y_value(Y), $time);
        #10;

        for (i = 0; i < 10; i = i + 1) begin
            #10 C = 1'b1;
            #40;
            $display("  %2d   | %b |  %b  | %0d | %0t", i + 1, C, Y, y_value(Y), $time);
            #10 C = 1'b0;
            #40;
        end

        $display("---------------------------------------");
        $finish;
    end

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
