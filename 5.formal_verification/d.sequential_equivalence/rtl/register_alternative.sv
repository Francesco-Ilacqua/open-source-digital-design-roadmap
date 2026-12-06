module register_alternative (
    input  logic clk,
    input  logic rst,
    input  logic d,
    output logic q
);

    logic next_q;

    assign next_q = rst ? 1'b0 : d;

    always_ff @(posedge clk) begin
        q <= next_q;
    end

endmodule