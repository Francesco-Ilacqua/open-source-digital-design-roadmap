import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_half_adder(dut):

    test_vectors = [
        (0, 0, 0, 0),
        (0, 1, 1, 0),
        (1, 0, 1, 0),
        (1, 1, 0, 1),
    ]

    for a, b, expected_sum, expected_carry in test_vectors:

        dut.a.value = a
        dut.b.value = b

        await Timer(1, unit="ns")

        assert int(dut.sum.value) == expected_sum
        assert int(dut.carry.value) == expected_carry

    dut._log.info("All tests passed!")
