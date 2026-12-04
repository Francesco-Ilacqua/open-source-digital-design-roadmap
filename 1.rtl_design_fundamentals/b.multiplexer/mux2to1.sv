
module mux2to1 (
    input  logic a,
    input  logic b,
    input  logic sel,
    output logic y
);

    assign y = sel ? b : a;
    // equivalent to: assign y = (sel == 1'b1) ? b : a;

endmodule
