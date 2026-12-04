
import itertools

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_half_adder_exhaustive(dut):

    tested_cases = 0

    # Generate all possible input combinations
    for a, b in itertools.product((0, 1), repeat=2):

        # Apply inputs
        dut.a.value = a
        dut.b.value = b

        # Wait for combinational logic to settle
        await Timer(1, unit="ns")

        # Calculate expected outputs
        expected_sum = a ^ b
        expected_carry = a & b

        # Read DUT outputs
        actual_sum = int(dut.sum.value)
        actual_carry = int(dut.carry.value)

        # Verify SUM
        assert actual_sum == expected_sum, (
            f"SUM mismatch: a={a}, b={b}, "
            f"expected={expected_sum}, actual={actual_sum}"
        )

        # Verify CARRY
        assert actual_carry == expected_carry, (
            f"CARRY mismatch: a={a}, b={b}, "
            f"expected={expected_carry}, actual={actual_carry}"
        )

        tested_cases += 1

    assert tested_cases == 4

    dut._log.info(
        "Half Adder verification completed: %d/4 combinations passed.",
        tested_cases
    )
