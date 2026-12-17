`timescale 1ns/1ps

module tb_traffic_light_timer;

    reg clk;
    reg rst;
    reg tick;

    wire green;
    wire yellow;
    wire red;

    traffic_light_timer uut (
        .clk(clk),
        .rst(rst),
        .tick(tick),
        .green(green),
        .yellow(yellow),
        .red(red)
    );

    // Clock chu kỳ 10ns
    always #5 clk = ~clk;

    // Tạo 1 xung tick dài 1 chu kỳ clock
    task do_tick;
    begin
        @(negedge clk);
        tick = 1'b1;

        @(negedge clk);
        tick = 1'b0;
    end
    endtask

    initial begin
        $dumpfile("traffic_light_timer.vcd");
        $dumpvars(0, tb_traffic_light_timer);

        clk  = 0;
        rst  = 1;
        tick = 0;

        // Reset 2 chu kỳ
        repeat (2) @(posedge clk);
        rst = 0;

        @(negedge clk);
        tick = 0;

        // GREEN cần 5 tick để sang YELLOW
        do_tick(); // count 0 -> 1
        do_tick(); // count 1 -> 2
        do_tick(); // count 2 -> 3
        do_tick(); // count 3 -> 4
        do_tick(); // count 4 -> chuyển YELLOW, count về 0

        // YELLOW cần 2 tick để sang RED
        do_tick(); // count 0 -> 1
        do_tick(); // count 1 -> chuyển RED, count về 0

        // RED cần 5 tick để sang GREEN
        do_tick();
        do_tick();
        do_tick();
        do_tick();
        do_tick();

        // Test thêm một vòng nữa
        do_tick();
        do_tick();
        do_tick();
        do_tick();
        do_tick();

        do_tick();
        do_tick();

        repeat (5) @(negedge clk);
        $finish;
    end

    initial begin
        $monitor("time=%0t | rst=%b | tick=%b | state=%0d | next_state=%0d | count=%0d | G=%b Y=%b R=%b",
                 $time, rst, tick, uut.state, uut.next_state, uut.count, green, yellow, red);
    end

endmodule