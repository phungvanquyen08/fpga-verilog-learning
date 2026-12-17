module traffic_light_timer (
    input  wire clk,
    input  wire rst,
    input  wire tick,

    output reg  green,
    output reg  yellow,
    output reg  red
);

    localparam GREEN  = 2'b00;
    localparam YELLOW = 2'b01;
    localparam RED    = 2'b10;

    reg [1:0] state, next_state;
    reg [2:0] count;

    // 1. State register
    always @(posedge clk) begin
        if (rst)
            state <= GREEN;
        else
            state <= next_state;
    end

    // 2. Counter
    always @(posedge clk) begin
        if (rst) begin
            count <= 3'd0;
        end else begin
            if (tick) begin
                if (next_state != state)
                    count <= 3'd0;
                else
                    count <= count + 3'd1;
            end
        end
    end

    // 3. Next-state logic
    always @(*) begin
        next_state = state;

        case (state)
            GREEN: begin
                if (tick && count == 3'd4)
                    next_state = YELLOW;
            end

            YELLOW: begin
                if (tick && count == 3'd1)
                    next_state = RED;
            end

            RED: begin
                if (tick && count == 3'd4)
                    next_state = GREEN;
            end

            default: begin
                next_state = GREEN;
            end
        endcase
    end

    // 4. Output logic - Moore
    always @(*) begin
        green  = 1'b0;
        yellow = 1'b0;
        red    = 1'b0;

        case (state)
            GREEN: begin
                green = 1'b1;
            end

            YELLOW: begin
                yellow = 1'b1;
            end

            RED: begin
                red = 1'b1;
            end

            default: begin
                green = 1'b1;
            end
        endcase
    end

endmodule