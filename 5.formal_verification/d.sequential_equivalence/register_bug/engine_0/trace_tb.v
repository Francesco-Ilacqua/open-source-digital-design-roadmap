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
  register_formal UUT (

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
    // UUT.bug.$auto$clk2fflogic.\cc:101:sample_data$/d#sampled$29  = 1'b0;
    // UUT.bug.$auto$clk2fflogic.\cc:101:sample_data$/q#sampled$27  = 1'b0;
    // UUT.bug.$auto$clk2fflogic.\cc:87:sample_control_edge$/clk#sampled$31  = 1'b1;
    UUT.clk = 1'b0;
    UUT.past_valid = 1'b0;
    // UUT.reference.$auto$clk2fflogic.\cc:101:sample_data$$0/q[0:0]#sampled$39  = 1'b0;
    // UUT.reference.$auto$clk2fflogic.\cc:101:sample_data$/q#sampled$37  = 1'b0;
    // UUT.reference.$auto$clk2fflogic.\cc:87:sample_control_edge$/clk#sampled$41  = 1'b1;

    // state 0
    UUT.d = 1'b1;
    UUT.rst = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.d <= 1'b0;
      UUT.rst <= 1'b0;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
