import itertools

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_mux2to1_exhaustive(dut):
    """Check all 2^3 input combinations of a, b, and sel."""

    tested_cases = 0

    for a, b, sel in itertools.product((0, 1), repeat=3):
        dut.a.value = a
        dut.b.value = b
        dut.sel.value = sel

        # Allow the combinational RTL to settle.
        await Timer(1, unit="ns")

        expected = b if sel else a
        actual = int(dut.y.value)

        assert actual == expected, (
            f"Mismatch for a={a}, b={b}, sel={sel}: "
            f"expected y={expected}, got y={actual}"
        )

        tested_cases += 1

    assert tested_cases == 8
    dut._log.info("Successfully checked all %d input combinations.", tested_cases)
