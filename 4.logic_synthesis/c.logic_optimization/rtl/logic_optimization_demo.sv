
module logic_optimization_demo (
    input  logic a,
    input  logic b,
    output logic y
);

    // Intentionally redundant logic
    assign y = (a & b) | (a & b);

endmodule
