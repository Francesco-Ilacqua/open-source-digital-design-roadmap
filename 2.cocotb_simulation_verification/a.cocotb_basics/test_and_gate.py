import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_and_gate(dut):

    # Caso 1: 0 AND 0 = 0
    dut.a.value = 0
    dut.b.value = 0

    await Timer(10, unit="ns")

    assert dut.y.value == 0

    # Caso 2: 0 AND 1 = 0
    dut.a.value = 0
    dut.b.value = 1

    await Timer(10, unit="ns")

    assert dut.y.value == 0

    # Caso 3: 1 AND 0 = 0
    dut.a.value = 1
    dut.b.value = 0

    await Timer(10, unit="ns")

    assert dut.y.value == 0

    # Caso 4: 1 AND 1 = 1
    dut.a.value = 1
    dut.b.value = 1

    await Timer(10, unit="ns")

    assert dut.y.value == 1