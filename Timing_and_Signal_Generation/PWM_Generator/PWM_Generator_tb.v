
`timescale 1ns/1ps

module tb;

  reg clk, rst;
  reg [7:0] dutycycle;

  wire [7:0] count;
  wire pwm_out;

  integer high_count;

  // DUT instantiation
  pwm_generator dut (
    .clk(clk),
    .rst(rst),
    .dutycycle(dutycycle),
    .count(count),
    .pwm_out(pwm_out)
  );

  // 50 MHz clock: 20 ns period
  initial begin
    clk = 0;
    forever #10 clk = ~clk;
  end

  // Reset task
  task reset;
    begin
      @(negedge clk);
      rst = 1'b1;

      @(posedge clk);
      #1;

      @(negedge clk);
      rst = 1'b0;

      $display("\nReset completed at time %0t", $time);
    end
  endtask

  // PWM test task
  task test_pwm(input [7:0] dc, input integer expected_high);
    integer i;
    begin
      dutycycle = dc;

      reset();

      high_count = 0;

      // Observe one complete 256-cycle PWM period
      repeat (256) begin
        @(negedge clk);

        if (pwm_out == 1'b1)
          high_count = high_count + 1;
      end

      $display("----------------------------------");
      $display("Duty Cycle Input = %0d", dc);
      $display("Expected HIGH Cycles = %0d", expected_high);
      $display("Actual HIGH Cycles = %0d", high_count);

      if (high_count == expected_high)
        $display("TEST PASSED");
      else
        $display("TEST FAILED");

      $display("----------------------------------");
    end
  endtask

  // Main test sequence
  initial begin

    rst = 0;
    dutycycle = 0;

    $dumpfile("pwm.vcd");
    $dumpvars(0, tb);

    // Testcase 1: 0% duty cycle
    test_pwm(8'd0, 0);

    // Testcase 2: 25% duty cycle
    test_pwm(8'd64, 64);

    // Testcase 3: 50% duty cycle
    test_pwm(8'd128, 128);

    // Testcase 4: 75% duty cycle
    test_pwm(8'd192, 192);

    $display("\nAll PWM testcases completed!");

    $finish;
  end

endmodule
