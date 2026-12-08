
module timing_optimization_demo (
    input logic clk,
    input logic rst,
    input logic a, b, c, d, e, f,
    output logic y_a, y_b, y_c
);

    // Input registers
    logic a_reg, b_reg, c_reg;
    logic d_reg, e_reg, f_reg;

    // Pipeline registers for Path B
    logic and_reg;
    logic d_delay;

    // Combinational signals
    logic comb_a, comb_c;

    always_ff @(posedge clk) begin
        if (rst) begin
            // Reset input registers
            a_reg <= 0;
            b_reg <= 0;
            c_reg <= 0;
            d_reg <= 0;
            e_reg <= 0;
            f_reg <= 0;

            // Reset pipeline registers
            and_reg <= 0;
            d_delay <= 0;

            // Reset outputs
            y_a <= 0;
            y_b <= 0;
            y_c <= 0;

        end else begin
            // Stage 1: capture inputs
            a_reg <= a;
            b_reg <= b;
            c_reg <= c;
            d_reg <= d;
            e_reg <= e;
            f_reg <= f;

            // Stage 2: partial computation for Path B
            and_reg <= e_reg & f_reg;
            d_delay <= d_reg;

            // Stage 3: final registered outputs
            y_a <= comb_a;
            y_b <= and_reg | d_delay;
            y_c <= comb_c;
        end
    end

    // Path A: AND -> OR
    assign comb_a = (a_reg & b_reg) | c_reg;

    // Path B: pipelined AND -> OR
    // Equivalent to ((d_reg ^ e_reg) & f_reg) | d_reg
    // because ((d ^ e) & f) | d = (e & f) | d

    // Path C: AND -> OR
    assign comb_c = (a_reg & b_reg) | (c_reg & b_reg);

endmodule
