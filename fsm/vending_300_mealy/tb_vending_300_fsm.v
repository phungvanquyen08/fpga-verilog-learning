`timescale 1ns/1ps

module tb_vending_300_fsm;

    reg clk;
    reg rst;
    reg x;
    wire z;

    vending_300_fsm uut (
        .clk(clk),
        .rst(rst),
        .x(x),
        .z(z)
    );

    // Clock chu kỳ 10ns
    always #5 clk = ~clk;

    // Task mô phỏng bỏ 1 đồng 100
    task insert_coin;
    begin
        @(negedge clk);
        x = 1'b1;

        @(negedge clk);
        x = 1'b0;
    end
    endtask

    initial begin
        $dumpfile("vending_300_fsm.vcd");
        $dumpvars(0, tb_vending_300_fsm);

        clk = 0;
        rst = 1;
        x = 0;

        // reset 2 chu kỳ
        repeat (2) @(posedge clk);
        rst = 0;

        // Nghỉ 1 nhịp
        @(negedge clk);
        x = 0;

        // Lần 1: bỏ 100 -> chưa nhả
        insert_coin();

        // Lần 2: bỏ 100 -> tổng 200, chưa nhả
        insert_coin();

        // Lần 3: bỏ 100 -> tổng 300, z phải lên 1
        insert_coin();

        // Nghỉ
        repeat (2) @(negedge clk);

        // Test lượt mới
        insert_coin();
        insert_coin();
        insert_coin();

        repeat (3) @(negedge clk);
        $finish;
    end

    initial begin
        $monitor("time=%0t | rst=%b | x=%b | state=%0d | next_state=%0d | z=%b",
                 $time, rst, x, uut.state, uut.next_state, z);
    end

endmodule