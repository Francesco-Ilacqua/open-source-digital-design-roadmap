
module critical_path_sequential (
    input  logic clk,
    input  logic rst,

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

    // Input registers
    logic a_reg, b_reg, c_reg;
    logic d_reg, e_reg, f_reg;
    logic g_reg, h_reg, i_reg;

    // Combinational results
    logic comb_a, comb_b, comb_c;

    // Output registers
    always_ff @(posedge clk) begin
        if (rst) begin
            a_reg <= 1'b0;
            b_reg <= 1'b0;
            c_reg <= 1'b0;
            d_reg <= 1'b0;
            e_reg <= 1'b0;
            f_reg <= 1'b0;
            g_reg <= 1'b0;
            h_reg <= 1'b0;
            i_reg <= 1'b0;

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
            g_reg <= g;
            h_reg <= h;
            i_reg <= i;

            y_a <= comb_a;
            y_b <= comb_b;
            y_c <= comb_c;
        end
    end

    // Path A: AND -> OR
    assign comb_a = (a_reg & b_reg) | c_reg;

    // Path B: XOR -> AND
    assign comb_b = (d_reg ^ e_reg) & f_reg;

    // Path C: OR -> OR -> AND
    assign comb_c = (g_reg | h_reg | i_reg) & a_reg;

endmodule
