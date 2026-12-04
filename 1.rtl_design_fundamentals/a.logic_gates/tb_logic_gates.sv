
module tb_logic_gates;

    logic a, b;

    logic and_out;
    logic or_out;
    logic not_a_out;
    logic xor_out;
    logic nand_out;
    logic nor_out;
    logic xnor_out;

    // Device Under Test
    logic_gates dut (
        .a(a),
        .b(b),
        .and_out(and_out),
        .or_out(or_out),
        .not_a_out(not_a_out),
        .xor_out(xor_out),
        .nand_out(nand_out),
        .nor_out(nor_out),
        .xnor_out(xnor_out)
    );

    initial begin

        $dumpfile("logic_gates.vcd");
        $dumpvars(0, tb_logic_gates);

        $display("A B | AND OR NOT XOR NAND NOR XNOR");
        $display("-----------------------------------");

        for (int i = 0; i < 4; i++) begin

            {a, b} = i[1:0];

            #10;

            $display(
                "%b %b |  %b   %b   %b   %b    %b    %b    %b",
                a, b,
                and_out, or_out, not_a_out,
                xor_out, nand_out, nor_out, xnor_out
            );

            assert (
                and_out  == (a & b) &&
                or_out   == (a | b) &&
                not_a_out == (~a) &&
                xor_out  == (a ^ b) &&
                nand_out == (~(a & b)) &&
                nor_out  == (~(a | b)) &&
                xnor_out == (~(a ^ b))
            ) else $fatal(1, "Logic gate verification FAILED!");

        end

        $display("-----------------------------------");
        $display("ALL TESTS PASSED!");

        $finish;

    end

endmodule
