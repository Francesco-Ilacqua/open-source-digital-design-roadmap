
module critical_path_demo (
    input  logic a,
    input  logic b,
    input  logic c,
    input  logic d,
    input  logic e,
    input  logic f,
    input  logic g,
    input  logic h,
    input  logic i,
    output logic y_a,
    output logic y_b,
    output logic y_c
);

    // Path A: AND -> OR
    logic a_and;
    assign a_and = a & b;
    assign y_a = a_and | c;

    // Path B: XOR -> AND
    logic b_xor;
    assign b_xor = d ^ e;
    assign y_b = b_xor & f;

    // Path C: OR -> OR -> AND
    logic c_or1;
    logic c_or2;

    assign c_or1 = g | h;
    assign c_or2 = c_or1 | i;
    assign y_c = c_or2 & a;

endmodule
