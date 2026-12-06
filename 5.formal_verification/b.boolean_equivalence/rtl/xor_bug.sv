module xor_bug (
    input  logic a,
    input  logic b,
    output logic y
);

    // Intentional bug: OR instead of XOR
    assign y = a | b;

endmodule