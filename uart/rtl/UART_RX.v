module UART_RX #(
    parameter CLK_FREQ  = 100_000_000,
    parameter BAUD_RATE = 9600
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,
    output reg [7:0]  data_out,
    output reg        done,
    output reg        busy
);

localparam IDLE  = 3'b000;
localparam START = 3'b001;
localparam DATA  = 3'b010;
localparam STOP  = 3'b011;
localparam DONE  = 3'b100;

localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
localparam integer HALF_BIT     = CLKS_PER_BIT / 2;

reg [2:0] state, next_state;

reg [31:0] baud_count;
reg [2:0]  bit_count;
reg [7:0]  shift_reg;

// Khối trạng thái
always @(posedge clk) begin
    if (rst)
        state <= IDLE;
    else
        state <= next_state;
end

// Khối đếm baud + nhận dữ liệu
always @(posedge clk) begin
    if (rst) begin
        baud_count <= 0;
        bit_count  <= 0;
        shift_reg  <= 8'b0000_0000;
        data_out   <= 8'b0000_0000;
    end else begin
        case (state)

            IDLE: begin
                baud_count <= 0;
                bit_count  <= 0;
            end

            START: begin
                // Đợi đến giữa start bit
                if (baud_count == HALF_BIT - 1) begin
                    baud_count <= 0;
                end else begin
                    baud_count <= baud_count + 1;
                end
            end

            DATA: begin
                // Cứ đủ 1 baud thì lấy mẫu 1 bit
                if (baud_count == CLKS_PER_BIT - 1) begin
                    baud_count <= 0;

                    shift_reg[bit_count] <= rx;

                    if (bit_count == 3'd7) begin
                        bit_count <= 0;
                    end else begin
                        bit_count <= bit_count + 1;
                    end

                end else begin
                    baud_count <= baud_count + 1;
                end
            end

            STOP: begin
                // Đợi hết stop bit
                if (baud_count == CLKS_PER_BIT - 1) begin
                    baud_count <= 0;
                    data_out <= shift_reg;
                end else begin
                    baud_count <= baud_count + 1;
                end
            end

            DONE: begin
                baud_count <= 0;
                bit_count  <= 0;
            end

            default: begin
                baud_count <= 0;
                bit_count  <= 0;
                shift_reg  <= 8'b0000_0000;
            end

        endcase
    end
end

// Khối chuyển trạng thái
always @(*) begin
    next_state = state;

    case (state)

        IDLE: begin
            // rx đang rảnh = 1
            // thấy rx xuống 0 thì nghi là start bit
            if (rx == 1'b0)
                next_state = START;
        end

        START: begin
            // Đến giữa start bit thì kiểm tra rx còn 0 không
            if (baud_count == HALF_BIT - 1) begin
                if (rx == 1'b0)
                    next_state = DATA;
                else
                    next_state = IDLE;   // nhiễu, không phải start thật
            end
        end

        DATA: begin
            // Nhận đủ 8 bit data
            if ((baud_count == CLKS_PER_BIT - 1) && (bit_count == 3'd7))
                next_state = STOP;
        end

        STOP: begin
            // Đợi hết stop bit rồi done
            if (baud_count == CLKS_PER_BIT - 1)
                next_state = DONE;
        end

        DONE: begin
            next_state = IDLE;
        end

        default: begin
            next_state = IDLE;
        end

    endcase
end

// Khối output busy/done
always @(*) begin
    busy = 1'b0;
    done = 1'b0;

    case (state)

        START: begin
            busy = 1'b1;
        end

        DATA: begin
            busy = 1'b1;
        end

        STOP: begin
            busy = 1'b1;
        end

        DONE: begin
            done = 1'b1;
        end

    endcase
end

endmodule