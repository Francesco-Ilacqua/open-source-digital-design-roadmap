module cocotb_iverilog_dump();
initial begin
    $dumpfile("sim_build/mux2to1.fst");
    $dumpvars(0, mux2to1);
end
endmodule
