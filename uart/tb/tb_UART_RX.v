`timescale 1ns / 1ps

module tb_UART_RX;

    reg clk;
    reg rst;
    reg rx;

    wire [7:0] data_out;
    wire done;
    wire busy;

    // Dùng thông số nhỏ để mô phỏng dễ nhìn
    // CLK_FREQ = 100, BAUD_RATE = 10
    // => CLKS_PER_BIT = 10 chu kỳ clock
    UART_RX #(
        .CLK_FREQ(100),
        .BAUD_RATE(10)
    ) uut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .data_out(data_out),
        .done(done),
        .busy(busy)
    );

    // Clock 10ns
    initial begin
        clk = 0;
    end

    always #5 clk = ~clk;

    // Task gửi 1 bit UART
    // Vì CLKS_PER_BIT = 10, mỗi bit giữ 10 chu kỳ clock = 100ns
    task send_bit;
        input bit_value;
        begin
            rx = bit_value;
            #100;
        end
    endtask

    // Task gửi 1 byte UART 8N1
    task send_byte;
        input [7:0] data;
        integer i;
        begin
            // Start bit
            send_bit(1'b0);

            // Data bits, LSB first
            for (i = 0; i < 8; i = i + 1) begin
                send_bit(data[i]);
            end

            // Stop bit
            send_bit(1'b1);
        end
    endtask

    reg       rx_done_seen;
    reg [7:0] rx_captured;

    always @(posedge clk) begin
        if (rst) begin
            rx_done_seen <= 1'b0;
            rx_captured  <= 8'h00;
        end else if (done) begin
            rx_done_seen <= 1'b1;
            rx_captured  <= data_out;
        end
    end

    initial begin
        $dumpfile("UART_RX.vcd");
        $dumpvars(0, tb_UART_RX);

        // Ban đầu UART rảnh, rx = 1
        rst = 1;
        rx  = 1'b1;

        #30;
        rst = 0;

        #50;

        // Gửi byte 1010_1101
        send_byte(8'b1010_1101);

        #300;

        if (rx_done_seen && rx_captured === 8'b1010_1101)
            $display("PASS: tb_UART_RX received 0x%02h", rx_captured);
        else
            $display("FAIL: tb_UART_RX done=%b data=0x%02h (expected 0xad)",
                     rx_done_seen, rx_captured);

        $finish;
    end

endmodule