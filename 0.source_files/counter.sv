// Parameterized counter with synchronous active-high reset.
// Priority: reset > parallel load (set) > enabled increment.
module counter #(
    parameter int WIDTH = 8
) (
    input  logic                 clk,
    input  logic                 ena,
    input  logic                 rst,
    input  logic                 set,
    input  logic [WIDTH-1:0]     din,
    output logic [WIDTH-1:0]     count
);

    always_ff @(posedge clk) begin
        if (rst)
            count <= '0;
        else if (set)
            count <= din;
        else if (ena)
            count <= count + 1'b1;
    end

endmodule
