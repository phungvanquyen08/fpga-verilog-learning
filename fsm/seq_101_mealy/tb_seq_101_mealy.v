`timescale 1ns/1ps

module tb_seq_101_mealy;

    reg clk;
    reg rst;
    reg x;
    wire z;

    seq_101_mealy uut (
        .clk(clk),
        .rst(rst),
        .x(x),
        .z(z)
    );

  
    always #5 clk = ~clk;

    // Gửi 1 bit vào FSM
    task send_bit;
        input bit_in;
    begin
        @(negedge clk);
        x = bit_in;
    end
    endtask

    initial begin
        $dumpfile("seq_101_mealy.vcd");
        $dumpvars(0, tb_seq_101_mealy);

        clk = 0;
        rst = 1;
        x = 0;

        // Reset 2 chu kỳ
        repeat (2) @(posedge clk);
        rst = 0;

        @(negedge clk);
        x = 0;

        send_bit(1);
        send_bit(0);
        send_bit(1);

        repeat (2) @(negedge clk);

       
        send_bit(1);
        send_bit(0);
        send_bit(1);
        send_bit(0);
        send_bit(1);

        repeat (2) @(negedge clk);

        
        send_bit(1);
        send_bit(1);
        send_bit(1);
        send_bit(0);
        send_bit(1);
        send_bit(0);
        send_bit(1);

        repeat (5) @(negedge clk);
        $finish;
    end

    initial begin
        $monitor("time=%0t | rst=%b | x=%b | state=%0d | next_state=%0d | z=%b",
                 $time, rst, x, uut.state, uut.next_state, z);
    end

endmodule