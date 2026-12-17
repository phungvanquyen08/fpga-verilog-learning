module baud_gen #(
    parameter CLK_FREQ  = 100_000_000,  // tần số clock FPGA
    parameter BAUD_RATE = 9600          // tốc độ UART mong muốn
)(
    input  wire clk,
    input  wire rst,
    output reg  baud_tick
);

    // Số chu kỳ clock FPGA cho 1 bit UART
    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    // Bộ đếm clock
    reg [31:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count <= 0;
            baud_tick <= 0;
        end else begin
            if (count == CLKS_PER_BIT - 1) begin
                count <= 0;
                baud_tick <= 1; 
            end else begin
                count <= count + 1;
                baud_tick <= 0;
            end
        end
    end

endmodule