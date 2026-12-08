
module register_enable (
    input  logic clk,
    input  logic rst,
    input  logic enable,
    input  logic d,
    output logic q
);

    always_ff @(posedge clk) begin
        if (rst)
            q <= 1'b0;
        else if (enable)
            q <= d;
    end

endmodule
