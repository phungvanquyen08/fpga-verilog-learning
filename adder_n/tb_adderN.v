`timescale 1ns / 1ps

module tb_adderN;

parameter N = 4;

reg  [N-1:0] a;
reg  [N-1:0] b;
reg          cin;

wire [N-1:0] sum;
wire         cout;
wire [N:0]   result;

adderN #(
    .N(N)
) uut (
    .a      (a),
    .b      (b),
    .cin    (cin),
    .sum    (sum),
    .cout   (cout),
    .result (result)
);

initial begin
    $dumpfile("adderN.vcd");
    $dumpvars(0, tb_adderN);
end

integer errors;

task check_case;
    input [N-1:0] in_a;
    input [N-1:0] in_b;
    input         in_cin;
    reg   [N:0]   expected;
    begin
        a   = in_a;
        b   = in_b;
        cin = in_cin;
        #10;
        expected = in_a + in_b + in_cin;
        if (result !== expected || cout !== expected[N] || sum !== expected[N-1:0]) begin
            $display("FAIL: a=%0d b=%0d cin=%b -> got result=%0d (expected %0d)",
                     in_a, in_b, in_cin, result, expected);
            errors = errors + 1;
        end
    end
endtask

initial begin
    errors = 0;

    check_case(4'b0000, 4'b0000, 1'b0); // 0 + 0 + 0 = 0
    check_case(4'b0101, 4'b0011, 1'b0); // 5 + 3 + 0 = 8
    check_case(4'b1111, 4'b0001, 1'b0); // 15 + 1 + 0 = 16
    check_case(4'b1010, 4'b0101, 1'b1); // 10 + 5 + 1 = 16
    check_case(4'b1111, 4'b1111, 1'b1); // 15 + 15 + 1 = 31

    if (errors == 0)
        $display("PASS: tb_adderN (5/5 test cases passed)");
    else
        $display("FAIL: tb_adderN (%0d errors)", errors);

    $finish;
end

endmodule