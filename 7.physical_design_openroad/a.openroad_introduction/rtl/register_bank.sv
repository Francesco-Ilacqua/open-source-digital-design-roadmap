
module register_bank (
    input  logic       clk,
    input  logic       rst,
    input  logic       en,
    input  logic [1:0] addr,
    input  logic [7:0] data_in,
    output logic [7:0] data_out
);

    logic [7:0] registers [0:3];

    always_ff @(posedge clk) begin
        if (rst) begin
            registers[0] <= 8'b0;
            registers[1] <= 8'b0;
            registers[2] <= 8'b0;
            registers[3] <= 8'b0;
        end
        else if (en) begin
            registers[addr] <= data_in;
        end
    end

    always_comb begin
        data_out = registers[addr];
    end

endmodule
