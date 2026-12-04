module cocotb_iverilog_dump;

    initial begin
        $dumpfile(`WAVEFORM_FILE);
        $dumpvars(0);
    end

endmodule