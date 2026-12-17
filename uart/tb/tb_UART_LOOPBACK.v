`timescale 1ns / 1ps

module tb_UART_LOOPBACK;

    reg clk;
    reg rst;
    reg rx;

    wire tx_out;
    wire [7:0] mon_data;
    wire       mon_done;

    reg  [7:0] captured_data;
    reg        loopback_done;

    // Gọi top loopback
    // CLK_FREQ = 100, BAUD_RATE = 10 => 1 bit = 10 chu kỳ clk = 100ns
    UART_LOOPBACK #(
        .CLK_FREQ(100),
        .BAUD_RATE(10)
    ) uut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .tx_out(tx_out)
    );

    // Monitor UART_RX để kiểm tra dữ liệu TX phát ngược ra từ tx_out
    UART_RX #(
        .CLK_FREQ(100),
        .BAUD_RATE(10)
    ) u_monitor_rx (
        .clk(clk),
        .rst(rst),
        .rx(tx_out),
        .data_out(mon_data),
        .done(mon_done),
        .busy()
    );

    // Clock 10ns
    initial begin
        clk = 0;
    end

    always #5 clk = ~clk;

    // Gửi 1 bit UART vào chân rx
    task send_bit;
        input bit_value;
        begin
            rx = bit_value;
            #100;   // giữ 1 bit trong 100ns = 10 clock
        end
    endtask

    // Gửi 1 byte UART 8N1 vào rx
    task send_byte;
        input [7:0] data;
        integer i;
        begin
            // start bit
            send_bit(1'b0);

            // data bits, LSB first
            for (i = 0; i < 8; i = i + 1) begin
                send_bit(data[i]);
            end

            // stop bit
            send_bit(1'b1);
        end
    endtask

    always @(posedge clk) begin
        if (rst) begin
            captured_data <= 8'h00;
            loopback_done <= 1'b0;
        end else if (mon_done) begin
            captured_data <= mon_data;
            loopback_done <= 1'b1;
        end
    end

    initial begin
        $dumpfile("UART_LOOPBACK.vcd");
        $dumpvars(0, tb_UART_LOOPBACK);

        rst = 1;
        rx  = 1'b1;   // UART idle = 1

        #30;
        rst = 0;

        #50;

        // Gửi byte 0xAD vào RX
        send_byte(8'b1010_1101);

        // Đợi TX gửi ngược lại và monitor nhận xong
        #2000;

        if (loopback_done && captured_data === 8'b1010_1101)
            $display("PASS: tb_UART_LOOPBACK received looped-back byte 0x%02h", captured_data);
        else
            $display("FAIL: tb_UART_LOOPBACK done=%b data=0x%02h (expected 0xad)",
                     loopback_done, captured_data);

        $finish;
    end

endmodule
