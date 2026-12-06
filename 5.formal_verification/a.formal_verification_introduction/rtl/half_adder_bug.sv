
module half_adder (
    input  logic a,
    input  logic b,
    output logic sum,
    output logic carry
);

    // Correct sum logic
    assign sum = a ^ b;

    // Intentional bug: OR instead of AND
    assign carry = a | b;

endmodule
