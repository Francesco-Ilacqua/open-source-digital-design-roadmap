
module timing_optimization_demo (
    input  logic clk,
    input  logic rst,

    input  logic a,
    input  logic b,
    input  logic c,
    input  logic d,
    input  logic e,
    input  logic f,

    output logic y_a,
    output logic y_b,
    output logic y_c
);

    logic a_reg, b_reg, c_reg;
    logic d_reg, e_reg, f_reg;

    logic comb_a, comb_b, comb_c;

    // Input and output registers
    always_ff @(posedge clk) begin
        if (rst) begin
            a_reg <= 1'b0;
            b_reg <= 1'b0;
            c_reg <= 1'b0;

            d_reg <= 1'b0;
            e_reg <= 1'b0;
            f_reg <= 1'b0;

            y_a <= 1'b0;
            y_b <= 1'b0;
            y_c <= 1'b0;
        end else begin
            a_reg <= a;
            b_reg <= b;
            c_reg <= c;

            d_reg <= d;
            e_reg <= e;
            f_reg <= f;

            y_a <= comb_a;
            y_b <= comb_b;
            y_c <= comb_c;
        end
    end

    // Path A: AND -> OR
    assign comb_a = (a_reg & b_reg) | c_reg;

    // Path B: XOR -> AND -> OR
    // assign comb_b = ((d_reg ^ e_reg) & f_reg) | d_reg;
    assign comb_b = (e_reg & f_reg) | d_reg;

    // Path C: OR -> AND
    //assign comb_c = (a_reg | c_reg) & b_reg;
    assign comb_c = (a_reg & b_reg) | (c_reg & b_reg);

endmodule
