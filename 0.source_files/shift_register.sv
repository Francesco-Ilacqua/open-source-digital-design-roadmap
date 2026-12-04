// Parameterized left-shifting register.
// When shift_en is high, bits move towards the MSB and serial_in enters bit 0.
// Reset is synchronous and active-high.
module shift_register #(
    parameter int WIDTH = 8
) (
    input  logic             clk,
    input  logic             rst,
    input  logic             shift_en,
    input  logic             serial_in,
    output logic [WIDTH-1:0] q,
    output logic             serial_out
);

    assign serial_out = q[WIDTH-1];

    always_ff @(posedge clk) begin
        if (rst)
            q <= '0;
        else if (shift_en)
            q <= (q << 1) | serial_in;
    end

endmodule
