`timescale 1ns/1ps

module tb_start_run_done;

    reg clk;
    reg rst;
    reg start;

    wire busy;
    wire done;

    start_run_done uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    task pulse_start;
    begin
        @(negedge clk);
        start = 1'b1;

        @(negedge clk);
        start = 1'b0;
    end
    endtask

    initial begin
        $dumpfile("start_run_done.vcd");
        $dumpvars(0, tb_start_run_done);

        clk = 0;
        rst = 1;
        start = 0;

        repeat (2) @(posedge clk);
        rst = 0;

        @(negedge clk);
        start = 0;

        // Lần chạy 1
        pulse_start();

        // chờ module chạy xong
        repeat (15) @(negedge clk);

        // Lần chạy 2
        pulse_start();

        repeat (15) @(negedge clk);

        $finish;
    end

    initial begin
        $monitor("time=%0t | rst=%b | start=%b | state=%0d | next_state=%0d | count=%0d | busy=%b | done=%b",
                 $time, rst, start, uut.state, uut.next_state, uut.count, busy, done);
    end

endmodule