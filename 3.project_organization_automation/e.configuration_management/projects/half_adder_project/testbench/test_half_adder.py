import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_half_adder(dut):

    test_vectors = [
        (0, 0, 0, 0),
        (0, 1, 1, 0),
        (1, 0, 1, 0),
        (1, 1, 0, 1)
    ]

    for a, b, expected_sum, expected_carry in test_vectors:

        dut.a.value = a
        dut.b.value = b

        await Timer(1, unit="ns")

        actual_sum = int(dut.sum.value)
        actual_carry = int(dut.carry.value)

        assert actual_sum == expected_sum, (
            f"SUM ERROR: a={a}, b={b}"
        )

        assert actual_carry == expected_carry, (
            f"CARRY ERROR: a={a}, b={b}"
        )

    dut._log.info("All Half Adder tests passed!")