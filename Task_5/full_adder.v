module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
    wire axb;
    wire ab;
    wire c_axb;

    xor g1 (axb, a, b);
    xor g2 (sum, axb, cin);

    and g3 (ab, a, b);
    and g4 (c_axb, cin, axb);
    or  g5 (cout, ab, c_axb);
endmodule