
module logic_gates (
    input  logic a,
    input  logic b,

    output logic and_out,
    output logic or_out,
    output logic not_a_out,
    output logic xor_out,
    output logic nand_out,
    output logic nor_out,
    output logic xnor_out
);

    // Basic combinational logic gates

    assign and_out  = a & b;
    assign or_out   = a | b;
    assign not_a_out = ~a;
    assign xor_out  = a ^ b;
    assign nand_out = ~(a & b);
    assign nor_out  = ~(a | b);
    assign xnor_out = ~(a ^ b);

endmodule
