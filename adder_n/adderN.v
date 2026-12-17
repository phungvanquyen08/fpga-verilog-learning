
module adderN #(
    parameter N = 8
)(
    input  wire [N-1:0] a,
    input  wire [N-1:0] b,
    input  wire         cin,
    output wire [N-1:0] sum,
    output wire         cout,
    output wire [N:0]   result
);

wire [N:0] c;

assign c[0] = cin;

genvar i;

generate
    for (i = 0; i < N; i = i + 1) begin : FA_STAGE

        full_adder fa (
            .a    (a[i]),
            .b    (b[i]),
            .cin  (c[i]),
            .S    (sum[i]),
            .Cout (c[i+1])
        );

    end
endgenerate

assign cout   = c[N];
assign result = {cout, sum};

endmodule