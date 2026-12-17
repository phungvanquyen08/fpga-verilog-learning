//tạo module phát hiện chuỗi 101 bằng mealy
module seq_101_mealy (
    input wire clk,
    input wire rst,
    input wire x,
    output reg z
);
localparam S0 = 2'b00 ;
localparam S1 = 2'b01 ;
localparam S2 = 2'b10 ;
reg [1:0] state, next_state;
always @(posedge clk) begin
    if(rst)
        state<=S0;
    else
        state<=next_state;
end    
always @(*) begin
    next_state=state;
    case (state)
        S0: begin
            if(x)
                next_state=S1;
        end
        S1: begin
            if(x)
                next_state=S1;
            else 
                next_state=S2;
        end
        S2:begin
            if(x)
                next_state=S1;
            else
                next_state=S0;
        end
        default: begin
            next_state=S0;
        end
    endcase  
end
always @(*) begin
    z=1'b0;
    case (state)
        S2: begin
            if(x)
            z=1'b1;
        end 
    endcase
end
endmodule