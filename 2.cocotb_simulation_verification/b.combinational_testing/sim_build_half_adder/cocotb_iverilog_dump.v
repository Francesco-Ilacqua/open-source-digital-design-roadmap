module cocotb_iverilog_dump();
initial begin
    $dumpfile("sim_build_half_adder/half_adder.fst");
    $dumpvars(0, half_adder);
end
endmodule
