module mux_bug (
    input  logic a,
    input  logic b,
    input  logic sel,
    output logic y
);

    // Intentional bug: select signals are swapped
    assign y = (a & sel) | (b & ~sel);

endmodule