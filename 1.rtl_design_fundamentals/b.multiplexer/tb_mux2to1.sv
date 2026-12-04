
module tb_mux2to1;

    logic a, b, sel;
    logic y;

    mux2to1 dut (
        .a(a),
        .b(b),
        .sel(sel),
        .y(y)
    );

    initial begin

        $dumpfile("mux2to1.vcd");
        $dumpvars(0, tb_mux2to1);

        for (int i = 0; i < 8; i++) begin

            {a, b, sel} = i[2:0];

            #10;

            $display(
                "a=%b b=%b sel=%b -> y=%b",
                a, b, sel, y
            );

            assert (y == (sel ? b : a))
                else $fatal(1, "MUX verification FAILED!");

        end

        $display("ALL MUX TESTS PASSED!");

        $finish;

    end

endmodule
