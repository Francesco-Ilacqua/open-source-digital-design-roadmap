
import itertools
import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_half_adder_exhaustive(dut):

    tested_cases = 0

    for a, b in itertools.product((0, 1), repeat=2):

        dut.a.value = a
        dut.b.value = b

        await Timer(1, unit="ns")

        expected_sum = a ^ b
        expected_carry = a & b

        actual_sum = int(dut.sum.value)
        actual_carry = int(dut.carry.value)

        assert actual_sum == expected_sum, (
            f"SUM ERROR: a={a}, b={b}, "
            f"expected={expected_sum}, got={actual_sum}"
        )

        assert actual_carry == expected_carry, (
            f"CARRY ERROR: a={a}, b={b}, "
            f"expected={expected_carry}, got={actual_carry}"
        )

        tested_cases += 1

    dut._log.info(
        f"Exhaustive verification: {tested_cases}/4 cases passed!"
    )
