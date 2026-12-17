module UART_LOOPBACK #(
    parameter CLK_FREQ  = 100_000_000,
    parameter BAUD_RATE = 9600
)(
    input  wire clk,
    input  wire rst,
    input  wire rx,
    output wire tx_out
);

    wire [7:0] rx_data;
    wire       rx_done;

    reg  [7:0] tx_data;
    reg        tx_start;
    wire       tx_busy;
    wire       baud_tick;

    // Khối nhận
    UART_RX #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_rx (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .data_out(rx_data),
        .done(rx_done),
        .busy()
    );

    // Khối xử lý logic
    always @(posedge clk) begin
        if (rst) begin
            tx_start <= 1'b0;
            tx_data  <= 8'b0000_0000;
        end else begin
            tx_start <= 1'b0;

            if (rx_done && !tx_busy) begin
                tx_data  <= rx_data;
                tx_start <= 1'b1;
            end
        end
    end

    // Tạo baud tick đồng bộ với thời điểm TX bắt đầu truyền
    baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_baud_gen (
        .clk(clk),
        .rst(rst || !tx_busy),
        .baud_tick(baud_tick)
    );

    // Khối gửi
    UART_TX u_tx (
        .clk(clk),
        .rst(rst),
        .start(tx_start),
        .baud_tick(baud_tick),
        .data_in(tx_data),
        .tx(tx_out),
        .busy(tx_busy),
        .done()
    );

endmodule
