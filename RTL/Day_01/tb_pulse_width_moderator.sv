`timescale 1ns/1ps

module tb_pulse_width_moderator #(
  parameter RESOLUTION = 8);
  
  localparam PERIOD = 2 ** RESOLUTION;
  
  logic clk;
  logic rst_n;
  logic[RESOLUTION-1 : 0] duty_cycle;
  logic pwm_out;
  
  pulse_width_moderator#(
    .RESOLUTION(RESOLUTION)
  ) dut(
    .clk(clk),
    .rst_n(rst_n),
    .duty_cycle(duty_cycle),
    .pwm_out(pwm_out)
  );
  
  initial clk = 0;
  always #5 clk = ~clk; // 5ns HIGH and 5ns LOW
  
  // TASK TO PERFORM DUTY CHECKS
  task automatic check_duty(input logic[RESOLUTION-1 : 0] value);
    
    integer high_count;
    integer i;
    logic expected_pwm;
    
    begin
      
      duty_cycle = value;
      high_count = 0;
      
      for (i = 0; i < PERIOD; i = i + 1) begin
        #1; // Wait a bit for signals to settle
        expected_pwm = (i < value);
        
        if (dut.counter !== i)
          $fatal(1, "COUNTER MISMATCH!");
        if (pwm_out !== expected_pwm)
          $fatal(1, "PWM OUTPUT WRONG!");
        
        // Counting the number of HIGHs
        if (pwm_out == 1'b1)
          high_count = high_count + 1;
        
        @(negedge clk);
      end
      
      if (dut.counter !== '0)
        $fatal(1, "COUNTER OVERFLOW FAILED. COUNTER MUST BE ZERO AFTER REPRESENTATION CYCLE IS COMPLETED");
      if (high_count !== value)
        $fatal(1, "HIGH COUNT MISMATCH! HIGH COUNT MUST EQUAL DUTY CYCLE");
      
      $display("PASSED: duty_cycle = %0d | HIGH = %0d | LOW = %0d", value, high_count, PERIOD - high_count);
    end
  endtask
  
  
  
  
  
  
  // MAIN TEST STARTS HERE
  initial begin
    $dumpfile("pulse_width_moderator.vcd");
    $dumpvars(0, tb_pulse_width_moderator);
    
    // Initializing signals
    rst_n = 1;
    duty_cycle = 0;
    
    #2;
    rst_n = 0;
    
    #1;
    
    if (dut.counter !== '0)
      $fatal(1, "Error!! Initial Reset failed!!");
    
    // RELEASE RESET
    @(negedge clk);
    rst_n = 1;
    
    // Test 1: ZERO DUTY
    check_duty(0);
    
    // TEST 2: 25% DUTY
    check_duty(PERIOD / 4);
    
    // TEST 3: 50% DUTY
    check_duty(PERIOD / 2);
    
    // TEST 4: 75% DUTY
    check_duty(3 * PERIOD / 4);
    
    // TEST 5: 100% DUTY
    check_duty('1);
    
    // TESTING DYNAMIC DUTY CYCLE
    repeat (PERIOD / 2) @(negedge clk);
    duty_cycle = PERIOD / 2;
    #1;
    
    if (pwm_out !== 1'b0)
      $fatal(1, "DYNAMIC DUTY CYCLE TEST FAILED");
    
    duty_cycle = (PERIOD / 2) + 1;
    #1;
    
    if (pwm_out !== 1'b1)
      $fatal(1, "DYNAMIC DUTY CYCLE UPDATE FAILED");
    
    $display("DYNAMIC TEST AND UPDATE PASSED SUCCESSFULLY");
    
    // Asynchronous Reset
    duty_cycle = PERIOD / 2;
    #1;
    
    rst_n = 0;
    #1;
    
    if (dut.counter !== '0)
      $fatal(1, " ASYNCHRONOUS RESET TEST FAILED!!");
    if (pwm_out !== 1'b1)
      $fatal(1, "PWM OUTPUT IS NOT HIGH ON RESET!!");
    
    @(negedge clk);
    rst_n = 1;
    
    @(posedge clk);
    #1;
    
    if (dut.counter !== 1)
      $fatal(1, "COUNTER FAILED TO RESUME COUNTING!!");
    
    $display("Passed ASYNCHRONOUS TEST!");
    
    $finish;
  end
  
endmodule