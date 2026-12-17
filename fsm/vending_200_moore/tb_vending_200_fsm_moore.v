`timescale 1ns/1ps

module tb_vending_200_fsm_moore;

    reg clk;
    reg rst;
    reg x;
    wire z;

    vending_200_fsm_moore uut (
        .clk(clk),
        .rst(rst),
        .x(x),
        .z(z)
    );

    // Clock chu kỳ 10ns
    always #5 clk = ~clk;

    // Mô phỏng bỏ 1 đồng 100
    task insert_coin;
    begin
        @(negedge clk);
        x = 1'b1;

        @(negedge clk);
        x = 1'b0;
    end
    endtask

    initial begin
        $dumpfile("vending_200_fsm_moore.vcd");
        $dumpvars(0, tb_vending_200_fsm_moore);

        clk = 0;
        rst = 1;
        x = 0;

        // Reset 2 chu kỳ
        repeat (2) @(posedge clk);
        rst = 0;

        @(negedge clk);
        x = 0;

        // ==========================
        // Test 1: bỏ 2 đồng bình thường
        // S0 -> S1 -> S2 -> S0
        // z lên 1 khi state = S2
        // ==========================
        insert_coin();
        insert_coin();

        repeat (3) @(negedge clk);

        // ==========================
        // Test 2: bỏ liên tiếp không nghỉ
        // Mục tiêu test trường hợp:
        // S2, x=1 -> S1
        //
        // Chuỗi này tương đương:
        // đồng 1: S0 -> S1
        // đồng 2: S1 -> S2, chuẩn bị nhả hàng
        // đồng 3: đang S2 mà x=1 -> vừa nhả hàng, vừa nhớ 100 cho lượt mới
        // đồng 4: S1 -> S2, nhả hàng lần nữa
        // ==========================
        insert_coin();
        insert_coin();
        insert_coin();
        insert_coin();

        repeat (5) @(negedge clk);

        $finish;
    end

    initial begin
        $monitor("time=%0t | rst=%b | x=%b | state=%0d | next_state=%0d | z=%b",
                 $time, rst, x, uut.state, uut.next_state, z);
    end

endmodule