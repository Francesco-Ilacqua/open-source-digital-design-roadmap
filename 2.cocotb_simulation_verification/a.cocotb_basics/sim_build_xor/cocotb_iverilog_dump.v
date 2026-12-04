module cocotb_iverilog_dump();
initial begin
    $dumpfile("sim_build_xor/xor_gate.fst");
    $dumpvars(0, xor_gate);
end
endmodule
