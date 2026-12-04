
import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_mux2to1(dut):

    test_vectors = [
        # a, b, sel, expected_y
        (0, 0, 0, 0),
        (0, 1, 0, 0),
        (1, 0, 0, 1),
        (1, 1, 0, 1),
        (0, 0, 1, 0),
        (0, 1, 1, 1),
        (1, 0, 1, 0),
        (1, 1, 1, 1)
    ]

    for a, b, sel, expected_y in test_vectors:

        dut.a.value = a
        dut.b.value = b
        dut.sel.value = sel

        await Timer(1, unit="ns")

        actual_y = int(dut.y.value)

        assert actual_y == expected_y, (
            f"ERROR: a={a}, b={b}, sel={sel}, "
            f"expected={expected_y}, got={actual_y}"
        )

    dut._log.info("All MUX 2:1 tests passed!")
