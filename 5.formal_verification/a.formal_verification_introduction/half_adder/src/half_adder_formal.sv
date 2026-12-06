module half_adder_formal;

    (* anyconst *) logic a;
    (* anyconst *) logic b;

    logic sum;
    logic carry;

    // Instantiate the design under verification
    half_adder dut (
        .a(a),
        .b(b),
        .sum(sum),
        .carry(carry)
    );

    // Formal properties
    always_comb begin

        assert(sum == (a ^ b));

        assert(carry == (a & b));

    end

endmodule