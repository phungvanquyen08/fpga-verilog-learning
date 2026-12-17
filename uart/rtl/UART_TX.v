module UART_TX(
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire       baud_tick,
    input  wire [7:0] data_in,
    output reg        tx,
    output reg        busy,
    output reg        done 
);

localparam IDLE  = 3'b000;
localparam START = 3'b001;
localparam RUN   = 3'b010;
localparam STOP  = 3'b011;
localparam DONE  = 3'b100;

reg [2:0] state, next_state;
reg [7:0] shift_reg;
reg [2:0] count;

// Khối trạng thái
always @(posedge clk) begin
    if (rst) begin
        state <= IDLE;  
    end else begin
        state <= next_state;
    end
end

// Khối đếm + tx + shift_reg
always @(posedge clk) begin
    if (rst) begin
        count     <= 3'b000;
        shift_reg <= 8'b00000000;
        tx        <= 1'b1;
    end else begin
        case (state)

            IDLE: begin
                count <= 3'b000;
                tx    <= 1'b1;

                if (start) begin
                    shift_reg <= data_in;
                end
            end

            START: begin
                tx <= 1'b0;   // start bit = 0, giữ trong 1 baud
            end

            RUN: begin
                tx <= shift_reg[0];   // gửi bit thấp nhất trước

                if (baud_tick) begin
                    shift_reg <= shift_reg >> 1;

                    if (count == 3'd7) begin
                        count <= 3'b000;
                    end else begin
                        count <= count + 1'b1;
                    end
                end
            end

            STOP: begin
                tx <= 1'b1;   // stop bit = 1, giữ trong 1 baud
            end

            DONE: begin
                tx    <= 1'b1;
                count <= 3'b000;
            end

            default: begin
                tx        <= 1'b1;
                shift_reg <= 8'b00000000;
                count     <= 3'b000;
            end

        endcase
    end
end

// Khối chuyển trạng thái
always @(*) begin
    next_state = state;

    case (state)

        IDLE: begin
            if (start) begin
                next_state = START;
            end
        end

        START: begin
            if (baud_tick) begin
                next_state = RUN;
            end
        end

        RUN: begin
            if (baud_tick && count == 3'd7) begin
                next_state = STOP;
            end
        end

        STOP: begin
            if (baud_tick) begin
                next_state = DONE;
            end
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

        RUN: begin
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