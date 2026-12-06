module xor_alternative (
    input  logic a,
    input  logic b,
    output logic y
);

    assign y = (a | b) & ~(a & b);

endmodule