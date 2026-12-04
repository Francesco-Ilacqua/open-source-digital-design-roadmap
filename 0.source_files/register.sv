// Parameterized register with synchronous active-high reset and enable.
module register #(
    parameter int WIDTH = 8
) (
    input  logic                 clk,
    input  logic                 rst,
    input  logic                 ena,
    input  logic [WIDTH-1:0]     din,
    output logic [WIDTH-1:0]     q
);

    always_ff @(posedge clk) begin
        if (rst)
            q <= '0;
        else if (ena)
            q <= din;
    end

endmodule
