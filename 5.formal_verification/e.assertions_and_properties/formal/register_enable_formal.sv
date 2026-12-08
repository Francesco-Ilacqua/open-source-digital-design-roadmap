module register_enable_formal;

    logic clk;

    (* anyseq *) logic rst;
    (* anyseq *) logic enable;
    (* anyseq *) logic d;

    logic q;
    logic past_valid = 1'b0;
    logic prev_rst   = 1'b0;
    logic prev_en    = 1'b0;
    logic prev_d     = 1'b0;
    logic prev_q     = 1'b0;

    register_enable dut (
        .clk    (clk),
        .rst    (rst),
        .enable (enable),
        .d      (d),
        .q      (q)
    );

    always @(posedge clk) begin
        if (!past_valid) begin
            assume(rst);
        end else begin
            // 1. Reset sincrono attivo alto
            if (prev_rst)
                assert(q == 1'b0);

            // 2. Caricamento quando !rst ed enable == 1
            if (!prev_rst && prev_en)
                assert(q == prev_d);

            // 3. Hold quando !rst ed enable == 0
            if (!prev_rst && !prev_en)
                assert(q == prev_q);

            cover(q == 1'b1);
        end

        past_valid <= 1'b1;
        prev_rst   <= rst;
        prev_en    <= enable;
        prev_d     <= d;
        prev_q     <= q;
    end

endmodule