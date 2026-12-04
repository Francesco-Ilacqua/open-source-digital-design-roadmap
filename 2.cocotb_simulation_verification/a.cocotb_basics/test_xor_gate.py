
import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_xor_gate(dut):

    test_vectors = [
        (0, 0, 0),
        (0, 1, 1),
        (1, 0, 1),
        (1, 1, 0)
    ]

    for a, b, expected in test_vectors:

        dut.a.value = a
        dut.b.value = b

        await Timer(10, unit="ns")

        result = int(dut.y.value)

        assert result == expected, (
            f"ERROR: a={a}, b={b}, "
            f"expected={expected}, got={result}"
        )

        dut._log.info(
            f"a={a}, b={b}, y={result} -> PASS"
        )

    dut._log.info("All XOR tests passed!")
