`timescale 1ns/1ps

module tb_vending_200_fsm;

    reg clk;
    reg rst;
    reg x;
    wire z;

    // Gọi module cần test
    vending_200_fsm uut (
        .clk(clk),
        .rst(rst),
        .x(x),
        .z(z)
    );

    // Tạo clock chu kỳ 10ns
    always #5 clk = ~clk;

    initial begin
        // Tạo file waveform
        $dumpfile("vending_200_fsm.vcd");
        $dumpvars(0, tb_vending_200_fsm);

        // Giá trị ban đầu
        clk = 0;
        rst = 1;
        x = 0;

        // Giữ reset 2 chu kỳ clock
        #20;
        rst = 0;

        // Test chuỗi input:
        // x: 0 1 0 1 1 0 1 1
        // z mong muốn: 0 0 0 1 0 0 1 0

        // Clock 1: x = 0
        x = 0;
        #10;

        // Clock 2: x = 1, bỏ 100 lần đầu
        x = 1;
        #10;

        // Clock 3: x = 0, không bỏ thêm
        x = 0;
        #10;

        // Clock 4: x = 1, bỏ 100 lần hai -> z = 1
        x = 1;
        #10;

        // Clock 5: x = 1, bỏ 100 lần đầu của lượt mới
        x = 1;
        #10;

        // Clock 6: x = 0, giữ trạng thái đã có 100
        x = 0;
        #10;

        // Clock 7: x = 1, đủ 200 -> z = 1
        x = 1;
        #10;

        // Clock 8: x = 1, bắt đầu lượt mới, chưa đủ
        x = 1;
        #10;

        // Kết thúc mô phỏng
        #20;
        $finish;
    end

    initial begin
        $monitor("time=%0t | rst=%b | x=%b | z=%b", 
                 $time, rst, x, z);
    end

endmodule