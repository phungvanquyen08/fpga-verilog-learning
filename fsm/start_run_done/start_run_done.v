module start_run_done (
    input  wire clk,
    input  wire rst,
    input  wire start,

    output reg  busy,
    output reg  done
);

    localparam IDLE = 2'b00;
    localparam RUN  = 2'b01;
    localparam DONE = 2'b10;

    reg [1:0] state, next_state;
    reg [3:0] count;

    // 1. State register
    always @(posedge clk) begin
        if (rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Counter
    always @(posedge clk) begin
        if (rst) begin
            count <= 4'd0;
        end else begin
            case (state)
                IDLE: begin
                    count <= 4'd0;
                end

                RUN: begin
                    if (count < 4'd9)
                        count <= count + 4'd1;
                    else
                        count <= 4'd0;
                end

                DONE: begin
                    count <= 4'd0;
                end

                default: begin
                    count <= 4'd0;
                end
            endcase
        end
    end

    // 2. Next-state logic
    always @(*) begin
        next_state = state;

        case (state)
            IDLE: begin
                if (start)
                    next_state = RUN;
                else
                    next_state = IDLE;
            end

            RUN: begin
                if (count == 4'd9)
                    next_state = DONE;
                else
                    next_state = RUN;
            end

            DONE: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end
        endcase
    end

    // 3. Output logic - Moore
    always @(*) begin
        busy = 1'b0;
        done = 1'b0;

        case (state)
            IDLE: begin
                busy = 1'b0;
                done = 1'b0;
            end

            RUN: begin
                busy = 1'b1;
                done = 1'b0;
            end

            DONE: begin
                busy = 1'b0;
                done = 1'b1;
            end

            default: begin
                busy = 1'b0;
                done = 1'b0;
            end
        endcase
    end

endmodule