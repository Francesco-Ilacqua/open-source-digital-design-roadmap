module mux_alternative (
    input  logic a,
    input  logic b,
    input  logic sel,
    output logic y
);

    assign y = (a & ~sel) | (b & sel);

endmodule