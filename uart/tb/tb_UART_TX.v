`timescale 1ns / 1ps

module tb_UART_TX;

    reg clk;
    reg rst;
    reg start;
    reg [7:0] data_in;

    wire baud_tick;
    wire tx;
    wire busy;
    wire done;

    // Gọi baud_gen
    // Dùng CLK_FREQ = 100, BAUD_RATE = 10 để mô phỏng dễ nhìn
    // => cứ 10 chu kỳ clk thì baud_tick nháy 1 lần
    baud_gen #(
        .CLK_FREQ(100),
        .BAUD_RATE(10)
    ) u_baud_gen (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    // Gọi UART_TX
    UART_TX u_uart_tx (
        .clk(clk),
        .rst(rst),
        .start(start),
        .baud_tick(baud_tick),
        .data_in(data_in),
        .tx(tx),
        .busy(busy),
        .done(done)
    );

    reg [9:0] tx_frame;
    integer   bit_idx;
    reg       tx_done_seen;
    reg       tx_frame_err;

    always @(posedge clk) begin
        if (rst) begin
            tx_done_seen <= 1'b0;
        end else if (done) begin
            tx_done_seen <= 1'b1;
        end
    end

    // Tạo clock chu kỳ 10ns
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("UART_TX.vcd");
        $dumpvars(0, tb_UART_TX);

        // Giá trị ban đầu
        rst = 1;
        start = 0;
        data_in = 8'b0000_0000;
        tx_frame = 10'b0;
        tx_frame_err = 1'b0;

        #30;
        rst = 0;

        // Gửi byte 1010_1101
        // UART sẽ gửi LSB trước: 1 0 1 1 0 1 0 1
        data_in = 8'b1010_1101;

        #20;
        start = 1;
        #10;
        start = 0;

        // Chờ tới giữa start bit (khi tx kéo xuống 0), sau đó lấy mẫu 10 bit (1 start + 8 data + 1 stop)
        @(negedge tx);
        #50;
        for (bit_idx = 0; bit_idx < 10; bit_idx = bit_idx + 1) begin
            tx_frame[bit_idx] = tx;
            if (bit_idx < 9)
                #100;
        end

        #500;

        // Frame 8N1 LSB-first: {stop(1), data[7:0], start(0)}
        if (tx_frame !== {1'b1, 8'b1010_1101, 1'b0})
            tx_frame_err = 1'b1;

        if (tx_done_seen && !tx_frame_err)
            $display("PASS: tb_UART_TX transmitted 0x%02h (frame=%b)", tx_frame[8:1], tx_frame);
        else
            $display("FAIL: tb_UART_TX done=%b frame=%b (expected 1_10101101_0)",
                     tx_done_seen, tx_frame);

        $finish;
    end

endmodule