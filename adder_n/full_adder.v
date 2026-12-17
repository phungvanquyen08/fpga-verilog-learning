module full_adder(
   input wire a,b,cin,
   output wire S,Cout
);
assign S=a^b^cin;
assign Cout= (a&b) | (cin&(a^b));
endmodule