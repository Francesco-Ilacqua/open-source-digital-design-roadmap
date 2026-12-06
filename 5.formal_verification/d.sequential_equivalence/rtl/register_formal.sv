
module register_formal;

    (* gclk *) logic clk = 1'b0;

    always @($global_clock)
        clk <= !clk;

    (* anyseq *) logic rst;
    (* anyseq *) logic d;

    logic q_reference;
    logic q_bug;

    logic past_valid = 1'b0;

    register_reference reference (
        .clk(clk),
        .rst(rst),
        .d(d),
        .q(q_reference)
    );

    register_bug bug (
        .clk(clk),
        .rst(rst),
        .d(d),
        .q(q_bug)
    );

    always @(posedge clk) begin
        if (!past_valid)
            assume(rst);
        else
            assert(q_reference == q_bug);

        past_valid <= 1'b1;
    end

endmodule
