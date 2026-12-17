module vending_200_fsm(
    input wire clk,
    input wire rst,
    input wire x,
    output reg z
);
localparam S0 =1'b0 ;
localparam S1 =1'b1 ;
reg state, next_state;
always @( posedge clk) begin
    if(rst)
    state <= S0;
    else 
    state<=next_state; 
end
always @(*) begin
   next_state = state;
   case (state)
    S0:begin
        if(x)
        next_state=S1;
    end
    S1:begin
        if(x)
        next_state=S0;
    end
    default: begin
        next_state =S0;
    end
   endcase 
end
always @(*) begin
    z=1'b0;
    case (state)
        S1:begin
            if(x)
            z=1'b1;
        end 
    endcase
end
endmodule