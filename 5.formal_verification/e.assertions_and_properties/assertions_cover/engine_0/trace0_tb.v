`ifndef VERILATOR
module testbench;
  reg [4095:0] vcdfile;
  reg clock;
`else
module testbench(input clock, output reg genclock);
  initial genclock = 1;
`endif
  reg genclock = 1;
  reg [31:0] cycle = 0;
  register_enable_formal UUT (

  );
`ifndef VERILATOR
  initial begin
    if ($value$plusargs("vcd=%s", vcdfile)) begin
      $dumpfile(vcdfile);
      $dumpvars(0, testbench);
    end
    #5 clock = 0;
    while (genclock) begin
      #5 clock = 0;
      #5 clock = 1;
    end
  end
`endif
  initial begin
`ifndef VERILATOR
    #1;
`endif
    // UUT.$auto$async2sync.\cc:107:execute$82  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$86  = 1'b1;
    UUT.dut.q = 1'b0;
    UUT.past_valid = 1'b0;

    // state 0
    UUT.d = 1'b0;
    UUT.enable = 1'b0;
    UUT.rst = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.d <= 1'b1;
      UUT.enable <= 1'b1;
      UUT.rst <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      UUT.d <= 1'b0;
      UUT.enable <= 1'b0;
      UUT.rst <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      UUT.d <= 1'b0;
      UUT.enable <= 1'b0;
      UUT.rst <= 1'b0;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
